<!--
SPDX-FileCopyrightText: 2026 Claire Tam <claire2026t@posteo.net>
SPDX-License-Identifier: MIT
-->

# Floral Cities

A cute, small, GeoCities-esque theme for Hugo.

![Writings timeline grouped by year and month, with pagination and the tag filter bar](https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/screenshot.png)

| Dark mode | Image frames and captions |
| --- | --- |
| ![Writings in dark mode](https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/writings-dark.png) | ![Images in a framed block with file name, type, open button and caption bar](https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/post-images.png) |

| Code blocks | Maths and diagrams |
| --- | --- |
| ![Code blocks with file names, language labels and copy buttons](https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/post-code.png) | ![KaTeX equations rendered at build time and a Mermaid flowchart](https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/post-math.png) |

| Licence card |
| --- |
| ![Licence card at the end of a post, followed by tags and the footer](https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/post-licence.png) |

Demo: <https://fractuscontext.github.io/floral-cities>

## Features

- Writings timeline grouped by year and month, with smart pagination (`« prev [ 1 ] ... [ 50 ] next »`)
- Retro tag filter bar (`[ all ] [ tag 1 ] [ tag 2 ]`)
- Licence card at the end of each post, in the spirit of a REUSE/SPDX header
- KaTeX maths, rendered at build time (no JavaScript)
- Mermaid diagrams
- Code blocks with file name, language, copy and open-in-new-tab buttons
- 88x31 Web 1.0 footer badges, from local images or external URLs
- Dark mode that also works without JavaScript
- Multilingual: Win95-style language dropdown, "Also in" links and `hreflang` tags; untranslated pages fall back to the original language
- Language-aware CJK fonts: Chinese (Simplified/Traditional), Japanese and Korean each get their own font order, per site or per paragraph
- Y2K-styled 404 page
- Looks like 1999, works on modern phones

## Installation

Requires Hugo **0.158.0** or newer (the extended edition isn't needed).

From the root of your Hugo site:

```bash
git submodule add https://github.com/fractuscontext/floral-cities.git themes/floral-cities
```

Then set `theme: floral-cities` in your site's `hugo.yaml`.

## Configuration

Everything goes in **your site's** files, not the theme's; the theme's own [`hugo.yaml`](hugo.yaml) only provides defaults. Every key is optional.

### `hugo.yaml`

```yaml
theme: floral-cities

# Posts per page in Writings
pagination:
  pagerSize: 20

menus:
  main:
    - name: Home
      pageRef: /
      weight: 10
    - name: Writings
      pageRef: /writings         # your blog section's folder
      weight: 20

# KaTeX maths, rendered at build time
markup:
  goldmark:
    renderer:
      unsafe: true               # also allows raw HTML in content/_index.md
    parser:
      # Allows {lang="ja"} after a paragraph, for language-aware CJK fonts
      attribute:
        block: true
    extensions:
      passthrough:
        enable: true
        delimiters:
          block: [['\[', '\]'], ['$$', '$$']]
          inline: [['\(', '\)'], ['$', '$']]

# Multilingual (optional); see "Multilingual sites" below
# defaultContentLanguage: en
# languages:
#   en: {weight: 1, label: "English", locale: "en-AU"}
#   zh: {weight: 2, label: "中文", locale: "zh-TW"}

params:
  # The blog section (any folder name): gets the Writings timeline and tag bar
  mainSections: ["writings"]

  # Licence card fallbacks, for posts that don't set these in front matter
  author:
    name: "Your Name"
    url: "/about/"
  license: "CC-BY-SA-4.0"

  # ```mermaid code blocks as diagrams (Mermaid loads from jsDelivr only on pages that use it)
  mermaid:
    enable: true

  footer:
    separator: images/cat_separator.gif         # omit for a plain <hr>
    badges:                                     # 88x31 buttons; remove to hide
      - image: images/pride_flag.gif            # local asset or https:// URL
        alt: "Rainbow flag"
        url: "https://example.org/"             # optional
```

### Front matter

```yaml
---
title: "My Post"
description: "Shown under the title, in Writings, and in link previews"
date: 2026-11-25
lastmod: 2026-11-26          # "Updated on" date
hideDate: true               # hide the dates under the title and in the licence card
tags: [hugo, retro]

# Licence card (falls back to params.author / params.license in hugo.yaml)
author:
  name: "Your Name"
  url: "/about/"             # optional; a plain string also works: author: "Your Name"
license: "CC BY-SA"          # or reuse: "CC BY-SA"
#   Shown as its SPDX id and linked to spdx.org: SPDX ids (MIT, Apache-2.0,
#   CC-BY-SA-4.0) are used as is; Creative Commons short names are converted
#   (CC BY-SA -> CC-BY-SA-4.0, CC0 -> CC0-1.0; version defaults to 4.0).
#   For your own text and link: license: {name: "All rights reserved", url: "/about/"}
copyright: false             # hide the licence card on this post

# Multilingual sites only: links translations whose file names differ
translationKey: "my-post"
---
```

The homepage is `content/_index.md`; its title is shown above the content, or hidden with `title: ''`.

The footer text is `content/footer.md`. Line breaks are kept, bare URLs are linked, and `{year}` and `{title}` are filled in:

```markdown
---
title: Footer
build: {render: never, list: never}   # don't publish it as a page of its own
---

Thanks for visiting!

Questions? See [About](/about/)
Copyright {year} {title}
```

To set the font for one paragraph in another language, put `{lang="ja"}` (or `zh-TW`, `ko`, …) on the line after it.

## Multilingual sites

Add a `languages` block to `hugo.yaml` (see above). Each language gets its own homepage, writings, tags and RSS feed, under `/ca/` and so on.

- **Translations** sit next to the original with a language suffix: `post.md` + `post.ca.md`, or `index.md` + `index.ca.md` in a page bundle, where the translation shares the bundle's images. Use `translationKey` when the file names differ.
- **The header** shows a language dropdown. A language without a translation of the current page is dimmed and keeps you on the original.
- **Translated pages** show "Also in: [ Catalan ]" under the title, and get `hreflang` and `og:locale:alternate` tags for search engines and link previews.
- **Missing pages** under a language prefix (e.g. `/ca/writings/old-post/`) redirect to the same page in the default language when it exists; otherwise the 404 page shows.
- **Menus** are set per language, under `languages.<lang>.menus`.
- **The footer** is translated in `content/footer.<lang>.md`. A language without one uses the default language's footer. The separator and badges are shared.

### Translating the interface

The theme's labels ("Created on:", "Filter writings by tags:", "Also in:", …) are in [`i18n/en.toml`](i18n/en.toml). To translate them, copy it to `i18n/<lang>.toml` in your site (e.g. `i18n/zh.toml`) and change the `other = "…"` values. Missing keys fall back to English.

## Licence

- Theme code (templates, CSS, JavaScript): [MIT](LICENSES/MIT.txt)
- Images, example content and configuration: [CC0-1.0](LICENSES/CC0-1.0.txt)

See [`REUSE.toml`](REUSE.toml) and each file's SPDX header for details.
