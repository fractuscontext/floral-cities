<!--
SPDX-FileCopyrightText: 2026 Claire Tam <claire2026t@posteo.net>
SPDX-License-Identifier: MIT
-->

# Floral Cities

A cute, small, GeoCities-esque theme for Hugo.

![Writings timeline grouped by year and month, with pagination and the tag filter bar](https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/screenshot.png)

Demo: <https://fractuscontext.github.io/floral-cities>

## Features

| | |
| --- | --- |
| KaTeX maths<br>`$e^{i\pi} + 1 = 0$`, no JavaScript needed | <img src="https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/feature-maths.webp" alt="An inline equation and two framed equations" width="480"> |
| Mermaid diagrams<br>Straight from a code block | <img src="https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/feature-mermaid.webp" alt="A flowchart in a framed block with an open in new tab button" width="480"> |
| Dark mode<br>With or without JavaScript | <img src="https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/feature-dark.webp" alt="The writings timeline in dark mode" width="480"> |
| Code blocks<br>With a copy button | <img src="https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/feature-code.webp" alt="Two highlighted code blocks with language labels and copy buttons" width="480"> |
| Images with captions<br>`![alt](photo.jpg "Caption")` | <img src="https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/feature-images.webp" alt="A photo in a frame with its file name, an open in new tab button and a caption" width="480"> |
| 88x31 badges<br>For your Web 1.0 footer | <img src="https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/feature-badges.webp" alt="The footer with a cat separator and three 88x31 badges" width="480"> |
| Licence card<br>At the end of each post | <img src="https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/feature-licence.webp" alt="A licence card with title, link, author, date and licence" width="480"> |
| Pagination and tags<br>`[ 1 ] ... [ 6 ] ... [ 13 ]` | <img src="https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/feature-tags.webp" alt="Page links above a bar of bracketed tags" width="480"> |
| Many languages<br>With a Win95-style menu | <img src="https://raw.githubusercontent.com/fractuscontext/floral-cities/main/images/feature-languages.webp" alt="A Japanese post with the language menu open" width="480"> |

## Installation

### Normal User

Requires Hugo **0.158.0** or newer (the extended edition isn't needed). From the root of your Hugo site:

```bash
git submodule add https://github.com/fractuscontext/floral-cities.git themes/floral-cities
```

Then set `theme: floral-cities` in your site's `hugo.yaml`.

### With Nix

If you hate Git Submodules and use Nix, add this `flake.nix` to the root of your site's Git repo:

```nix
{
  inputs = {
    floral-cities.url = "github:fractuscontext/floral-cities";
    nixpkgs.follows = "floral-cities/nixpkgs";
  };

  outputs =
    { nixpkgs, floral-cities, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
    in
    {
      devShells = nixpkgs.lib.genAttrs systems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          inherit (floral-cities.lib) mkRootPath mkDevServer mkGhPages;
          root = mkRootPath pkgs;
        in
        {
          default = pkgs.mkShellNoCC {
            packages = [
              (pkgs.writeShellScriptBin "run-local-server" ''exec ${mkDevServer pkgs root} "$@"'')
              (pkgs.writeShellScriptBin "build-github-pages" ''exec ${mkGhPages pkgs root} "$@"'')
            ];
            # Link theme into themes/
            shellHook = ''
              mkdir -p "${root}/themes"
              ln -sfn ${floral-cities} "${root}/themes/floral-cities"
            '';
          };
        }
      );
    };
}
```

Set `theme: floral-cities` in your site's `hugo.yaml`, then:

```bash
printf 'themes/\noutput/\npublic/\n' >> .gitignore
git add flake.nix
nix develop

run-local-server                            # preview your site
build-github-pages -b https://example.org/  # build it into output/
nix flake update floral-cities              # update the theme
```

## Configuration

### `$SITEROOT/hugo.yaml`

```yaml
# Set site address
baseURL: https://example.org/

# Set title shown in header
title: My Little Blog

# Set site language
locale: en-US

# Use this theme
theme: floral-cities

# Limit how many posts Writings shows per page
pagination:
  pagerSize: 20

# Add links to navbar, sorted by weight
menus:
  main:
    - name: Home
      pageRef: /
      weight: 10
    - name: Writings
      pageRef: /writings
      weight: 20
    - name: About
      pageRef: /about
      weight: 30

markup:
  goldmark:
    # Allow raw HTML in Markdown
    renderer:
      unsafe: true

    # Allow {lang="ja"} after paragraphs to set CJK font
    parser:
      attribute:
        block: true

    # Render \( \), \[ \] and $$ $$ as KaTeX at build time
    extensions:
      passthrough:
        enable: true
        delimiters:
          block: [['\[', '\]'], ['$$', '$$']]
          inline: [['\(', '\)']]

params:
  # Choose folder for posts
  mainSections: [writings]

  # Set default link preview, with image from static/ or assets/
  description: "A little blog about nothing in particular"
  images: [images/preview.png]

  # Render ```mermaid code blocks as diagrams
  mermaid:
    enable: true

  # Show separator image from assets/, or "" for plain <hr>
  # Show 88x31 badges from assets/ or https:// URLs, or [] for none
  footer:
    separator: images/cat_separator.gif
    badges:
      - image: images/pride_flag.gif
        alt: "Rainbow flag"
        url: "https://example.org/"

# Uncomment to add more languages
# defaultContentLanguage: en
# languages:
#   en: {weight: 1, label: English, locale: en-US}
#   ja: {weight: 2, label: 日本語, locale: ja-JP, title: わたしの小さなブログ}
```

### Front matter

```yaml
---
title: "My Post"
description: "Shown under the title, in Writings, and in link previews"
date: 2026-11-25
lastmod: 2026-11-26          # "Updated on" date
hideDate: true               # hide the dates under the title
tags: [hugo, retro]

# Show licence card, if both are set
# Pick licence id from https://spdx.org/licenses/
author: "Your Name"          # or {name: "Your Name", url: "/about/"}
spdx-license-identifier: CC-BY-SA-4.0
---
```

The homepage is `content/_index.md`; its title is shown above the content, or hidden with `title: ''`.

Write your footer in `content/footer.md`, where `{year}` and `{title}` are filled in for you ([example](content/footer.md)).

To set the font for one paragraph in another language, put `{lang="ja"}` (or `zh-TW`, `ko`, …) on the line after it.

## Multilingual sites

Uncomment `languages` in `hugo.yaml`, then put each translation next to the original:

| | English | Japanese |
| --- | --- | --- |
| Post | `post.md` | `post.ja.md` |
| Post in its own folder | `index.md` | `index.ja.md` |
| Footer | `footer.md` | `footer.ja.md` |
| Theme labels | [`i18n/en.toml`](i18n/en.toml) | `i18n/ja.toml` |

Set each navbar under `languages.<lang>.menus`. Untranslated posts and footers fall back to the default language, and theme labels to English.

## Licence

- Theme code (templates, CSS, JavaScript): [MIT](LICENSES/MIT.txt)
- Images, example content and configuration: [CC0-1.0](LICENSES/CC0-1.0.txt)

See [`REUSE.toml`](REUSE.toml) and each file's SPDX header for details.
