# Web export

The web build is the one most likely to behave differently from the others. This page covers what the
template exports, what itch.io requires and what to test.

Back to the [docs index](../README.md).

The facts here come from the [Godot web export page](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)
and the [itch.io HTML5 page](https://itch.io/docs/creators/html5), read on 2026-12-05. Check them again for
your Godot version.

## What the template exports

The `html` preset in `project/export_presets.cfg` exports a **single-threaded** web build:

- `variant/thread_support` is off, so the game needs no special server headers.
- `variant/extensions_support` is off (no GDExtensions).
- The progressive web app option is off.

Godot 4.3 and later can export without threads. This export is slower than the multi-threaded one, but it works
on any host, including itch.io, GitHub Pages and a plain file server. To publish the web build on GitHub Pages,
use the `DEPLOY_PAGES` switch, see [Customising](customizing.md#publish-the-web-build-on-github-pages).

## Renderer

On the web, Godot 4 supports only WebGL 2, through the **Compatibility** rendering method. Forward+ and
Mobile do not run on the web. The template project already uses Compatibility. If you change the renderer to
Forward+ for desktop, the web export stops working, so choose the renderer with the web in mind from the
start. See the `rendering/renderer/rendering_method` setting in `project.godot`.

## itch.io limits

For a game that runs in the browser, itch.io asks for a zip with:

- at most 1,000 files after it is extracted,
- paths of at most 240 characters,
- at most 500 MB of extracted content,
- at most 200 MB for any single extracted file.

A Godot web export is a handful of files. The `.wasm` and `.pck` files are the large ones. Large web games load
slowly, and itch.io itself suggests a downloadable build when a game is very big. Keep assets small, and
compress textures and audio.

The `html` upload must be marked **This file will be played in the browser** on the itch.io page
(**Edit game → Uploads**), and the project's **Kind of project** must be **HTML**. See
[Troubleshooting](../guides/troubleshooting.md).

## If you want threads

Turn on **Thread Support** in the `html` preset only if you need it. It then needs two response headers,
`Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp`, which the host
must send. GitHub Pages and most static hosts cannot send them, so the `DEPLOY_PAGES` switch works only with the single-thread export. A cross-origin-isolated page cannot load ads or
third-party content. Godot offers a service-worker workaround under the progressive web app options, and
itch.io has its own setting for the shared-memory feature in the embed options. Read both pages before you
enable threads, and test in several browsers.

## Things that behave differently in a browser

- **Audio.** Browsers block sound until the player clicks or presses a key. Show a "click to start" screen
  first. Since Godot 4.3, the web build plays sounds as samples, which does not support audio effects such as
  reverb.
- **Full screen and mouse capture.** Both need a click from the player first.
- **Saving.** Files are saved in the browser's storage, which the player can clear. Do not rely on it for
  anything that matters.
- **Mobile browsers.** The web build runs on phones, but with less performance. Test it.
- **No threads in your own code.** A single-threaded export cannot use threads or the extra cores.

## Test it before you release

1. Download the `exports` artifact from a pull request's run, and unzip it.
2. Serve the `html` folder from a local web server. Opening `index.html` as a file does not work. The Godot
   page above links a small Python script for this.
3. Open the game in Chrome and Firefox, and on a phone if you target phones. Play for a few minutes with the
   sound on.
4. After the first upload to itch.io, play the game there too. The embed has its own size and settings.

A green build proves only that the export ran, not that the game works in a browser. An empty scene shows the
loading bar and then a plain grey screen. Check sound, threads and your real game yourself.
