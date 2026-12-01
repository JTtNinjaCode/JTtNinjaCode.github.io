# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build Commands

- `make` — Build all Markdown files to HTML, copy `style.css` and images, and remove stale files from `build/`
- `make serve` — Build and start dev server at `localhost:8000`
- `make clean` — Delete the `build/` directory

No npm, no package manager. Dependencies are `pandoc` and `python3` (dev server only).

## Creating and Managing Posts

```bash
scripts/new-post.sh YYYY-MM-DD "Post Title" [slug]   # scaffold post + update blog index (slug required for non-ASCII titles)
scripts/delete-post.sh YYYY-MM-DD-slug               # remove post, its images, its blog.md entry and built output
```

Manual post creation: add `content/blog/YYYY-MM-DD-slug.md` with YAML frontmatter, then add `- [Title](blog/YYYY-MM-DD-slug.html) <span class="post-date">Month Day</span>` to `content/blog.md` (newest first).

## Architecture

Static site generator built on Pandoc + Make. Source Markdown in `content/` builds to `build/`, preserving subdirectory structure.

**Build pipeline:** `content/**/*.md` → Pandoc + `template.html` → `build/**/*.html`

Pandoc flags: `--standalone --template=template.html --highlight-style=syntax.theme --katex`

Client-side JS lives inline in `template.html` (progress bar, TOC, heading anchors, code copy, lightbox, current-page nav highlight). Literal `$` in template JS must be written `$$`. KaTeX is loaded only when the page has math (`$if(math)$`).

## YAML Frontmatter

```yaml
---
title: Post Title
subtitle: Optional subtitle
date: 2026-02-14          # posts only
description: "Plain-text summary for <meta description>/og:description"
author: Brian             # shown in footer; footer is omitted without it
lang: en                  # optional, defaults to en (use zh-Hant for Chinese posts)
pageclass: blog-index     # optional body class (only content/blog.md uses it)
root: "../"               # "../" for blog posts, "" for top-level pages
---
```

`root` is critical — it controls relative paths to `style.css` and nav links. Wrong `root` breaks the entire page layout.

## Template System

`template.html` uses Pandoc's `$variable$` syntax. Key variables: `$title$`/`$pagetitle$`, `$subtitle$`, `$date$`, `$description$`, `$author$`, `$lang$`, `$root$`, `$body$`, `$math$`. Conditionals: `$if(variable)$...$endif$`.

To add a top-level page: create `content/pagename.md` with `root: ""` and add a nav link in the `<nav>` section of `template.html`.

## Performance

- **CJK fonts are subset per page.** `scripts/font-vars.sh` scans the page source plus `content/blog.md` for CJK characters and passes `-V cjk_text=…`; the template requests Noto Serif TC with Google Fonts' `text=` parameter, so only those glyphs download. Above 1200 distinct characters it passes `cjk_full=true` and the full (unicode-range sliced) font is used instead. Every page depends on `content/blog.md` for this reason.
- **Home page recent posts are built in, not fetched.** `content/index.md` has a `<!-- recent-posts -->` line; the Makefile's `build/index.html` rule pipes it through `scripts/recent-posts.sh`, which inserts the first three entries of `content/blog.md`.

## Syntax Highlighting

`syntax.theme` is a skylighting JSON theme in the site palette (muted: keywords in the accent, strings warm grey, comments dim italic). Colors must be 6-digit hex; token names must be valid (`Other`, not `Others`), or pandoc fails with "Could not read highlighting theme". Its background is null so `style.css` controls the code surface.

## Styling

Single file: `style.css`; design spec in `style.md` (keep the two in sync). Color palette: background `#121212`, text `#d4d4d4`, headings `#e8e8e8`, links `#a8b4c4` (hover `#fff`). To change site width, edit the content column `min(44.4rem, ...)` in `body`'s `grid-template-columns` (and the `@media (max-width: 980px)` copy). After changing `style.css`, bump `?v=` in `template.html` to bust caches.

## Deployment

GitHub Pages (repo `JTtNinjaCode/JTtNinjaCode.github.io`, URL `https://jttninjacode.github.io/`). Push to `main` → `.github/workflows/deploy.yml` builds with `make` and deploys `build/`. No manual deploy step.
