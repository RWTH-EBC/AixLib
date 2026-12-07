# Continuous integration of AixLib

The CI runs on GitHub Actions (`.github/workflows/modelica-ci.yml`). Dymola jobs run on a
self-hosted runner of the institute, OpenModelica jobs on runners of GitHub. This page
explains what runs when and what you have to do as a developer.

## What runs when

| Event | What is tested |
|---|---|
| Push to a branch | Only the **affected models**: the classes you changed and all examples that use them (also through inheritance, redeclarations, media and resources). Quick feedback while you work. |
| Review requested, or draft pull request marked *Ready for review* | The **full CI**: the whole library. Starts automatically. |
| Push to `main` | The full CI. |
| *Actions → Modelica CI (Dymola) → Run workflow* | The full CI, or the stages given as keywords (see below). |

A pull request can only be merged when the status **Modelica CI / full** is green: the full
CI must have passed on the **latest commit** of the pull request. Every new push sets this
status back to *pending*; request the review again (or use *Run workflow*) after your last
changes. A second review request while the full CI runs does not start it twice.

The job *Affected models* lists in its summary which classes it counts as changed and
which examples it selected. Changes that select no model (for example a resource that no
model names) are listed there as well; the full CI tests them.

## Where to find the results

- **Pull request comment** *Modelica CI results*: result of every stage, failed regression
  tests and changed reference results with links to plots. It is updated after every run;
  with failed regression tests or new reference results a new comment is posted (and you
  get a notification).
- **Overview page** `https://rwth-ebc.github.io/AixLib/<branch>/index.html`: every stage
  with its result and the files to look at, e.g. the error log of each package with the
  number of models with errors. Stages that did not run in the newest run show the
  results of their last run.

### Stages

| Stage | Blocks the merge | What it does |
|---|---|---|
| Reference results | yes | Creates missing reference results (see below) |
| HTML check | yes | Checks the HTML documentation; errors are corrected in a pull request from the branch `correct_HTML_<branch>` |
| Check, Simulate, Regression test (Dymola) | yes | Checks the models, simulates the examples, compares with the reference results |
| Style check, Naming guideline | no | Style and names of the changed models: please look at the findings |
| Check, Simulate (OpenModelica) | no | Same with OpenModelica, for information |

## Reference results

- **New example**: add the regression script (`AixLib/Resources/Scripts/Dymola/...mos`) and
  push. The CI creates the missing reference result with Dymola, pushes it to your branch
  (commit *CI message from github-actions ...*), shows plots in the pull request comment and
  starts again on that commit.
- **Intended change of results**: delete the reference result
  (`AixLib/Resources/ReferenceResults/Dymola/AixLib_..._<Model>.txt`) in your commit. The CI
  creates it again as above. Check the plots before you ask for a review.
- After the CI pushed to your branch: **pull before you push again**.

## Commit keywords

Words in the commit message (exact words, anywhere in the message) start only some stages
or change the scope. In *Run workflow* they go into the field *ci_keywords*.

| Keyword | Effect |
|---|---|
| `ci_full` | Full CI (whole library) |
| `ci_changed_only` | Only the affected models, also in a manual run |
| `ci_reference_check`, `ci_html`, `ci_style_check`, `ci_check_naming`, `ci_check`, `ci_simulate`, `ci_regression_test`, `ci_om_check`, `ci_om_simulate` | Only this stage |
| `ci_create_model_whitelist`, `ci_create_example_whitelist` | Create and push the whitelist of models that fail the check / simulation in Dymola |

Do not mention keywords in commit messages by accident: `ci_check` in a sentence starts
the check stage.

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
