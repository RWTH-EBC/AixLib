# Continuous integration of AixLib

## In short

Every push to AixLib starts the CI (continuous integration). It tests automatically that
the models still work with your changes:

- the models can be checked (translated) and the examples simulated with Dymola,
- the simulation results of the examples still match the stored **reference results**
  (regression test),
- documentation, style and names follow the guidelines.

While you work, a push tests only the models **affected** by your changes, so you get
feedback quickly. Before a pull request is merged, the **whole library** is tested once
(full CI). The results come as a comment in your pull request and on an overview page
with all logs and plots.

What you have to do as a developer:

1. Push your branch and open a pull request (a draft is fine). The CI posts its results
   in the pull request.
2. Fix the stages marked ❌ **failed**: they block the merge. Look at the findings ⚠️ of
   the informative stages in the models you changed.
3. If the results of an example change on purpose, delete its reference result: the CI
   creates a new one (see [Reference results](#reference-results)).
4. Request a review. The full CI runs, and the pull request can be merged when it passes.

The CI runs on GitHub Actions (`.github/workflows/modelica-ci.yml`). Dymola jobs run on a
self-hosted runner of the institute, OpenModelica jobs on runners of GitHub.

## Stages

The same names are used in the pull request comment and on the overview page.

| Stage | What it does | Blocks the merge |
|---|---|---|
| Create reference results | Creates missing reference results with Dymola (new examples, or a reference result deleted on purpose) and pushes them to your branch | yes |
| Check HTML documentation | Checks the HTML of the model documentation; corrections come as a pull request from the branch `correct_HTML_<branch>` | yes |
| Check models (Dymola) | Checks (translates) the models | yes |
| Simulate models (Dymola) | Simulates the examples | yes |
| Regression test (Dymola) | Compares the simulation results of the examples with their reference results | yes |
| Style check (Dymola) | Style of the changed models | no, informative |
| Naming guideline | Names in the changed files | no, informative |
| Conversion script | Changes of the public interface that can break models of users, and a draft of the conversion script for them (see [Conversion script](#conversion-script)) | no, informative |
| Check models (OpenModelica) | Checks the models with OpenModelica | no, informative |
| Simulate models (OpenModelica) | Simulates the examples with OpenModelica | no, informative |
| Create whitelists | Lists of models that fail in Dymola and are not tested; only with a commit keyword | – |

**Informative** stages report problems but do not block the merge: the pull request can
be merged even when they have findings (⚠️). They are still worth a look:

- Style check and naming guideline only look at the models you changed: please fix
  their findings.
- OpenModelica: AixLib is developed for Dymola, many models do not yet work in
  OpenModelica. These stages show which; please do not add new errors with your changes.
- Conversion script: models of users may break with your changes. Add the conversion
  (see [Conversion script](#conversion-script)) or explain in the pull request why none is
  needed.

## What runs when

| Event | What is tested |
|---|---|
| Push to a branch | Only the **affected models**: the classes you changed and all examples that use them (also through inheritance, redeclarations, media and resources). Quick feedback while you work. |
| Push with a [commit keyword](#commit-keywords) | Only the stages of the keyword, e.g. `ci_html` runs only *Check HTML documentation*; `ci_full` tests the whole library right away. |
| Review requested, or draft pull request marked *Ready for review* | The **full CI**: the whole library. Starts automatically. |
| Push to `main` | The full CI. |
| *Actions → Modelica CI (Dymola) → Run workflow* | The full CI, or the stages given as keywords in the field *ci_keywords*. |

A pull request can only be merged when the status **Modelica CI / full** is green: the full
CI must have passed on the **latest commit** of the pull request. Every new push sets this
status back to *pending*; request the review again (or use *Run workflow*) after your last
changes. A second review request while the full CI runs does not start it twice.

The job *Affected models* lists in its summary which classes it counts as changed and
which examples it selected. Changes that select no model (for example a resource that no
model names) are listed there as well; the full CI tests them.

## Where to find the results

- **Pull request comment** *Modelica CI results*: a table with the result of every stage,
  failed regression tests and changed reference results with links to plots. It is
  updated after every run; with failed regression tests or new reference results a new
  comment is posted at the end of the pull request (and you get a notification).
- **Overview page** `https://rwth-ebc.github.io/AixLib/<branch>/index.html`: failed
  stages first (switch *Pipeline order* for the order of the pipeline), with the files to
  look at, e.g. the error log of each package with the number of models with errors, and
  the reference results that differ from `main`. Stages that did not run in the newest
  run show the results of their last run.

## Reference results

- **New example**: add the regression script (`AixLib/Resources/Scripts/Dymola/...mos`) and
  push. The CI creates the missing reference result with Dymola, pushes it to your branch
  (commit *CI message from github-actions ...*), shows plots in the pull request comment and
  starts again on that commit.
- **Intended change of results**: delete the reference result
  (`AixLib/Resources/ReferenceResults/Dymola/AixLib_..._<Model>.txt`) in your commit. The CI
  creates it again as above. Check the plots before you ask for a review.
- After the CI pushed to your branch: **pull before you push again**.

## Conversion script

Users have models that use or extend AixLib classes. If a pull request removes or moves
a class, removes a parameter or connector, or adds a parameter without default value,
these models fail with the new version. A conversion script lets Dymola update them
automatically when they are opened with the new version.

The stage *Conversion script* compares the public interface with `main` (also for classes
that inherit a change) and writes a **draft** of the script for the changes that the
conversion script of the next version does not cover yet. The pull request comment shows
the changes and the draft, the overview page links it. What to do:

1. Open the draft, check every line and decide the `TODO` lines: e.g. keep a removed class
   in `AixLib.Obsolete`, give a new parameter a default value, or replace a removed
   parameter with `convertElement` if it was renamed.
2. Save it as `AixLib/Resources/Scripts/ConvertAixLib_from_<old>_to_<new>.mos`, or add the
   lines to this script if it exists already, and add the entry shown in the comment to the
   conversion annotation of `AixLib/package.mo`.
3. A change that needs no conversion is marked as handled by a comment in the script with
   the class in quotes and the name, e.g. `// "AixLib.Fluid.X" port_c: no conversion needed`.

The stage reads the Modelica code with a simple parser, not with a Modelica tool: it does
not see e.g. a changed meaning of a parameter, and the draft is a starting point.

## Commit keywords

Words in the commit message (exact words, anywhere in the message) start only some stages
or change the scope. In *Run workflow* they go into the field *ci_keywords*.

| Keyword | Effect |
|---|---|
| `ci_full` | Full CI (whole library) |
| `ci_changed_only` | Only the affected models, also in a manual run |
| `ci_reference_check`, `ci_html`, `ci_style_check`, `ci_check_naming`, `ci_check`, `ci_simulate`, `ci_regression_test`, `ci_om_check`, `ci_om_simulate`, `ci_conversion_check` | Only this stage |
| `ci_create_model_whitelist`, `ci_create_example_whitelist` | Create and push the whitelist of models that fail the check / simulation in Dymola |

Examples:

```bash
# only the HTML check, e.g. after correcting documentation
git commit -m "Correct the documentation of the boiler models" -m "ci_html"

# whole library right away, without requesting a review
git commit -m "Change the default media of the storage models" -m "ci_full"

# only the regression test of the affected examples
git commit -m "Adjust the time constant of the boiler sensors" -m "ci_regression_test"
```

`-m` a second time adds a line to the commit message; in GitHub Desktop or the web editor
write the keyword into the description. Do not mention keywords in commit messages by
accident: `ci_check` in a sentence starts only the check stage.

## Pull requests from forks

The Dymola runner never runs code from forks, so a pull request from a fork gets no CI and
cannot get the status *Modelica CI / full*. A maintainer pushes the branch of the fork to
this repository and opens a pull request from there.

## Troubleshooting

- **Status *Modelica CI / full* stays pending**: request a review again or start
  *Run workflow* on the branch without keywords.
- **Jobs wait for a long time**: there is one Dymola runner; jobs of other branches run first.
- **Dymola jobs fail before testing** (license, image): see the log of the job; the runner
  needs access to the RWTH license server.

## For maintainers

- Requirements of the runner, registry and GitHub settings: header of
  `.github/workflows/modelica-ci.yml`.
- **Pinned tools**: ModelicaPyCI and BuildingsPy are installed from fixed commits (`env` in
  `modelica-ci.yml` and `ibpsa-merge.yml`: `MODELICAPYCI`, `BUILDINGSPY`,
  `BUILDINGSPY_REFERENCES`). To update, replace the commit in both files on a branch, push
  with the keyword `ci_full` and merge when the full CI passes. A change in ModelicaPyCI
  therefore never changes the AixLib CI unnoticed.
- The IBPSA merge is a separate manual workflow, see `.github/IBPSA_MERGE.md`.
