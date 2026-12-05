# Large files and Git LFS

Games have big binary files: images, audio, models and fonts. Git is built for text, so large files make a
repository slow and hard to clone. This page covers the limits, when to use Git LFS, how to turn it on and how
to move an existing repository to it.

Back to the [docs index](../README.md).

## The limits to know

These are GitHub's numbers, read on 2026-12-05. See
[About large files on GitHub](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github).

- A file larger than **50 MiB** causes a warning when you push it.
- A file larger than **100 MiB** is **blocked**. Use Git LFS for it, or keep it out of the repository.
- A repository should stay small: ideally under 1 GB. GitHub strongly recommends staying under 5 GB.
- Git LFS has its own storage and download limits per plan, see
  [Is GitHub right for me?](../getting-started/is-github-right-for-me.md#large-files).

## Do you need Git LFS?

Use this rule of thumb:

- **Small projects with a few small images and sounds:** no. Plain Git is fine.
- **Many or large binary files** (music, textures, models), or files that change often: yes.
- **Source art** such as `.psd`, `.blend` or `.xcf` files: consider keeping these **outside** the game
  repository, in a shared drive or a separate repository. They are large, and the game does not need them.

Every Git LFS file you check out counts against the download limit, and the workflow checks out the project
on every run. A big asset set can use up the free quota fast, see [Caveats and risks](../guides/risks.md).

## Turn it on for a new project

Do this before you add the large files.

1. Everybody who works on the game installs [Git LFS](https://git-lfs.com/) and runs `git lfs install` once.
2. Open `.gitattributes`. It ends with a commented block of patterns. Remove the `#` from the file types you
   use, and add any others (for example `*.fbx` or `*.mp4`).
3. Commit `.gitattributes` **first**, then add the assets.
4. Check with `git lfs ls-files` that your large files are listed.

Do not put Godot's `.import` files or `.uid` files in LFS. They are small text files that Git can merge.

The workflow already fetches LFS files (`lfs: true` in the checkout steps), so the builds work without
changes.

## Move an existing repository to Git LFS

Large files that are already in the history stay there and keep the repository large, even if you start
using LFS now. To move them, you have to **rewrite the history**. That changes every commit that touched the
files, so take care.

1. Tell everyone. Nobody should push while you do this.
2. Make a full backup copy of the repository.
3. Install Git LFS, and in a fresh clone run `git lfs migrate import`, for example:

   ```bash
   git lfs migrate import --include="*.png,*.wav,*.ogg" --everything
   ```

   Read the [`git lfs migrate` manual](https://github.com/git-lfs/git-lfs/blob/main/docs/man/git-lfs-migrate.adoc)
   first. `--everything` rewrites all branches and tags.
4. Check the result: `git lfs ls-files`, and open the project in Godot.
5. Push with `git push --force-with-lease --all` and `git push --force --tags`. Branch rules on `main` may
   block this, so you may have to turn them off for a moment.
6. Everyone makes a **fresh clone**. Old clones and open branches do not match the new history.

The rewritten history changes the commit IDs, so **tags change too**. A release tag that now points to a
different commit breaks the workflow's version checks and any link to it. If people use your releases,
think hard before you rewrite history. The safe alternative is to use LFS for **new** files only.

## Lock files that cannot be merged

Two people who edit the same binary file cannot merge their changes. Git LFS can lock a file so that only one
person can change it. Mark the types as lockable in `.gitattributes`:

```text
*.psd filter=lfs diff=lfs merge=lfs -text lockable
```

Then use `git lfs lock <file>` before you edit, and `git lfs unlock <file>` when you are done. See the
[`git lfs lock` manual](https://github.com/git-lfs/git-lfs/blob/main/docs/man/git-lfs-lock.adoc). Locking
only works while everyone uses it, so agree on it as a team.
