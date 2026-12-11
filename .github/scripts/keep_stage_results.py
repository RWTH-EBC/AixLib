"""Keep the CI results of stages that did not run in this workflow run.

The results of a branch on GitHub Pages are replaced on every run. Without this
script, a run that starts only some stages (commit keyword such as ci_html, or a
stage skipped after new reference results were pushed) would remove the results
of all other stages.

ci_stages.json in the results folder records which files belong to which stage
and from which run they are. ci_stages.txt shows the same for people.

Called by the publish job of .github/workflows/modelica-ci.yml.
"""
import argparse
import json
import os
import shutil
from datetime import datetime, timezone
from pathlib import Path

# Prefix of the artifact name -> job id in modelica-ci.yml
ARTIFACT_STAGES = {
    "reference-result": "reference_check",
    "html-check-result": "html_check",
    "style-check-result": "style_check",
    "naming-guideline-result": "naming_guideline",
    "conversion-check-result": "conversion_check",
    "check-": "model_check",
    "simulate-": "simulate",
    "regression-": "regression",
    "whitelist-result": "whitelists",
    "om-check-": "om_check",
    "om-simulate-": "om_simulate",
}
STAGES = list(dict.fromkeys(ARTIFACT_STAGES.values()))
MANIFEST = "ci_stages.json"
OVERVIEW = "ci_stages.txt"


def stage_of_artifact(name):
    for prefix, stage in ARTIFACT_STAGES.items():
        if name.startswith(prefix):
            return stage
    return None


def files_below(directory):
    return sorted(
        path.relative_to(directory).as_posix()
        for path in directory.rglob("*") if path.is_file()
    )


def load_manifest(old_dir):
    manifest_file = old_dir.joinpath(MANIFEST) if old_dir else None
    if not manifest_file or not manifest_file.is_file():
        return {}
    try:
        return json.loads(manifest_file.read_text(encoding="utf-8")).get("stages", {})
    except (ValueError, AttributeError):
        print(f"::warning::{manifest_file} is not readable, earlier results are not kept.")
        return {}


def stage_result(stage, needs):
    job = needs.get(stage, {})
    # style_check runs with continue-on-error, its job result is always success; the
    # outcome of the OpenModelica jobs is set by the publish job of modelica-ci.yml
    return job.get("outputs", {}).get("outcome") or job.get("result", "skipped")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--stage-results", type=Path, required=True,
                        help="Folder with one subfolder per downloaded artifact")
    parser.add_argument("--result-dir", type=Path, required=True,
                        help="Results of this run, published on GitHub Pages")
    parser.add_argument("--old-dir", type=Path,
                        help="Results of this branch currently on GitHub Pages")
    parser.add_argument("--sha", required=True)
    parser.add_argument("--run-url", required=True)
    args = parser.parse_args()

    needs = json.loads(os.environ.get("NEEDS", "{}"))
    ran = {stage for stage in STAGES
           if needs.get(stage, {}).get("result") in ("success", "failure")}

    new_files = {stage: set() for stage in STAGES}
    if args.stage_results.is_dir():
        for artifact in sorted(args.stage_results.iterdir()):
            stage = stage_of_artifact(artifact.name)
            if stage and artifact.is_dir():
                new_files[stage].update(files_below(artifact))

    old_dir = args.old_dir if args.old_dir and args.old_dir.is_dir() else None
    old_stages = load_manifest(old_dir)
    args.result_dir.mkdir(parents=True, exist_ok=True)
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")

    stages = {}
    for stage in STAGES:
        if stage in ran:
            stages[stage] = {
                "result": stage_result(stage, needs), "commit": args.sha,
                "run": args.run_url, "date": now, "files": sorted(new_files[stage]),
            }
            continue
        old = old_stages.get(stage)
        if not old:
            continue
        kept = []
        for file in old.get("files", []):
            source = old_dir.joinpath(file)
            target = args.result_dir.joinpath(file)
            # never overwrite a file of this run (e.g. charts/index.html)
            if source.is_file() and not target.exists():
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(source, target)
                kept.append(file)
        stages[stage] = {**old, "files": kept}
        print(f"Kept {len(kept)} files of {stage} from commit {old.get('commit', '?')[:8]}")

    args.result_dir.joinpath(MANIFEST).write_text(
        json.dumps({"stages": stages}, indent=2), encoding="utf-8")

    lines = [f"Results of the CI stages, newest run: {args.sha[:8]} ({now})",
             f"{args.run_url}", "",
             f"{'Stage':<18}{'Result':<10}{'Commit':<10}{'Date':<22}Run"]
    for stage in STAGES:
        entry = stages.get(stage)
        if entry:
            lines.append(f"{stage:<18}{entry['result']:<10}{entry['commit'][:8]:<10}"
                         f"{entry['date']:<22}{entry['run']}")
        else:
            lines.append(f"{stage:<18}not run yet")
    lines += ["", "Stages that did not run in the newest run show the results of the "
                  "run given in the table."]
    args.result_dir.joinpath(OVERVIEW).write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
