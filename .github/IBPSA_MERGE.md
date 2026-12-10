# IBPSA merge

AixLib contains a copy of the [IBPSA library](https://github.com/ibpsa/modelica-ibpsa) with the
prefix `AixLib` instead of `IBPSA` (e.g. `AixLib.Fluid.Movers`). These models are developed in
IBPSA: in AixLib they are locked for editing (`__Dymola_LockedEditing="Model from IBPSA"`) and
excluded from the AixLib tests (`ci/whitelist/ibpsa_whitelist.txt`), because IBPSA tests them.
Fix bugs in these models in IBPSA, not in AixLib.

To take over changes of IBPSA, IBPSA is merged into AixLib from time to time (last merges:
#1515 in 2024, #1596 / #1597 in 2025). The merge itself is automated; checking and adapting
AixLib afterwards is manual work and can take some weeks.

## 1. Start the merge

Actions → **IBPSA merge** → Run workflow (on `main`):

- `ibpsa_ref`: branch, tag or commit of modelica-ibpsa, e.g. `master` or a release tag
- `branch`: new branch for the merge (default `IBPSA_Merge`, must not exist)

The workflow ([.github/workflows/ibpsa-merge.yml](workflows/ibpsa-merge.yml)) merges IBPSA,
updates the IBPSA whitelist, locks the merged models, pushes the branch, starts the Modelica CI
on it and opens a pull request with the label `ibpsamerge`. If AixLib is already up to date, it
stops with a notice.

The pull request contains a **merge report** (also in the summary of the workflow run):

- models new from IBPSA and models removed in IBPSA, with the AixLib models that use the
  removed ones,
- if a new conversion script was created: AixLib models that use classes renamed by its
  `convertClass` entries,
- a check of `version` and the `conversion` entries in `AixLib/package.mo`.

The report only finds full class names (e.g. `AixLib.Fluid.Movers.FlowControlled_dp`), not
references via `import` or relative names. The Modelica CI finds the rest.

Work on the branch like on any other branch: pull before you push, as the CI pushes new
reference results to the branch.

## 2. Conversion script and version

If the latest IBPSA conversion script is not yet part of AixLib, the merge

- creates `AixLib/Resources/Scripts/ConvertAixLib_from_<old>_to_<new>.mos` from it
  (`IBPSA` replaced by `AixLib`),
- adds it to the `conversion` annotation in `AixLib/package.mo` and
- raises `version` in `AixLib/package.mo` to the next minor version.

Check the version number (release planning), the new `conversion` entry and the script.

## 3. Adapt the AixLib models

AixLib models that are not from IBPSA may use classes that IBPSA renamed or changed:

- Apply the new conversion script to the AixLib packages in Dymola, or adapt the models manually.
- Check the result: in 2025 the conversion script also changed things it should not have
  (#1597: "revert bad changes by conversion script", "fix conversion script using convertElement").
- Check `package.order` files and the user's guide of changed packages.
- The merge does not delete models that were removed in IBPSA (see the merge report). Remove
  them (or move them to `Obsolete`) together with their scripts and reference results, and adapt
  the AixLib models that use them.

## 4. Modelica CI and reference results

The Modelica CI runs on the branch (a full pipeline takes several hours).

- Model check / simulation errors: fix the AixLib models (see 3.).
- Failed regression tests: look at the plots linked in the CI summary comment. If the change is
  expected from the IBPSA changes, delete the reference result in
  `AixLib/Resources/ReferenceResults/Dymola`; the CI creates a new one, pushes it and restarts.
  Write the reason in the pull request (#1597: new input filters, linear bypass behaviour).
- Merge `main` into the branch regularly while the work takes longer.

## 5. Finish

When the CI is green and the changes are reviewed, merge the pull request. If the version was
raised, plan the AixLib release.
