# Caveats and risks

What can go wrong or cost you, and what to do about it. If something has already gone wrong, see [Recovery](recovery.md).

Back to the [docs index](../README.md).

**The build image**

- `barichello/godot-ci` is a community image from one maintainer. Its contents run in jobs
  that hold your itch.io key and Android keystore. Pinning the digest means a change arrives
  only when you choose it, but you still trust whoever built that digest. If that is not
  acceptable, build the image from the maintainer's Dockerfile yourself and host it.
- The image is about 2.6 GB, and every job that uses it pulls it. This adds a
  few minutes. It does not change your game.
- Godot logs many `ERROR: Unable to load fontconfig, system font support is disabled` lines, and
  the Android tools print `cannot connect to daemon at tcp:5037`. Both are harmless. Ignore them
  unless an export actually fails.
- An addon in the project can crash the export. Keep addons and tests out of the exported game with an
  `exclude_filter`, see [Checks and tests](../extras/checks-and-tests.md).

**Cost and capacity**

- Public repositories get free hosted runner minutes. Private repositories get a monthly
  allowance that depends on your plan, see [billing for GitHub Actions](https://docs.github.com/en/billing/managing-billing-for-your-products/managing-billing-for-github-actions/about-billing-for-github-actions)
  and [Is GitHub right for me?](../getting-started/is-github-right-for-me.md).
  The `build` job exports four or five platforms one after another, for every update of every pull request.
  It typically takes 1.5 to 2.5 minutes for a small project.
  Use draft pull requests while you are still working, if your plan has them (private repositories on GitHub Free do
  not). Otherwise open the pull request when the work is ready.
- Artifacts are kept for 14 days and count against your storage allowance.
- A release asset can be at most 2 GiB. The template's builds are far smaller.
- With Git LFS, every checkout downloads the LFS files and counts against your bandwidth quota,
  see [About billing for Git LFS](https://docs.github.com/en/billing/managing-billing-for-your-products/managing-billing-for-git-large-file-storage/about-billing-for-git-large-file-storage).
  A big asset repository can use up the quota fast.

**Security**

```mermaid
flowchart LR
    subgraph anybranch ["Any branch, pull request or fork"]
        prrun["Pull request run"]:::step --> exp["Export job<br/>debug key only"]:::build
    end
    subgraph relenv ["release environment, main only"]
        android["Android release build"]:::publish
        itch["Upload to itch.io"]:::publish
        steam["Upload to Steam"]:::publish
        gog["Upload to GOG"]:::publish
        rel["GitHub release<br/>built-in token only"]:::publish
    end
    secrets[("Environment secrets<br/>BUTLER_API_KEY<br/>Android keystore<br/>Steam login<br/>GOG login")]:::secret
    secrets --> android
    secrets --> itch
    secrets --> steam
    secrets --> gog
    prrun -. "cannot read" .-> secrets
    class anybranch,relenv zone
    classDef step fill:#cfe2ff,stroke:#2f6fdc,color:#0b2447
    classDef build fill:#ffe8a3,stroke:#c28a00,color:#3d2c00
    classDef publish fill:#c9f0d3,stroke:#2e9e57,color:#0b3320
    classDef gate fill:#e3d7ff,stroke:#7a56d6,color:#24104f
    classDef stop fill:#e5e7eb,stroke:#6b7280,color:#1f2937
    classDef secret fill:#ffd6d6,stroke:#d33333,color:#4a0d0d
    classDef zone fill:transparent,stroke:#8a8f98,stroke-dasharray:5 4
```

- Secrets belong to the `release` environment, which only `main` can use. Only the Butler
  step, the Android signing step, the Steam and GOG uploads and the release job (with the built-in token) can read them.
  A pull request from a **fork** gets none of them. A branch in the same repository can run its own
  version of the workflow, but it cannot reach the environment, unless you also stored the secrets
  at repository level.
- That protection depends on **Deployment branches and tags: only `main`** in the environment, and
  on a rule that stops people pushing to `main` without review. Without those, anyone with write
  access can edit the workflow on a branch and merge it.
- GitHub's documentation says environments need a paid plan in private repositories, and required reviewers on an environment need Enterprise for private repositories. Check your own plan.
  Branch protection needs Pro. See [Plans and private repositories](settings.md#plans-and-private-repositories).
- Keep the `permissions:` blocks in the workflow. Without them, the token may be broader than
  the jobs need.
- Only `git` and `grep` read commit messages. Nothing runs them as code, so quotes or `$()` in a
  message cannot run commands.
- A release keystore must never be committed. The `.gitignore` files ignore `*.keystore`
  and `*.base64`.
- Actions are referenced by version tag (`@v7`). For stricter supply-chain control,
  pin them to full commit SHAs. Dependabot can still update pinned actions. See
  [Security hardening for GitHub Actions](https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions).

**Exports**

- The macOS build is unsigned and not notarised. Players on macOS see a warning.
- The Windows build is unsigned. `osslsigncode` is in the image if you want to add signing.
- Godot can report errors and still exit with success, so the workflow also checks that every
  expected file exists. It cannot tell whether a file is valid.
- Preset names, export paths, the bundle identifier and `config/version` are the usual
  causes of a failed first run.

**Process**

- The itch.io job and the GitHub release job are independent. One can succeed while the
  other fails. Fix the cause and re-run the failed job.
- Deleting a release does not remove its itch.io builds.
- Tags come from the commit message, so a typo in `[increment:...]` gives a patch release.
- GitHub shows a run for every pull request update. A pull request run cancels its own older
  runs, but each run still uses minutes.
