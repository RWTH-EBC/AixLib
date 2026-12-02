"""Report on an IBPSA merge for the pull request: what needs manual work.

Called by .github/workflows/ibpsa-merge.yml after the merge, the whitelist update and the
locking of the models. Writes a Markdown report with
  1. models removed from IBPSA (the merge does not delete their old copies in AixLib),
  2. AixLib models (not from IBPSA) that use removed classes or classes renamed by a new
     conversion script,
  3. a consistency check of the version and the conversion entries in AixLib/package.mo.
Only reports, changes nothing.
"""
import argparse
import re
import subprocess
from pathlib import Path


def read_whitelist(path):
    return {line.strip() for line in Path(path).read_text(encoding="utf-8").splitlines()
            if line.strip() and not line.strip().endswith("package")}


def class_file(library_root, name):
    return Path(library_root, *name.split(".")).with_suffix(".mo")


def own_model_files(library_root, library, ibpsa_models, merge_library_dir, merge_library):
    """.mo files of AixLib that are not copies of IBPSA models or packages."""
    for path in sorted(Path(library_root, library).rglob("*.mo")):
        rel = path.relative_to(Path(library_root, library))
        if path.name == "package.mo":
            # package.mo files are not on the whitelist: compare with the IBPSA sources
            if Path(merge_library_dir, merge_library, rel).is_file():
                continue
        elif ".".join(path.with_suffix("").relative_to(library_root).parts) in ibpsa_models:
            continue
        yield path


def find_usages(files, class_names, library_root):
    """Map class name -> files that mention it (full name, also as prefix of a nested class)."""
    patterns = {name: re.compile(re.escape(name) + r"(?![A-Za-z0-9_])") for name in class_names}
    usages = {}
    for path in files:
        text = path.read_text(encoding="utf-8", errors="ignore")
        for name, pattern in patterns.items():
            if pattern.search(text):
                usages.setdefault(name, []).append(path.relative_to(library_root).as_posix())
    return usages


def untracked_conversion_scripts(scripts_dir, library):
    """Conversion scripts created by this merge (not yet committed)."""
    result = subprocess.run(
        ["git", "ls-files", "--others", "--exclude-standard", str(scripts_dir)],
        capture_output=True, text=True, check=False)
    return [Path(line) for line in result.stdout.splitlines()
            if Path(line).name.startswith(f"Convert{library}_from_")]


def renamed_classes(conversion_script, merge_library, library):
    text = Path(conversion_script).read_text(encoding="utf-8", errors="ignore")
    pairs = re.findall(r'convertClass\(\s*"([^"]+)"\s*,\s*"([^"]+)"\s*\)', text)
    return {old.replace(merge_library, library, 1): new.replace(merge_library, library, 1)
            for old, new in pairs}


def check_package_mo(library_root, library):
    """Version and conversion entries of the top-level package.mo."""
    problems, notes = [], []
    package_mo = Path(library_root, library, "package.mo")
    text = package_mo.read_text(encoding="utf-8", errors="ignore")
    version = re.search(r'^\s*version\s*=\s*"([^"]+)"', text, re.MULTILINE)
    notes.append(f"`version` in `{library}/package.mo`: `{version.group(1) if version else '?'}`")
    entries = re.findall(r'from\(\s*version\s*=\s*"([^"]+)"\s*,(?:\s*to\s*=\s*"([^"]+)"\s*,)?'
                         r'\s*script\s*=\s*"modelica://([^"]+)"\s*\)', text)
    referenced = set()
    to_versions = []
    for from_version, to_version, script in entries:
        referenced.add(script)
        if not Path(library_root, script).is_file():
            problems.append(f"Script `{script}` (from `{from_version}`) does not exist")
        match = re.search(r"_from_(.+)_to_(.+)\.mos$", script)
        if match:
            to_versions.append(match.group(2))
            if match.group(1) != from_version:
                problems.append(f"`from(version=\"{from_version}\")` does not match the script name `{Path(script).name}`")
            if to_version and to_version != match.group(2):
                problems.append(f"`to=\"{to_version}\"` does not match the script name `{Path(script).name}`")
    scripts_dir = Path(library_root, library, "Resources", "Scripts")
    new_scripts = {s.name for s in untracked_conversion_scripts(scripts_dir, library)}
    for script in sorted(scripts_dir.glob(f"Convert{library}_from_*.mos")):
        rel = Path(library, "Resources", "Scripts", script.name).as_posix()
        if rel in referenced:
            continue
        if script.name in new_scripts:
            problems.append(f"The new script `{rel}` is not referenced in the `conversion` annotation")
        else:
            # older scripts, e.g. replaced by another script from the same version
            notes.append(f":warning: `{rel}` (already before this merge) is not referenced in the `conversion` annotation")

    def key(v):
        return [int(p) if p.isdigit() else p for p in re.split(r"[.]", v)]
    if version and to_versions:
        latest = max(to_versions, key=key)
        notes.append(f"latest conversion: to `{latest}`")
        if key(latest) > key(version.group(1)):
            problems.append(f"`version=\"{version.group(1)}\"` is lower than the latest conversion target `{latest}`")
    return problems, notes


def natural_sorted(paths):
    return sorted(paths, key=lambda p: [int(t) if t.isdigit() else t for t in re.split(r"(\d+)", p.name)])


def details(summary, lines):
    if not lines:
        return []
    return ["<details>", f"<summary>{summary}</summary>", "", *lines, "", "</details>", ""]


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--old-whitelist", required=True, help="ibpsa_whitelist.txt before the merge")
    parser.add_argument("--new-whitelist", default="ci/whitelist/ibpsa_whitelist.txt")
    parser.add_argument("--library", default="AixLib")
    parser.add_argument("--library-root", default=".", help="Folder that contains the library package")
    parser.add_argument("--merge-library", default="IBPSA")
    parser.add_argument("--merge-library-dir", default="modelica-ibpsa", help="Clone of modelica-ibpsa")
    parser.add_argument("--output", required=True)
    args = parser.parse_args()

    old = read_whitelist(args.old_whitelist)
    new = read_whitelist(args.new_whitelist)
    removed = sorted(old - new)
    added = sorted(new - old)
    own_files = list(own_model_files(args.library_root, args.library, new,
                                     args.merge_library_dir, args.merge_library))

    lines = ["## IBPSA merge report", ""]
    lines += [f"Models new from IBPSA: **{len(added)}** · removed in IBPSA: **{len(removed)}** · "
              f"AixLib models checked (not from IBPSA): {len(own_files)}", ""]
    lines += details(f"New models ({len(added)})", [f"- `{m}`" for m in added])

    # 1. + 2. removed models
    usages = find_usages(own_files, removed, args.library_root)
    if removed:
        lines += ["### Removed in IBPSA", "",
                  "The merge keeps the old copies. Delete them (or move them to `Obsolete`) "
                  "together with their scripts and reference results, and adapt the AixLib "
                  "models that use them.", "",
                  "| Class | Old copy in AixLib | Used by AixLib models |", "|---|---|---|"]
        for name in removed:
            exists = "yes" if class_file(args.library_root, name).is_file() else "no"
            used = "<br>".join(f"`{f}`" for f in usages.get(name, [])) or "-"
            lines.append(f"| `{name}` | {exists} | {used} |")
        lines.append("")

    # 2. renamed classes of a new conversion script
    scripts_dir = Path(args.library_root, args.library, "Resources", "Scripts")
    new_scripts = untracked_conversion_scripts(scripts_dir, args.library)
    lines += ["### Conversion", ""]
    if new_scripts:
        lines.append("New conversion script: " + ", ".join(f"`{s.as_posix()}`" for s in new_scripts)
                     + ". Apply it to the AixLib models (convertElement / convertModifiers need Dymola).")
        merge_scripts = natural_sorted(
            Path(args.merge_library_dir, args.merge_library, "Resources", "Scripts", "Conversion").glob("*.mos"))
        if merge_scripts:
            renames = renamed_classes(merge_scripts[-1], args.merge_library, args.library)
            rename_usages = find_usages(own_files, renames, args.library_root)
            if rename_usages:
                lines += ["", "AixLib models that use classes renamed by `convertClass`:", "",
                          "| Old name | New name | Used by |", "|---|---|---|"]
                for old_name, files in sorted(rename_usages.items()):
                    lines.append(f"| `{old_name}` | `{renames[old_name]}` | "
                                 + "<br>".join(f"`{f}`" for f in files) + " |")
            else:
                lines += ["", f"No AixLib model uses one of the {len(renames)} classes renamed by `convertClass`."]
    else:
        lines.append("No new conversion script: AixLib already contains the latest IBPSA conversion script.")
    lines.append("")

    # 3. package.mo
    problems, notes = check_package_mo(args.library_root, args.library)
    lines += ["### `package.mo`", "", *[f"- {n}" for n in notes]]
    lines += [f"- :x: {p}" for p in problems] or ["- Conversion entries consistent with the scripts"]
    lines.append("")

    Path(args.output).write_text("\n".join(lines), encoding="utf-8")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
