# Design decisions

Why the template is built the way it is, and what each choice costs. For people who maintain the template or
plan to change it. Before you reverse a decision, read its trade-off.

Back to the [docs index](../README.md).

## One workflow, one local action

**Decision.** All jobs of the build are in `.github/workflows/ci.yml`. The optional label workflows are
separate files. The local action `.github/actions/godot-prepare` holds the steps that prepare a Godot project
(export templates, version check, version number, import, export folders).

**Why.** One file is easy to read from top to bottom. Two jobs (`build` and `android-release`) need the shared
steps, and repeating them would let the copies drift apart.

**Trade-off.** `actionlint` does not check the scripts inside the local action, so check them by hand when you change them.
A reusable workflow was not used, because it adds files without removing much.

## A public build image, pinned by digest

**Decision.** The jobs run in `barichello/godot-ci`, pinned by tag and digest.

**Why.** You have no image to build, host or pay for. The digest means the image cannot change without a commit.
A custom image, as in the GitLab template this one started from, needs a registry and a job to build it.

**Trade-off.** You trust one maintainer's image, and its Android SDK is older than the one Godot 4.7 documents. If the image disappears, the
jobs fail, see [Recovery](../guides/recovery.md#the-build-image-disappeared-or-changed).

## The version is the tag plus the run number

**Decision.** The version in the game is `vX.Y.Z.<run number>`, written into `config/version`, and release tags
are `vX.Y.Z`.

**Why.** The number is unique for every build, so a tester can say exactly which build they have. The version
uses dots only, because macOS rejects other characters in a version number.

**Trade-off.** The fourth number is not meaningful to players. The run number is per workflow, so it does not
restart when you move to another repository.

## Markers in commit messages choose the release size

**Decision.** `[increment:major]`, `[increment:minor]` and `[increment:none]` in commit messages control the
version. The workflow reads major and minor from every commit since the last release tag, and `none` only from
the pushed commit.

**Why.** It needs no extra tool, and it works with the squash-merge title that teams already write. Scanning
all commits since the last tag means a run that GitHub skipped cannot lose a marker.

**Trade-off.** A typo falls back to a patch release. The markers also work only if the squash setting uses the
pull request description.

## The tag is created with the release, on the built commit

**Decision.** The release job creates the tag through the release API at `GITHUB_SHA`. The workflow never
pushes a tag or a commit.

**Why.** The tag is exactly on the commit that was built, and no job needs write access to the code. A branch
rule that requires pull requests does not block it.

**Trade-off.** A failed run can leave the version unused, so the next run may pick it. For this reason, the
release job refuses to touch a tag that points at another commit.

## Secrets live in the `release` environment

**Decision.** The itch.io key and the Android signing secrets are environment secrets. The environment allows
only `main`. Signing happens in its own job, `android-release`.

**Why.** A branch or pull request in the same repository can edit the workflow. Environment secrets and the
branch limit stop such a change from reading the keys.

**Trade-off.** GitHub's documentation says environments need a paid plan in private repositories, and required reviewers on private repositories need Enterprise. Check your own plan, see
[Plans and private repositories](../guides/settings.md#plans-and-private-repositories). The design also needs
a separate job for Android, which repeats some steps.

## Other builds use the debug key

**Decision.** Pull requests and non-release builds sign Android with the debug key that is in the image.

**Why.** These builds need no secrets, so a fork or a branch can still check that Android exports.

**Trade-off.** Those APKs are for testing only, and they cannot update a release install.

## Publishing is easy to stop

**Decision.** Nothing is published from a pull request, a draft, a fork, a re-run of an old commit, or a
repository that still has the placeholder project name (or itch.io name). `AUTO_PUBLISH=false` turns merge
publishing off, and a manual run with **Publish** releases.

**Why.** An accidental release is hard to undo, and a fresh repository from the template should never publish
before it is set up. With only the itch.io placeholder as a guard,
creating a repository from the template would release an unconfigured `godot-template` build on its first commit.
The same goes for a half-set-up Steam upload. The template repository itself is skipped on pushes (GitHub marks
it as a template), so it cannot publish either.

**Trade-off.** More switches to understand. The default is still "every merge releases", so the simple case
stays simple.

## GOG uses a private copy of GOG's tool, and is off by default

**Decision.** The GOG job runs a short script in the repository (`.github/scripts/gog-upload.sh`) that downloads GOG's
Pipeline Builder from a private address you provide and runs `build-game` for each platform that has a project file in
`gog/`. The client secret is added to a temporary copy of the project file.

**Why.** GOG gives the tool only to developers whose game it has accepted, and the download needs a Developer Portal
login, so the workflow cannot fetch it from GOG. Keeping the secret out of the committed project files lets the files
stay in the repository. Pointing every depot at the exported build removes a setting that would otherwise differ
between computers.

**Trade-off.** You must keep a private copy of the tool and check that GOG's terms allow it. GOG's documentation does
not describe two-factor sign-in for automation, so the job passes the account password. A project file made with GOG's
Build Creator may need more settings than the starting points in `gog/` have.

## Steam uses Valve's steamcmd directly, and is off by default

**Decision.** The Steam job downloads `steamcmd` and runs a short script in the repository
(`.github/scripts/steam-upload.sh`). It uploads without putting the build live unless `STEAM_BRANCH` is set.

**Why.** The popular Steam action downloads and runs a young command line tool at run time, with your Steam
login, and wraps it in many options this template does not need. A script you can read, calling Valve's own
tool, is easier to trust. An upload that does not go live is easy to undo, and a script cannot set the
`default` branch live anyway.

**Trade-off.** There is more code to maintain here. Check your first real upload against a test app first. Logging in uses a saved `config.vdf`, which expires and needs renewing now and
then.

## Pull requests are not made drafts automatically

**Decision.** No workflow turns new pull requests into drafts. People choose **Create draft pull
request** themselves.

**Why.** GitHub's workflow token is not allowed to convert a pull request to a
draft, so the workflow would need a personal access token or a GitHub App. A stored credential with that power
is more risk than the feature is worth.

**Trade-off.** Someone who forgets the draft step starts a full build. That costs minutes and nothing else.

## Squash merging, and draft pull requests are skipped

**Decision.** The setup recommends squash merges with the pull request title and description as the message.
Draft pull requests do not start the workflow.

**Why.** One commit per change keeps the history readable and makes the markers easy to find. Skipping drafts
saves minutes while people are still working.

**Trade-off.** GitHub reports a skipped required check on a draft as passed, but a draft cannot be merged
anyway.

## Bash scripts

**Decision.** The helper scripts are bash.

**Why.** They run on Linux, macOS, WSL and Git Bash, and the build image runs bash too, so one language does
everything.

**Trade-off.** PowerShell and Command Prompt users need Git Bash. The docs list the manual steps for people
who cannot run the scripts.

## Checks and tests are optional

**Decision.** The workflow checks that the game exports, and nothing about the code. A GDScript format check
and a GdUnit4 test job are switches in `ci.yml` (`CHECK_GDSCRIPT` and `RUN_TESTS`, both off by default). Godot Doctor is a
recipe, not part of the template.

**Why.** The right framework (GdUnit4, GUT, none) depends on the game, and an empty test job would give false
confidence. The addons also have to be kept out of the exported game, which is a per-project choice.

**Trade-off.** Out of the box, a green build proves that the game exports, not that it works. See
[Checks and tests](../extras/checks-and-tests.md) for the options.

## Labels come from workflows, not from the forms

**Decision.** Optional workflows add version, platform and `needs-triage` labels to issues, and area and
release-size labels to pull requests. They use only the built-in token and `pull_request` (not
`pull_request_target`), so they skip pull requests from forks.

**Why.** An issue form cannot build a label from what the user types. `pull_request_target` runs with write
access, which is easy to use unsafely.

**Trade-off.** Fork pull requests get no labels, so a maintainer adds them by hand. See
[Automatic labels](../extras/automatic-labels.md).

## Platforms are switches, not workflow edits

**Decision.** `BUILD_WEB`, `BUILD_LINUX`, `BUILD_WINDOWS` and `BUILD_MACOS` in the `env` block leave a platform out
of the builds, the releases and the stores. People do not edit the export loop, the file check, the itch.io
pushes and the release packaging by hand.

**Why.** A platform used to appear in four places in the workflow, and a missed place broke the run. A switch is one line, it
can use the `github` context (for example to skip a platform on pull requests only), and the Version job can
check it.

**Trade-off.** The workflow has more `if` lines. The Steam and GOG scripts must also check the switches, so they stop with
an error when a depot ID or project file exists for a platform that has no build.

## A draft for another commit stops the release

**Decision.** With `RELEASE_TYPE: "draft"`, a re-run for the same commit replaces its own draft. If a draft
for the same version exists for another commit, the release job fails and asks you to publish or delete that draft.

**Why.** You may have edited the notes of the old draft. Replacing it would destroy that work without asking. A draft
also has no tag, so publishing a draft for the wrong commit would tag the wrong code.

**Trade-off.** Someone has to publish or delete the old draft by hand before the run can finish.

## A failing test stops the build

**Decision.** With `RUN_TESTS: "true"`, the Export job waits for the Tests job. If a test fails, Export and
everything after it is skipped.

**Why.** Nothing is published from a commit that fails its tests. Running tests next to the export would let
the export finish and publish anyway, unless every later job checked the tests too.

**Trade-off.** A run takes longer, because the tests and the export run one after the other.

## Docs

**Decision.** The docs have one short quick start in the README and separate pages by task. Diagrams are
written in Mermaid.

**Why.** A newcomer needs seven steps, not eight hundred lines. GitHub draws Mermaid, and each diagram sets
its own colours so it reads in light and dark mode.

**Trade-off.** There are more files to keep consistent. The index and the link check manage that.
