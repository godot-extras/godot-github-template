# Checks and tests

Optional jobs that check your game before it is built: code formatting, scene checks and unit tests. Each is
either off by default or a recipe you add.

Back to the [docs index](../README.md).

| Check | Looks at | Needs | Stops the build? |
| ----- | -------- | ----- | ---------------- |
| [GDScript format](#check-gdscript-formatting) | The spacing and layout of your .gd files | A switch in ci.yml (CHECK_GDSCRIPT) | No, it is a separate check |
| [Godot Doctor](#check-scenes-with-godot-doctor) | Scenes and resources: unassigned @export variables, empty strings, your own rules | An addon and a job | Yes |
| [GdUnit4 tests](#run-tests-before-the-build) | How your code behaves | An addon, tests you write and a switch (RUN_TESTS) | Yes |

The Godot Doctor recipe adds a job and an addon to your game. GdUnit4 adds an addon and tests. Keep addons and tests out of the exported game with an
`exclude_filter` in each preset of `export_presets.cfg`, as each section says. If you use more than one recipe,
put all their folders in the same `exclude_filter`.

## Check GDScript formatting

A formatter keeps everybody's code looking the same, so pull requests show real changes and not spacing.
The template has an optional job for it, built on [GDScript Toolkit](https://github.com/Scony/godot-gdscript-toolkit)
(`gdformat`). It is off by default. To turn it on, set `CHECK_GDSCRIPT: "true"` in the `env` block of `ci.yml`.

What it does:

- It installs `gdtoolkit` at the pinned version (`GDTOOLKIT_VERSION` in the job, currently 4.5.0) and runs
  `bash tools/gdscript-format/run.sh --check`. That script runs `gdformat --check` on every `.gd` file in
  `GODOT_PROJECT_DIR`, except those under `addons/` and `.godot/`. Addons are always left out, in CI and on
  your computer.
- It fails when a file would be changed, and prints which one. It never changes your files.
- It is a separate check and does not stop the build. To make it block merging, add **GDScript format** to the
  required checks of your rule for `main`, see [Protecting main](../guides/protect-main.md#rules-for-main).

To fix a failure, run the same script without `--check`, and commit the result:

```bash
pip install "gdtoolkit==4.5.0"
bash tools/gdscript-format/run.sh          # formats your files
bash tools/gdscript-format/run.sh --check  # only reports, changes nothing
```

Do not run `gdformat` on the whole project folder by hand, because it would also reformat addons. Everyone
should use the same `gdtoolkit` version as the job. Otherwise the formatter and the check may disagree.

Things to know:

- `gdformat` has few options: a line length and tabs or spaces. Godot's own style uses tabs, which is the default.
- GDScript Toolkit can lag behind new GDScript syntax. A file it cannot parse (`Unexpected token`) fails the job. If your project uses newer syntax, leave
  the check off until the toolkit supports it.
- It formats code but does not look for mistakes. The toolkit also has `gdlint` for that. You can add it to the
  same step if you want it.

A badly formatted file fails the job with the file name and a clear message. Addons are ignored, and with the
switch off the job is skipped. `tools/gdscript-format/run.sh --check` fails on unformatted files, a plain run
formats them, and addon files are left unchanged.

## Check scenes with Godot Doctor

[Godot Doctor](https://github.com/codevogel/godot_doctor) checks scenes and resources, not code. It reports an
`@export` variable that was never assigned (for example a texture) or an empty string, and it can run your own
rules, such as "health must be above 0". That catches a common beginner problem: a scene that breaks at runtime
because a reference was never filled in. It is useful without any hand-written tests, which makes it a good
first check. [GdUnit4](#run-tests-before-the-build) tests code. The two do different jobs and can run
side by side.

Set it up once:

1. Copy `addons/godot_doctor` from the [release](https://github.com/codevogel/godot_doctor/releases) into
   `project/addons/`. You do not need the `examples` folder inside it. Enable the plugin in **Project → Project
   Settings → Plugins**.
2. Make a **GodotDoctorValidationSuite** resource, for example `project/validation/suite.tres`. Switch on
   `generate_suite_contents` and put your scene folders in `directories_to_include`, for example `res://src`.
   Switch on `treat_warnings_as_errors` if you want empty strings to fail the check too.
3. Open `addons/godot_doctor/settings/godot_doctor_settings.tres` and add your suite to `validation_suites`.
   While you are there, switch off `check_for_updates_on_startup` and `show_welcome_dialog`, which have no use in CI.
4. Keep the addon and the suite out of the game: add `addons/godot_doctor/*, validation/*` to the
   `exclude_filter` of each preset in `export_presets.cfg` (separate entries with commas).

Then add a job. In place of `<image>`, use the same `barichello/godot-ci:...@sha256:...` image as the other jobs:

```yaml
  validate:
    name: Godot Doctor
    needs: version
    runs-on: ubuntu-24.04
    timeout-minutes: 15
    container:
      image: <image>
    steps:
      - uses: actions/checkout@v7
        with:
          lfs: true
          persist-credentials: false

      - uses: ./.github/actions/godot-prepare
        with:
          project-dir: ${{ env.GODOT_PROJECT_DIR }}
          version: ${{ needs.version.outputs.version }}

      - name: Check scenes and resources with Godot Doctor
        working-directory: ${{ env.GODOT_PROJECT_DIR }}
        run: godot --headless --editor --quit-after 100 -- --run-godot-doctor
```

Add `validate` to `needs` in the `build` job, so it reads `needs: [version, tests, validate]`. Then add the same kind
of condition for it to the `if:` of the `build` job, next to the one for `tests`:

```yaml
    if: ${{ !cancelled() && needs.version.result == 'success' && contains(fromJSON('["success","skipped"]'), needs.tests.result) && needs.validate.result == 'success' }}
```

The Godot Doctor job runs on every run, so it must succeed. Use `contains(fromJSON('["success","skipped"]'), needs.validate.result)`
instead if you give the job its own `if:` that can skip it. Do the same in the `android-release` job if you want
its release build to wait for the check. The command exits with a failure code when a check fails, so a bad scene stops the build.

When a scene has an unassigned texture or an empty name, the job fails with messages such as `sprite_texture is not
a valid instance` and `player_name is empty`, and the build does not run. The `--quit-after 100` is a safety stop. If
a large project needs longer, raise the two timeout settings described in the Godot Doctor README. Its README
also shows how to write a JUnit report and a job summary.

## Run tests before the build

The template can run [GdUnit4](https://godot-gdunit-labs.github.io/gdUnit4/latest/advanced_testing/cmd/) tests
before it builds. It is off by default. To turn it on:

1. Put the GdUnit4 addon in `project/addons/gdUnit4` and your tests in `project/test`.
2. Set `RUN_TESTS: "true"` in the `env` block of `ci.yml`.
3. Keep the addon and the tests out of the game: in each preset in `export_presets.cfg`, set
   `exclude_filter="addons/gdUnit4/*, test/*"`. Without it the export can crash Godot (exit code 132). If you
   also use Godot Doctor, put both sets of folders in the same `exclude_filter`.

What it does:

- A **Tests** job runs `addons/gdUnit4/runtest.sh --headless --ignoreHeadlessMode -a res://test` in
  `GODOT_PROJECT_DIR`. The job fails with a clear message if `addons/gdUnit4` is missing.
- The **Export** job waits for it. If the tests fail, Export and everything after it is skipped, so nothing is
  published. The Android release build also waits for the tests.
- With the switch off, the Tests job is skipped and nothing else changes.

GdUnit4 refuses to run without a display unless you pass both `--headless` and `--ignoreHeadlessMode`. The
template passes both. Tests that depend on mouse or keyboard input do not work in headless mode.

Make **Tests** a required check in your rule for `main`, see [Protecting main](../guides/protect-main.md#rules-for-main).

Another framework,
[GUT](https://gut.readthedocs.io/en/latest/Command-Line.html), works the same way with its own command line.
To use it, change the command in the **Run the GdUnit4 tests** step of the `tests` job. The image has no
display, so tests must run headless.
