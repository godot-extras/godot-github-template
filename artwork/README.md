# Artwork templates

Inkscape templates for the images that itch.io and GitHub ask for. Each file is an SVG with the exact page size
of its image, a solid or transparent background, a placeholder for your artwork and text you can edit.

| File | Image | Size | Upload it at |
| ---- | ----- | ---- | ------------ |
| `itch.io/cover-image.svg` | Cover image | 630 x 500 px | **Edit game -> Cover Image** |
| `itch.io/banner.svg` | Banner | 1152 x 300 px | **Edit theme -> Banner** |
| `itch.io/social-media-image.svg` | Social media image | 600 x 315 px | **Edit game -> Metadata -> Promotional images** |
| `itch.io/favicon.svg` | Favicon | 32 x 32 px | **Edit game -> Metadata -> Promotional images** |
| `itch.io/wide-cover.svg` | Wide cover | 2100 x 900 px | **Edit game -> Metadata -> Promotional images** |
| `itch.io/logo-light-page.svg` | Logo, for a light page | 1200 x 400 px | **Edit game -> Metadata -> Promotional images** |
| `itch.io/logo-dark-page.svg` | Logo, for a dark page | 1200 x 400 px | **Edit game -> Metadata -> Promotional images** |
| `github/social-preview.svg` | GitHub social preview | 1280 x 640 px | **Settings -> General -> Social preview** |

Steam, in `steam/` (see [Steam artwork](#steam-artwork)):

| File | Image | Size | Required |
| ---- | ----- | ---- | -------- |
| `header-capsule.svg` | Header capsule (also the Library Header) | 920 x 430 px | Yes |
| `small-capsule.svg` | Small capsule | 462 x 174 px | Yes |
| `main-capsule.svg` | Main capsule | 1232 x 706 px | Yes |
| `vertical-capsule.svg` | Vertical capsule | 748 x 896 px | Yes |
| `library-capsule.svg` | Library capsule | 600 x 900 px | Yes |
| `library-hero.svg` | Library hero (PNG, no text) | 3840 x 1240 px | Yes |
| `library-logo.svg` | Library logo (PNG, transparent) | 1280 px wide or 720 px tall | Yes |
| `shortcut-icon.svg` | Shortcut icon | 256 x 256 px | Yes |
| `app-icon.svg` | App icon (JPG) | 184 x 184 px | Yes |
| `page-background.svg` | Page background | 1438 x 810 px | No |
| `event-cover.svg` | Event cover | 800 x 450 px | For each event |
| `event-header.svg` | Event header | 1920 x 622 px | No |

The sizes are the ones listed in [Images for itch.io and GitHub](../docs/extras/itch-io-images.md). Check that page and
the current hints on the itch.io edit page before you upload, because the limits change.

## Make an image

1. Open the SVG in [Inkscape](https://inkscape.org) 1.x. The templates were rendered with Inkscape 1.4.2 from the command line, and the editor was not opened.
2. Open **Layers and Objects** (`Ctrl+Shift+L`). Each file has a **Background**, an **Artwork** and a **Text** layer.
   The favicon and the logo have no background, so they stay transparent.
3. Replace the dashed **Your artwork here** box with your screenshot or drawing. To place a picture, use **File ->
   Import**, then move it and size it inside the safe area. Delete the placeholder.
4. Double-click the **Game Title** and tagline text to change them. Change the colours on the **Background** layer
   and on the text to match your game.
5. Keep important content between the guides. The guides are the blue lines in the editor and they show a safe margin
   where sites are least likely to crop. They are not part of the exported image.
6. Export the PNG: **File -> Export** (`Ctrl+Shift+E`), choose **Page**, and keep 96 dpi. The file name and folder are
   already filled in, for example `cover-image.png` beside the SVG. The PNG has exactly the size in the table.

From the command line:

```bash
inkscape itch.io/cover-image.svg --export-type=png --export-filename=itch.io/cover-image.png
```

## Steam artwork

The Steam sizes come from the [Steamworks graphical assets documentation](https://partner.steamgames.com/doc/store/assets),
read on 2026-12-05, and the guides come from measuring Valve's templates downloaded the same day. Steam changes them
from time to time, so check the documentation and download Valve's current templates (linked from that page) before
you upload.

- Steam capsules may contain only your game's title as text: no quotes, awards, prices or review scores. The
  templates have a title and no tagline for that reason. Read the
  [Graphical Asset Rules](https://partner.steamgames.com/doc/store/assets/rules).
- The capsule templates have a dark gradient behind the title (the **Scrim** layer), so that the title stays legible
  over bright art. Keep it, or adjust it, and check that the title is easy to read at the small sizes Steam shows.
- The **small capsule** is shown very small. Your logo should nearly fill it, and the art need not match your other
  capsules.
- The **library hero** cannot contain text. The guides follow Valve's template: the central box (x 420 to 3411,
  y 177 to 914) is never obstructed, the strips around it show or hide with the window width, and the bottom 200 px
  is only seen through a semi-transparent element, though the art must still run into it. Keep faces and key details
  inside the box. Put your title in the **library logo**, which Steam places on top of the hero. (The Steamworks page
  still mentions a smaller 860 x 380 safe area, so the template is the safer guide.)
- Steam can add a **badge across the top left corner** of the header, main and small capsules, for example DLC, demo or
  music. A diagonal guide marks the area it covers (about 209 px on the header and main capsules, 112 px on the small
  one). Keep the logo and key details clear of it.
- The **library capsule** guides mark Valve's safe area. The bands above and below it are sometimes covered, and a
  download icon covers the lower left corner, so keep faces and logos out of those places.
- The **event header** guides mark where your logo and critical text must stay (the dashed box). The art must bleed
  into the strips above and below it, and the strips at the left and right edges are blurred.
- The **library logo** must be exactly 1280 px wide or 720 px tall, with only the logotype and an optional mark on a
  transparent background. Scale your logo so that it reaches the full width or the full height of the page. If the
  other side is shorter, use **Edit -> Resize Page to Selection**, then export.
- The **app icon** must be a JPG. JPG has no transparency, so the template fills the whole page. Export the PNG, then
  save it as a JPG in an image editor.
- The **page background** should be subtle and not too bright, with no text. Steam adds its own template over it.
- Steam also needs at least five screenshots of 1920 x 1080 px or larger. There is no template for these, because
  they must show real gameplay.
- Steam accepts only the current sizes. Older sizes are no longer accepted.
## Tips

- The text uses the generic `sans-serif` font, so it looks the same on every computer. If you choose another font,
  keep a copy of the font file and check its licence, or convert the text to paths (**Path -> Object to Path**) before
  you share the SVG.
- **Cover image and social media image:** keep the background solid. itch.io replaces transparency with the page
  colour.
- **Banner:** the game window on your itch.io page is 1152 px wide, and it has a 20 px margin at the top and bottom.
  A banner in the game's background colour hides the join.
- **Favicon:** the icon is tiny. Press `5` to fit the page in the window and zoom in, use one simple shape and one or
  two letters, and for pixel art set **Antialiasing** to **CLEAR** (the lowest setting) in the **Advanced** part of the export dialog.
- **Logo:** the exported PNG is transparent, so its colours must work on your itch.io page. Use `logo-light-page.svg`
  (dark text, dark amber mark) on a light page, and `logo-dark-page.svg` (white text, amber mark) on a dark page.
- Keep the template files as they are and work on copies, so that you can start again.

## Readability and accessibility

The default colours pass the WCAG 2.2 contrast checks: white title text on the dark background is 14.7 to 1, and the amber
tagline is 6.8 to 1 (text needs 4.5 to 1, or 3 to 1 for large text). If you change colours, check the new pairs with a
contrast checker.

- Keep text large enough to read when the image is shown small. Social images are often displayed at half size or less.
  Do not go below about 24 px for a tagline on the 600 px wide image.
- Do not rely on colour alone to carry meaning.
- Do not put information that players need only inside an image. Repeat it in the text of your page, and add a short
  description to each image where itch.io or GitHub offers one.
- Keep text and faces clear of the guides, since sites crop images differently.
