# Troubleshooting

A red cross on the **Actions** tab means a step failed. Click the run, then the red job, then the step with the red cross, and read its message. Then look the message up here.

<details>
<summary>Show a failed run</summary>

<img src="../images/run-failed.png" width="420" alt="A failed run on GitHub: the Export job has a red cross and the jobs after it are skipped">
</details>

Back to the [docs index](../README.md).

## Setting up

| Message or symptom | Cause and fix |
| ------------------ | ------------- |
| `bash: command not found`, or the script opens in an editor instead of running | Run the script with Git Bash (Windows) or a normal terminal. Start the command with `bash`, as in `bash tools/local-project-setup/run.sh`. |
| `gh auth login` fails with `x509: certificate signed by unknown authority` | This is common on a work network that inspects traffic. Unlike a browser, the `gh` tool does not use the Windows certificate store. Do not turn certificate checks off. Export your trusted root certificates to a file and point `gh` at it for that terminal: `$env:SSL_CERT_FILE = "C:\path\to\roots.pem"` (PowerShell). Ask your IT team for the approved bundle, or export the roots from the Windows certificate store. On the machine where we found this problem, that fixed it. |
| The template repository itself does not build when I push | This is by design: GitHub marks it as a template, and the workflow skips template repositories on pushes. Start a run by hand from the **Actions** tab (**Run workflow**). A game made from the template builds normally. |
| I pushed and no build started | Open the **Actions** tab. If workflows are switched off, click the green button to enable them. The workflow starts only for pull requests and pushes to `main`, and not for draft pull requests. |
| First pull request run is slow | The runner is downloading the image. Later runs are only a little faster, because hosted runners do not keep it. |

## The build fails

| Message or symptom | Cause and fix |
| ------------------ | ------------- |
| `There is no project.godot in ...` | `GODOT_PROJECT_DIR` in the `env` block of `ci.yml` does not match the folder that holds `project.godot`. Use `.` if it is at the repository root. |
| `Missing or empty export: exports/...` | The preset name or export path does not match. Check the preset names, the paths in `export_presets.cfg`, and `PROJECT_NAME`. |
| `The project was last saved with Godot X, but the build image has Godot Y` | Someone saved the project with another Godot version. Open it with the version of the image and revert the `config/features` change, or update the image on purpose, see [Updating Godot](releases.md#updating-godot-or-the-build-image). |
| `No export template found` or an export preset error from Godot | The preset name is wrong or missing. Names are case-sensitive. |
| `project.godot has no config/version line` | Add `config/version="0.0.0"` under `[application]` in `project/project.godot`. |
| `RELEASE_TYPE must be release, prerelease or draft`, or a similar message about `ANNOUNCE`, `ARTIFACT_RETENTION_DAYS`, `DEPLOY_PAGES` or the `BUILD_` switches | A value in the `env` block of `ci.yml` is wrong, so the **Version** job fails the run (on pull requests too). Read the message, fix the value (all values are quoted strings, for example `"true"`), and push again. At least one of `BUILD_WEB`, `BUILD_LINUX`, `BUILD_WINDOWS` and `BUILD_MACOS` must be `"true"`, and `DEPLOY_PAGES` needs `BUILD_WEB`. See [Customising](../extras/customizing.md). |
| The **Tests** job is red, and **Export** and the jobs after it are skipped | `RUN_TESTS` is on and a test failed, so nothing is built or published. Open the **Tests** job and read which test failed. If the message says there is no `addons/gdUnit4`, add the addon, see [Checks and tests](../extras/checks-and-tests.md#run-tests-before-the-build). |
| A check called **GDScript format** is red | A file is not formatted, or the formatter cannot read a newer GDScript feature. Run `bash tools/gdscript-format/run.sh` and commit the result, see [Checks and tests](../extras/checks-and-tests.md#check-gdscript-formatting). |
| A check called **Godot Doctor** is red | A scene has an unassigned `@export` variable or an empty string, or it fails one of your own rules. The log names the node and the problem, see [Checks and tests](../extras/checks-and-tests.md#check-scenes-with-godot-doctor). |
| The export crashes (exit code 132) after you add an addon such as GdUnit4 | Keep the addon and its tests out of the export with an `exclude_filter` in each preset, see [Checks and tests](../extras/checks-and-tests.md). |
| Checkout fails with an LFS error | The LFS quota is used up, or the files were never pushed. Check **Settings → Billing** and `git lfs ls-files`. |
| The web build fails to start, or has no sound, in the browser | See [Web export](../extras/web-export.md). |

## Versions and releases

| Message or symptom | Cause and fix |
| ------------------ | ------------- |
| I merged and got a patch release, but I asked for a minor one | The marker was not in the commit message on `main`. Check the squash setting under [Versions and releases](releases.md#versions-and-releases). |
| Release not created after a merge | The commit message contained `[increment:none]`, `AUTO_PUBLISH` is `false`, `PROJECT_NAME` is still `godot-template`, `ITCHIO_USERNAME` is still the placeholder (with `DEPLOY_ITCH` on), `STEAM_APP_ID` is empty (with `DEPLOY_STEAM` on), the `gog/` files are missing or have `REPLACE_` values (with `DEPLOY_GOG` on), the run was a re-run of an old commit, or the run was not on `main`. Look at the **Version** job's output. |
| Version looks wrong | Check the highest `vX.Y.Z` tag. Tags without the `v`, or with a suffix such as `-beta`, are ignored. |
| `Tag vX already points to ..., not to this commit` | A run failed earlier and a later push took the same version. Re-run the workflow for the newest commit on `main`. |
| `A draft release for vX already exists for another commit` | `RELEASE_TYPE` is `"draft"`, and a draft for this version was made by an earlier commit, for example because you merged again before you published it. The workflow does not replace it, because that could destroy notes you edited. Publish the draft or delete it on the **Releases** page, then re-run the workflow, see [Release types](releases.md#release-types). |
| The release job: `Resource not accessible by integration` or a tag rule error | The repository or organisation limits tokens, or a tag ruleset blocks the Actions app. See [GitHub settings](settings.md). |
| Run waits for approval | A required reviewer is set on the `release` environment, or a fork pull request needs approval. |
| A leaked key, a bad release, a lost keystore | See [Recovery](recovery.md). |

## itch.io, Steam and Android

| Message or symptom | Cause and fix |
| ------------------ | ------------- |
| `BUTLER_API_KEY secret is missing` | Add it as an environment secret in `release` (**Settings → Environments → release**). A repository secret works too. |
| Butler: project not found | Create the itch.io project first, with a slug equal to `PROJECT_NAME`, under `ITCHIO_USERNAME`. |
| `Please verify your account's email address before uploading a build` (Butler) | The itch.io account has not confirmed its email address. Confirm it on itch.io, then re-run the failed **Upload to itch.io** job. The API key and the project name were accepted if you got this far. |
| The itch.io page shows downloads but no **Run game** button | Open **Edit game → Uploads** on itch.io, and tick **This file will be played in the browser** for the `html` upload. Also check that **Kind of project** is **HTML**. |
| The **Upload to Steam** job fails | See [When the upload fails](../extras/steam.md#when-the-upload-fails). |
| The **Upload to GOG** job fails | See [When the upload fails](../extras/gog.md#when-the-upload-fails). |
| The **GitHub Pages** deployment fails or times out | Re-run the job. If it keeps failing, check that **Settings → Pages → Source** is **GitHub Actions**, and that your plan allows Pages for this repository. The release itself is not affected, see [Customising](../extras/customizing.md#publish-the-web-build-on-github-pages). |
| `BUILD_ANDROID is true but the ... secret is missing` | Add the three Android secrets to the `release` environment, or set `BUILD_ANDROID` to `"false"`. |

## Secrets and plans

| Message or symptom | Cause and fix |
| ------------------ | ------------- |
| A secret is empty in a job | The job does not run in the `release` environment, or the secret is stored somewhere else. Only jobs with `environment: release` can read environment secrets. |
| A secret has the right value, but the job still fails to use it | The saved secret may include a hidden newline. In PowerShell, `"value" | gh secret set NAME` adds one. Use `gh secret set NAME --body "value"`, or the setup script, which avoids the problem. |
| The `release` environment is missing, or its secrets cannot be used, on a private repository | GitHub's documentation says environments need a public repository or a paid plan, though GitHub may differ for your account. If yours refuses them, use repository secrets and remove the `environment: release` lines, see [Plans and private repositories](settings.md#plans-and-private-repositories). |

## Labels

| Message or symptom | Cause and fix |
| ------------------ | ------------- |
| No labels appear on my issue or pull request | The label workflows run only for issues made with the bug report form, and for pull requests from branches in the same repository, not forks. See [Automatic labels](../extras/automatic-labels.md). |
