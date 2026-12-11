"""Overview page of the CI results of a branch on GitHub Pages (index.html).

Shows every stage with its result and the files to look at: error logs with the number
of models with errors per package, plots of failed regression tests, reference results
that differ from the main branch, naming violations. Failed stages come first; a switch
on the page shows the stages in the order of the pipeline instead.
Stages that did not run in the newest run show the results kept from an earlier run
(see keep_stage_results.py, ci_stages.json).

Called by the publish job of .github/workflows/modelica-ci.yml after keep_stage_results.py.
The same script is used by AixLib and BESMod (--stages selects the stages of a library).
"""
import argparse
import html
import json
import re
from collections import defaultdict
from pathlib import Path

# stage id -> (title, what the stage does, informative only)
# Same titles as in the pull request comment (modelica-ci.yml) and in .github/CI.md
STAGES = {
    "reference_check": ("Create reference results",
                        "Creates missing reference results of the regression tests with Dymola and pushes "
                        "them to the branch (new examples, or a reference result deleted on purpose).", False),
    "html_check": ("Check HTML documentation",
                   "Checks the HTML of the model documentation. Corrections come as a pull request "
                   "from the branch correct_HTML_<branch>.", False),
    "model_check": ("Check models (Dymola)", "Checks (translates) the models with Dymola.", False),
    "simulate": ("Simulate models (Dymola)", "Simulates the examples with Dymola.", False),
    "regression": ("Regression test (Dymola)",
                   "Compares the simulation results of the examples with their reference results.", False),
    "style_check": ("Style check (Dymola)", "Checks the style of the changed models.", True),
    "naming_guideline": ("Naming guideline", "Checks the names in the changed files.", True),
    "conversion_check": ("Conversion script",
                         "Compares the public interface with the main branch (removed or moved classes, "
                         "removed parameters and connectors, new parameters without default value) and "
                         "writes a draft of the conversion script for the changes the script does not "
                         "cover yet.", True),
    "om_check": ("Check models (OpenModelica)", "Checks (translates) the models with OpenModelica.", True),
    "om_simulate": ("Simulate models (OpenModelica)", "Simulates the examples with OpenModelica.", True),
    "whitelists": ("Create whitelists",
                   "Creates the lists of models that fail in Dymola and are therefore not tested "
                   "(only with a commit keyword).", False),
}
# Why an informative stage is worth a look (shown in the box of informative findings)
_STYLE_HINT = "Style check and naming guideline look at the models you changed: please fix their findings."
_OM_HINT = ("OpenModelica: the library is developed for Dymola. These stages show which models do not yet "
            "work in OpenModelica; please do not add new errors with your changes.")
_CONVERSION_HINT = ("Conversion script: models of users may break with your changes. Check the draft, decide "
                    "its TODO lines and add it to the conversion script of the next version, or explain "
                    "in the pull request why no conversion is needed.")
INFORMATIVE_HINTS = {"style_check": _STYLE_HINT, "naming_guideline": _STYLE_HINT,
                     "om_check": _OM_HINT, "om_simulate": _OM_HINT, "conversion_check": _CONVERSION_HINT}
HIDDEN = re.compile(r"^OM_check/status/|^ci_stages\.(json|txt)$|^index\.html$|/funnel_comp/"
                    r"|^conversion/conversion_(summary\.md|check\.json)$")
ERROR_MARK = "Error in model"
REFERENCE_CHANGES = "reference_changes"   # plots main vs. branch (ModelicaPyCI compare_reference_results)
NAMING_VIOLATION = re.compile(r"^\d+: Name ", re.MULTILINE)

# class -> (sort rank, badge text)
STATUS = {
    "fail": (0, "failed"),
    "warn": (1, "findings · does not block"),
    "ok": (2, "passed"),
    "skip": (3, "not run"),
}


def read_text(path: Path):
    try:
        return path.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return None


def count_errors(path: Path):
    text = read_text(path)
    return None if text is None else text.count(ERROR_MARK)


def package_of(name: str):
    """AixLib.Fluid-error_log.txt -> AixLib.Fluid"""
    return re.sub(r"-(error|check)_log\.txt$", "", name)


def plural(number: int, word: str):
    return f"{number} {word}{'' if number == 1 else 's'}"


def status_class(result: str, informative: bool):
    if result == "success":
        return "ok"
    if result == "failure":
        return "warn" if informative else "fail"
    return "skip"   # skipped, cancelled, not run yet


def link(path: str, text: str = None):
    return f'<a href="{html.escape(path)}">{html.escape(text or path)}</a>'


def naming_violations(files: list, result_dir: Path):
    """Number of naming violations (the naming job never fails, it only writes the file)."""
    total = 0
    for file in files:
        if Path(file).name == "naming_violations.txt":
            total += len(NAMING_VIOLATION.findall(read_text(result_dir / file) or ""))
    return total


def reference_changes(result_dir: Path):
    """Reference results that differ from the main branch: list of (name, plot file)."""
    folder = result_dir / REFERENCE_CHANGES
    if not folder.is_dir():
        return []
    return [(path.stem, f"{REFERENCE_CHANGES}/{path.name}")
            for path in sorted(folder.glob("*.html")) if path.name != "index.html"]


def stage_details(stage: str, files: list, result_dir: Path):
    """HTML parts with the files of a stage (error logs first) and the findings to link at the top."""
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
            text = "–" if errors is None else plural(errors, "model")
            log_links = " · ".join(link(entry[k], label) for k, label in (("error", "errors"), ("check", "full log"))
                                   if k in entry)
            rows.append(f'<tr><td>{html.escape(package)}</td><td class="{cls} num">{text}</td><td>{log_links}</td></tr>')
            if errors:
                findings.append((f"{package}: {plural(errors, 'model')} with errors", log))
        parts.append('<table class="logs"><thead><tr><th>Package</th><th>With errors</th><th>Logs</th></tr></thead>'
                     f'<tbody>{"".join(rows)}</tbody></table>')
    if charts:
        main_index = [c for c in charts if c == "charts/index.html"]
        packages = [c for c in charts if c != "charts/index.html"]
        items = [link(c, "All plots") for c in main_index]
        items += [link(c, c.split("/")[1]) for c in packages]
        label = "Plots of failed tests" if stage == "regression" else "Plots"
        parts.append(f'<p class="files"><span class="label">{label}</span> {" · ".join(items)}</p>')
        findings.append(("Plots of the failed regression tests" if stage == "regression"
                         else "Plots", (main_index or packages)[0]))
    if other:
        if not findings:
            # e.g. style check log, naming violations, regression logs without plots
            findings += [("Draft of the conversion script" if f.endswith("_draft.mos") else Path(f).name, f)
                         for f in other]
        items = " · ".join(link(f) for f in other)
        parts.append(f'<p class="files"><span class="label">Files</span> {items}</p>')
    return parts, findings


def reference_block(changes: list):
    """Reference results of the branch that differ from main (card Create reference results)."""
    items = "".join(f"<li>{link(path, name)}</li>" for name, path in changes)
    verb = "differs" if len(changes) == 1 else "differ"
    return (f'<div class="refchanges"><p><strong>{plural(len(changes), "reference result")} of this branch '
            f'{verb} from the main branch</strong> (created in this or an earlier run). Plots main vs. branch: '
            f'{link(REFERENCE_CHANGES + "/index.html", "all plots")}</p><ul>{items}</ul></div>')


def build(result_dir: Path, branch: str, run_url: str, scope: str, affected_check: str, affected_simulate: str,
          stage_ids=None):
    manifest_file = result_dir / "ci_stages.json"
    stages = json.loads(manifest_file.read_text(encoding="utf-8")).get("stages", {}) if manifest_file.is_file() else {}
    newest_run = run_url or max((s.get("run", "") for s in stages.values()), default="")
    newest = [s for s in stages.values() if s.get("run") == newest_run]
    commit = newest[0]["commit"][:8] if newest else "?"
    date = newest[0]["date"] if newest else ""
    changes = reference_changes(result_dir)
    listed = {path for _, path in changes} | {f"{REFERENCE_CHANGES}/index.html"}
    selected = {stage: STAGES[stage] for stage in (stage_ids or STAGES)}
    blocking, informative, cards = [], [], []
    for order, (stage, (title, description, is_informative)) in enumerate(selected.items()):
        entry = stages.get(stage)
        result = entry.get("result", "skipped") if entry else "skipped"
        files = entry.get("files", []) if entry else []
        listed.update(files)
        parts, findings = stage_details(stage, files, result_dir) if entry else ([], [])
        if stage == "naming_guideline" and result == "success":
            violations = naming_violations(files, result_dir)
            if violations:
                result = "failure"   # findings: the job itself never fails
                path = next(f for f in files if Path(f).name == "naming_violations.txt")
                findings = [(plural(violations, "naming violation"), path)] + [f for f in findings if f[1] != path]
        cls = status_class(result, is_informative)
        rank, badge = STATUS[cls]
        if result == "cancelled":
            badge = "cancelled"
        extra_badge = ""
        if stage == "reference_check":
            if entry and result == "success" and not [f for f in files if not HIDDEN.search(f)]:
                parts.insert(0, '<p class="none">No new reference results were created in this run.</p>')
            if changes:
                parts.append(reference_block(changes))
                extra_badge = f'<span class="badge info">{len(changes)} changed</span>'
                if cls in ("ok", "skip"):
                    rank = 1.5   # after the findings: has to be reviewed
        if not entry:
            parts.append('<p class="none">Not run yet on this branch.</p>')
        elif not parts:
            parts.append('<p class="none">No result files.</p>')
        origin = ""
        if entry and entry.get("run") != newest_run:
            origin = (f'<p class="origin">Not run in the newest run: results of commit '
                      f'{html.escape(entry["commit"][:8])} ({html.escape(entry.get("date", ""))}), '
                      f'{link(entry["run"], "workflow run")}</p>')
        if cls == "fail":
            blocking.append((stage, title, findings))
        elif cls == "warn":
            informative.append((stage, title, findings))
        kind = ' <span class="kind">informative</span>' if is_informative else ""
        cards.append((rank, order,
                      f'<section class="stage {cls}" id="{stage}" data-rank="{rank}" data-order="{order}">'
                      f'<h2><span class="badge {cls}">{html.escape(badge)}</span>{extra_badge}'
                      f'{html.escape(title)}{kind}</h2><p class="desc">{html.escape(description)}</p>'
                      f'{origin}{"".join(parts)}</section>'))

    def attention_list(entries):
        items = []
        for stage, title, findings in entries:
            sub = "".join(f"<li>{link(path, label)}</li>" for label, path in findings[:8])
            more = (f'<li><a href="#{stage}">… all in {html.escape(title)} below</a></li>'
                    if len(findings) > 8 else "")
            fallback = "" if findings else "<li>No result files: see the log of the job in the workflow run</li>"
            items.append(f'<li><a href="#{stage}"><strong>{html.escape(title)}</strong></a>'
                         f'<ul>{sub}{more}{fallback}</ul></li>')
        return "".join(items)

    summary = ""
    if blocking:
        summary += ('<section class="attention fail"><h2>❌ Failed: where to look</h2>'
                    '<p>These stages block the merge. Fix the errors, or ask a maintainer if they are not '
                    f'caused by your changes.</p><ul>{attention_list(blocking)}</ul></section>')
    else:
        summary += ('<section class="attention ok"><h2>✅ All required stages passed</h2>'
                    '<p>No stage blocks the merge.</p></section>')
    if changes:
        items = "".join(f"<li>{link(path, name)}</li>" for name, path in changes)
        summary += ('<section class="attention info"><h2>🔍 Changed reference results: please review</h2>'
                    '<p>The simulation results of these examples change with this branch. Compare the plots '
                    f'main vs. branch ({link(REFERENCE_CHANGES + "/index.html", "all plots")}) and explain the '
                    f'change in the pull request.</p><ul>{items}</ul></section>')
    if informative:
        hints = list(dict.fromkeys(INFORMATIVE_HINTS[s] for s, _, _ in informative if s in INFORMATIVE_HINTS))
        hint_text = "".join(f"<li>{html.escape(h)}</li>" for h in hints)
        summary += ('<section class="attention warn"><h2>⚠️ Findings of informative stages</h2>'
                    '<p><strong>Informative</strong> means: the stage reports problems but does not block the '
                    'merge, the pull request can be merged even with findings. They are still worth a look:</p>'
                    f'<ul class="hints">{hint_text}</ul><ul>{attention_list(informative)}</ul></section>')

    if scope == "changed" and affected_check:
        scope_text = (f"Only the models affected by the changes were tested: {affected_check} to check, "
                      f"{affected_simulate} examples to simulate. The whole library is tested when a "
                      f"review is requested.")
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

    cards.sort(key=lambda card: (card[0], card[1]))   # by status; the switch on the page re-sorts
    return TEMPLATE.format(
        branch=html.escape(branch), commit=html.escape(commit), date=html.escape(date),
        run=link(newest_run, "workflow run") if newest_run else "",
        scope=f'<p class="scope">{html.escape(scope_text)}</p>' if scope_text else "",
        summary=summary, sections="".join(card[2] for card in cards), other=other)


TEMPLATE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>CI results {branch}</title>
<style>
:root {{ --bg:#fff; --fg:#1f2328; --muted:#59636e; --line:#d1d9e0; --card:#f6f8fa;
  --ok:#1a7f37; --ok-bg:#dafbe1; --fail:#cf222e; --fail-bg:#ffebe9; --warn:#9a6700; --warn-bg:#fff8c5;
  --info:#0969da; --info-bg:#ddf4ff; --skip:#59636e; --skip-bg:#eff2f5; --link:#0969da; }}
@media (prefers-color-scheme: dark) {{ :root {{ --bg:#0d1117; --fg:#e6edf3; --muted:#9198a1; --line:#3d444d;
  --card:#151b23; --ok:#3fb950; --ok-bg:#12261e; --fail:#f85149; --fail-bg:#2d1214; --warn:#d29922;
  --warn-bg:#272115; --info:#4493f8; --info-bg:#121d2f; --skip:#9198a1; --skip-bg:#1f242c; --link:#4493f8; }} }}
* {{ box-sizing:border-box; }}
body {{ margin:0; background:var(--bg); color:var(--fg); font:15px/1.5 system-ui,-apple-system,"Segoe UI",sans-serif; }}
main {{ max-width:960px; margin:0 auto; padding:24px 16px 48px; }}
a {{ color:var(--link); text-decoration:none; }} a:hover {{ text-decoration:underline; }}
h1 {{ font-size:22px; margin:0 0 4px; }} h2 {{ font-size:16px; margin:0; }}
.meta, .desc, .origin, .none {{ color:var(--muted); margin:4px 0; }}
.scope {{ margin:8px 0; }}
section {{ border:1px solid var(--line); border-radius:8px; padding:12px 16px; margin:12px 0; background:var(--card); }}
section.stage.fail {{ border-left:4px solid var(--fail); }} section.stage.warn {{ border-left:4px solid var(--warn); }}
section.stage.ok {{ border-left:4px solid var(--ok); }} section.stage.skip {{ border-left:4px solid var(--line); }}
.attention p {{ margin:6px 0 0; }}
.attention.fail {{ background:var(--fail-bg); border-color:var(--fail); }}
.attention.warn {{ background:var(--warn-bg); border-color:var(--warn); }}
.attention.ok {{ background:var(--ok-bg); border-color:var(--ok); }}
.attention.info {{ background:var(--info-bg); border-color:var(--info); }}
.attention ul {{ margin:6px 0 0; padding-left:20px; }}
.attention, .refchanges {{ overflow-wrap:anywhere; }}
.badge {{ display:inline-block; font-size:12px; font-weight:600; padding:1px 8px; border-radius:10px; margin-right:6px; vertical-align:1px; }}
.badge.ok {{ color:var(--ok); background:var(--ok-bg); }} .badge.fail {{ color:var(--fail); background:var(--fail-bg); }}
.badge.warn {{ color:var(--warn); background:var(--warn-bg); }} .badge.skip {{ color:var(--skip); background:var(--skip-bg); }}
.badge.info {{ color:var(--info); background:var(--info-bg); }}
.kind {{ font-size:12px; font-weight:400; color:var(--muted); border:1px solid var(--line); border-radius:10px; padding:0 6px; margin-left:6px; vertical-align:1px; }}
.toolbar {{ display:flex; flex-wrap:wrap; align-items:center; gap:8px 16px; margin:24px 0 4px; }}
.toolbar h2 {{ font-size:18px; margin-right:auto; }}
.switch {{ display:inline-flex; border:1px solid var(--line); border-radius:6px; overflow:hidden; font-size:13px; }}
.switch button {{ border:0; background:var(--bg); color:var(--fg); padding:4px 10px; cursor:pointer; font:inherit; }}
.switch button[aria-pressed="true"] {{ background:var(--fg); color:var(--bg); }}
.legend {{ font-size:13px; color:var(--muted); margin:4px 0 8px; }} .legend .badge {{ margin:0 4px 0 10px; }}
.refchanges {{ margin-top:8px; padding:8px 12px; border-radius:6px; background:var(--info-bg); }}
.refchanges p {{ margin:0; }} .refchanges ul {{ margin:4px 0 0; padding-left:20px; }}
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
<div class="toolbar"><h2>All stages</h2>
<div class="switch" role="group" aria-label="Order of the stages">
<button type="button" data-sort="rank" aria-pressed="true">Failed first</button>
<button type="button" data-sort="order" aria-pressed="false">Pipeline order</button>
</div></div>
<p class="legend">Status:<span class="badge fail">failed</span>blocks the merge
<span class="badge warn">findings</span>informative stage, does not block the merge
<span class="badge ok">passed</span><span class="badge skip">not run</span>in this run or not yet</p>
<div id="stages">
{sections}
</div>
{other}
</main>
<script>
(function () {{
  var box = document.getElementById("stages");
  var buttons = document.querySelectorAll(".switch button");
  function apply(key, remember) {{
    var cards = Array.prototype.slice.call(box.children);
    cards.sort(function (a, b) {{
      var d = key === "rank" ? parseFloat(a.dataset.rank) - parseFloat(b.dataset.rank) : 0;
      return d || parseInt(a.dataset.order, 10) - parseInt(b.dataset.order, 10);
    }});
    cards.forEach(function (card) {{ box.appendChild(card); }});
    buttons.forEach(function (b) {{ b.setAttribute("aria-pressed", String(b.dataset.sort === key)); }});
    if (remember) {{ try {{ localStorage.setItem("ci-stage-order", key); }} catch (e) {{}} }}
  }}
  buttons.forEach(function (b) {{ b.addEventListener("click", function () {{ apply(b.dataset.sort, true); }}); }});
  var saved = null;
  try {{ saved = localStorage.getItem("ci-stage-order"); }} catch (e) {{}}
  if (saved === "order") apply("order", false);
}})();
</script>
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
    parser.add_argument("--stages", nargs="+", choices=list(STAGES), default=None,
                        help="stages of this library in pipeline order (default: all)")
    args = parser.parse_args()
    page = build(args.result_dir, args.branch, args.run_url, args.scope,
                 args.affected_check, args.affected_simulate, args.stages)
    args.result_dir.mkdir(parents=True, exist_ok=True)
    args.result_dir.joinpath("index.html").write_text(page, encoding="utf-8")
    print(f"Written {args.result_dir / 'index.html'}")


if __name__ == "__main__":
    main()
