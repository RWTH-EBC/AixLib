"""Overview page of the CI results of a branch on GitHub Pages (index.html).

Shows every stage with its result and the files to look at: error logs with the number
of models with errors per package, plots of failed regression tests, naming violations.
Stages that did not run in the newest run show the results kept from an earlier run
(see keep_stage_results.py, ci_stages.json).

Called by the publish job of .github/workflows/modelica-ci.yml after keep_stage_results.py.
"""
import argparse
import html
import json
import re
from collections import defaultdict
from pathlib import Path

# stage id -> (title, short description, informative only)
STAGES = {
    "reference_check": ("Reference results", "Creates missing reference results of the regression tests", False),
    "html_check": ("HTML documentation", "HTML syntax of the model documentation", False),
    "model_check": ("Check (Dymola)", "Checks the models", False),
    "simulate": ("Simulate (Dymola)", "Simulates the examples", False),
    "regression": ("Regression test (Dymola)", "Compares the results of the examples with the reference results", False),
    "style_check": ("Style check (Dymola)", "Style of the changed models", True),
    "naming_guideline": ("Naming guideline", "Names in the changed files", True),
    "om_check": ("Check (OpenModelica)", "Checks the models with OpenModelica", True),
    "om_simulate": ("Simulate (OpenModelica)", "Simulates the examples with OpenModelica", True),
    "whitelists": ("Whitelists", "Creates the whitelists of models that fail in Dymola", False),
}
HIDDEN = re.compile(r"^OM_check/status/|^ci_stages\.(json|txt)$|^index\.html$|/funnel_comp/")
ERROR_MARK = "Error in model"


def count_errors(path: Path):
    try:
        return path.read_text(encoding="utf-8", errors="ignore").count(ERROR_MARK)
    except OSError:
        return None


def package_of(name: str):
    """AixLib.Fluid-error_log.txt -> AixLib.Fluid"""
    return re.sub(r"-(error|check)_log\.txt$", "", name)


def status(result: str, informative: bool):
    if result == "success":
        return "passed", "ok"
    if result == "failure":
        return ("failed, does not block", "warn") if informative else ("failed", "fail")
    if result == "cancelled":
        return "cancelled", "skip"
    return "not run", "skip"


def link(path: str, text: str = None):
    return f'<a href="{html.escape(path)}">{html.escape(text or path)}</a>'


def stage_details(stage: str, files: list, result_dir: Path):
    """HTML with the files of a stage, error logs first."""
    logs = defaultdict(dict)
    charts, other = [], []
    for file in sorted(files):
        if HIDDEN.search(file):
            continue
        name = Path(file).name
        if name.endswith(("-error_log.txt", "-check_log.txt")):
            kind = "error" if name.endswith("-error_log.txt") else "check"
            logs[(str(Path(file).parent), package_of(name))][kind] = file
        elif file.startswith("charts/") and name == "index.html":
            charts.append(file)
        elif file.startswith("charts/"):
            continue  # single plots, linked from the chart indexes
        else:
            other.append(file)
    parts, findings = [], []
    if logs:
        rows = []
        for (_, package), entry in sorted(logs.items(), key=lambda item: item[0][1]):
            log = entry.get("error") or entry.get("check")
            errors = count_errors(result_dir / log)
            cls = "fail" if errors else "ok"
            text = "–" if errors is None else f"{errors} model{'s' if errors != 1 else ''}"
            log_links = " · ".join(link(entry[k], label) for k, label in (("error", "errors"), ("check", "full log"))
                                   if k in entry)
            rows.append(f'<tr><td>{html.escape(package)}</td><td class="{cls} num">{text}</td><td>{log_links}</td></tr>')
            if errors:
                findings.append((f"{package}: {errors} model{'s' if errors != 1 else ''} with errors", log))
        parts.append('<table class="logs"><thead><tr><th>Package</th><th>With errors</th><th>Logs</th></tr></thead>'
                     f'<tbody>{"".join(rows)}</tbody></table>')
    if charts:
        main_index = [c for c in charts if c == "charts/index.html"]
        packages = [c for c in charts if c != "charts/index.html"]
        items = [link(c, "All plots") for c in main_index]
        items += [link(c, c.split("/")[1]) for c in packages]
        parts.append(f'<p class="files"><span class="label">Plots</span> {" · ".join(items)}</p>')
        findings.append(("Plots of failed regression tests" if stage == "regression"
                         else "Plots", (main_index or packages)[0]))
    if other:
        if not findings:
            # e.g. style check log, naming violations, regression logs without plots
            findings += [(Path(f).name, f) for f in other]
        items = " · ".join(link(f) for f in other)
        parts.append(f'<p class="files"><span class="label">Files</span> {items}</p>')
    if not parts:
        parts.append('<p class="none">No result files.</p>')
    return "".join(parts), findings


def build(result_dir: Path, branch: str, run_url: str, scope: str, affected_check: str, affected_simulate: str):
    manifest_file = result_dir / "ci_stages.json"
    stages = json.loads(manifest_file.read_text(encoding="utf-8")).get("stages", {}) if manifest_file.is_file() else {}
    newest_run = run_url or max((s.get("run", "") for s in stages.values()), default="")
    newest = [s for s in stages.values() if s.get("run") == newest_run]
    commit = newest[0]["commit"][:8] if newest else "?"
    date = newest[0]["date"] if newest else ""
    listed = set()
    attention, sections = [], []
    for stage, (title, description, informative) in STAGES.items():
        entry = stages.get(stage)
        result = entry.get("result", "skipped") if entry else "skipped"
        text, cls = status(result, informative)
        files = entry.get("files", []) if entry else []
        listed.update(files)
        details, findings = stage_details(stage, files, result_dir) if entry else ('<p class="none">Not run yet.</p>', [])
        origin = ""
        if entry and entry.get("run") != newest_run:
            origin = (f'<p class="origin">Not run in the newest run: results of commit '
                      f'{html.escape(entry["commit"][:8])} ({html.escape(entry.get("date", ""))}), '
                      f'{link(entry["run"], "workflow run")}</p>')
        if result == "failure":
            attention.append((title, cls, findings))
        sections.append(
            f'<section class="stage {cls}" id="{stage}"><h2><span class="badge {cls}">{text}</span> '
            f'{html.escape(title)}</h2><p class="desc">{html.escape(description)}</p>{origin}{details}</section>')

    def attention_list(entries):
        items = []
        for title, cls, findings in entries:
            stage_id = next(k for k, v in STAGES.items() if v[0] == title)
            sub = "".join(f"<li>{link(path, label)}</li>" for label, path in findings[:8])
            more = (f'<li><a href="#{stage_id}">… all in {html.escape(title)} below</a></li>'
                    if len(findings) > 8 else "")
            fallback = "" if findings else "<li>No result files: see the log of the job in the workflow run</li>"
            items.append(f'<li><strong>{html.escape(title)}</strong><ul>{sub}{more}{fallback}</ul></li>')
        return "".join(items)

    blocking = [a for a in attention if a[1] == "fail"]
    informative = [a for a in attention if a[1] != "fail"]
    summary = ""
    if blocking:
        summary += f'<section class="attention fail"><h2>Failed: where to look</h2><ul>{attention_list(blocking)}</ul></section>'
    else:
        summary += '<section class="attention ok"><h2>All required stages passed</h2></section>'
    if informative:
        summary += ('<section class="attention warn"><h2>Informative stages with findings (do not block)</h2>'
                    f'<ul>{attention_list(informative)}</ul></section>')

    if scope == "changed" and affected_check:
        scope_text = (f"Only the affected models were tested: {affected_check} to check, "
                      f"{affected_simulate} examples to simulate.")
    elif scope:
        scope_text = "The whole library was tested."
    else:
        scope_text = ""

    rest = sorted(str(p.relative_to(result_dir)).replace("\\", "/") for p in result_dir.rglob("*") if p.is_file())
    rest = [f for f in rest if f not in listed and not HIDDEN.search(f)]
    other = ""
    if rest:
        other = ('<details class="all"><summary>Other files ({})</summary><ul>{}</ul></details>'
                 .format(len(rest), "".join(f"<li>{link(f)}</li>" for f in rest)))

    return TEMPLATE.format(
        branch=html.escape(branch), commit=html.escape(commit), date=html.escape(date),
        run=link(newest_run, "workflow run") if newest_run else "",
        scope=f'<p class="scope">{html.escape(scope_text)}</p>' if scope_text else "",
        summary=summary, sections="".join(sections), other=other)


TEMPLATE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>CI results {branch}</title>
<style>
:root {{ --bg:#fff; --fg:#1f2328; --muted:#59636e; --line:#d1d9e0; --card:#f6f8fa;
  --ok:#1a7f37; --ok-bg:#dafbe1; --fail:#cf222e; --fail-bg:#ffebe9; --warn:#9a6700; --warn-bg:#fff8c5;
  --skip:#59636e; --skip-bg:#eff2f5; --link:#0969da; }}
@media (prefers-color-scheme: dark) {{ :root {{ --bg:#0d1117; --fg:#e6edf3; --muted:#9198a1; --line:#3d444d;
  --card:#151b23; --ok:#3fb950; --ok-bg:#12261e; --fail:#f85149; --fail-bg:#2d1214; --warn:#d29922;
  --warn-bg:#272115; --skip:#9198a1; --skip-bg:#1f242c; --link:#4493f8; }} }}
* {{ box-sizing:border-box; }}
body {{ margin:0; background:var(--bg); color:var(--fg); font:15px/1.5 system-ui,-apple-system,"Segoe UI",sans-serif; }}
main {{ max-width:960px; margin:0 auto; padding:24px 16px 48px; }}
a {{ color:var(--link); text-decoration:none; }} a:hover {{ text-decoration:underline; }}
h1 {{ font-size:22px; margin:0 0 4px; }} h2 {{ font-size:16px; margin:0; }}
.meta, .desc, .origin, .scope, .none {{ color:var(--muted); margin:4px 0; }}
.scope {{ color:var(--fg); }}
section {{ border:1px solid var(--line); border-radius:8px; padding:12px 16px; margin:12px 0; background:var(--card); }}
section.stage.fail {{ border-left:4px solid var(--fail); }} section.stage.warn {{ border-left:4px solid var(--warn); }}
section.stage.ok {{ border-left:4px solid var(--ok); }} section.stage.skip {{ border-left:4px solid var(--line); }}
.attention.fail {{ background:var(--fail-bg); border-color:var(--fail); }}
.attention.warn {{ background:var(--warn-bg); border-color:var(--warn); }}
.attention.ok {{ background:var(--ok-bg); border-color:var(--ok); }}
.attention ul {{ margin:6px 0 0; padding-left:20px; }}
.badge {{ display:inline-block; font-size:12px; font-weight:600; padding:1px 8px; border-radius:10px; margin-right:6px; vertical-align:1px; }}
.badge.ok {{ color:var(--ok); background:var(--ok-bg); }} .badge.fail {{ color:var(--fail); background:var(--fail-bg); }}
.badge.warn {{ color:var(--warn); background:var(--warn-bg); }} .badge.skip {{ color:var(--skip); background:var(--skip-bg); }}
table {{ border-collapse:collapse; width:100%; margin:8px 0 4px; font-size:14px; }}
th, td {{ text-align:left; padding:4px 8px; border-bottom:1px solid var(--line); }}
th {{ color:var(--muted); font-weight:600; }} td.num {{ white-space:nowrap; }}
td.fail {{ color:var(--fail); font-weight:600; }} td.ok {{ color:var(--muted); }}
.files {{ margin:8px 0 0; overflow-wrap:anywhere; }} .label {{ color:var(--muted); margin-right:6px; }}
details.all {{ margin-top:16px; }} details.all ul {{ columns:2; font-size:13px; overflow-wrap:anywhere; }}
@media (max-width:600px) {{ details.all ul {{ columns:1; }} }}
</style>
</head>
<body>
<main>
<h1>CI results of {branch}</h1>
<p class="meta">Newest run: commit {commit} · {date} · {run}</p>
{scope}
{summary}
{sections}
{other}
</main>
</body>
</html>
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--result-dir", type=Path, default=Path("ci/result"))
    parser.add_argument("--branch", required=True)
    parser.add_argument("--run-url", default="")
    parser.add_argument("--scope", default="", help="full or changed")
    parser.add_argument("--affected-check", default="")
    parser.add_argument("--affected-simulate", default="")
    args = parser.parse_args()
    page = build(args.result_dir, args.branch, args.run_url, args.scope,
                 args.affected_check, args.affected_simulate)
    args.result_dir.mkdir(parents=True, exist_ok=True)
    args.result_dir.joinpath("index.html").write_text(page, encoding="utf-8")
    print(f"Written {args.result_dir / 'index.html'}")


if __name__ == "__main__":
    main()
