# CLAUDE.md

Static site: `content/**/*.md` → Pandoc + `template.html` → `build/**/*.html`. Dependencies: `pandoc`, `python3` 3.8+ (dev server and post scripts; standard library only). No npm.

## Commands

```bash
make          # build, and remove stale files from build/
make serve    # build and serve at localhost:8000
make clean    # delete build/
python3 scripts/new_post.py YYYY-MM-DD "Title" [slug]   # also updates content/blog.md; slug required for non-ASCII titles
python3 scripts/delete_post.py                          # interactive; removes post, images, index entry, built output
```

`content/blog.md` entry format (newest first): `- [Title](blog/YYYY-MM-DD-slug.html) <span class="post-date">Month Day</span>`

## YAML Frontmatter

```yaml
---
title: Post Title
subtitle: Optional subtitle
date: 2026-02-14          # posts only
description: "Plain-text summary for <meta description>/og:description"
author: Brian Hsu         # shown in footer; footer is omitted without it
lang: en                  # optional, defaults to en (use zh-Hant for Chinese posts)
pageclass: blog-index     # optional body class (only content/blog.md uses it)
root: "../"               # "../" for blog posts, "" for top-level pages; wrong value breaks CSS and nav
---
```

## Template

- Client-side JS is inline in `template.html`. Write a literal `$` as `$$`.
- KaTeX loads only when the page has math (`$if(math)$`).
- New top-level page: create `content/pagename.md` with `root: ""` and add a link in the template's `<nav>`.

## Syntax Highlighting

`syntax.theme` is a skylighting JSON theme. Colors must be 6-digit hex; token names must be valid (`Other`, not `Others`), or pandoc fails with "Could not read highlighting theme". Its background is null so `style.css` controls the code surface.

## Styling

- Keep `style.css` and its design spec `style.md` in sync.
- Site width: edit `min(44.4rem, ...)` in `body`'s `grid-template-columns` and its `@media (max-width: 980px)` copy.
- After changing `style.css`, bump `?v=` in `template.html` to bust caches.

## Deployment

Push to `main` → `.github/workflows/deploy.yml` runs `make` and deploys `build/` to GitHub Pages (`https://jttninjacode.github.io/`).
