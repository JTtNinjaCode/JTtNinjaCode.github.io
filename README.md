# Personal Site

A static site built with Pandoc, Make, and plain CSS. No frameworks, no package manager, no dependencies beyond Pandoc and Python (for the dev server). A small amount of inline JavaScript in the template adds reading conveniences (TOC, progress bar, code copy, image lightbox, current-page nav highlight); KaTeX is loaded only on pages with math.

## Directory Structure

```
.
├── content/              # All source Markdown files
│   ├── index.md          # Homepage
│   ├── me.md             # About page
│   ├── blog.md           # Blog index
│   ├── links.md          # Links page
│   └── blog/             # Blog posts
│       ├── YYYY-MM-DD-slug.md
│       └── images/<slug>/ # Per-post images
├── build/                # Generated site (git-ignored)
├── scripts/
│   ├── new-post.sh       # Scaffold a post + update blog index
│   ├── delete-post.sh    # Remove a post and its built output
│   └── build-feed.sh     # Generate RSS feed
├── template.html         # Pandoc HTML template (+ inline JS)
├── feed-item.xml         # Pandoc template for one RSS <item>
├── style.css             # All styles
├── style.md              # Design system spec
├── Makefile              # Build system
└── README.md             # This file
```

## How to Write a New Post

Quickest way:

```bash
scripts/new-post.sh 2026-03-01 "My Post Title"
scripts/new-post.sh 2026-03-01 "中文標題" my-slug   # non-ASCII titles need an explicit slug
```

This creates the Markdown file and image folder and inserts the link into `content/blog.md` in date order. To remove a post: `scripts/delete-post.sh 2026-03-01-my-slug`.

Manually:

1. Create a Markdown file in `content/blog/` with the naming convention `YYYY-MM-DD-slug.md`.

2. Add YAML front matter at the top:

   ```yaml
   ---
   title: Post Title
   subtitle: Optional subtitle
   date: 2026-02-14
   description: "Plain-text summary for search engines and link previews"
   author: Brian
   root: "../"
   ---
   ```

   `author` is shown in the footer (no footer without it). Add `lang: zh-Hant` for posts written in Chinese.

   The `root` field is important — it tells the template where to find `style.css` and nav links relative to this file. For blog posts (one directory deep), use `"../"`. For top-level pages, use `""`.

3. Write your post in Markdown below the front matter.

4. Add a link to the post in `content/blog.md`:

   ```markdown
   - [Post Title](blog/YYYY-MM-DD-slug.html) <span class="post-date">Month Day</span>
   ```

5. Run `make` to build, or `make serve` to build and preview at `localhost:8000`.

## Pandoc Basics

[Pandoc](https://pandoc.org/) converts Markdown to HTML. The build uses four flags:

- `--standalone` — Produces a complete HTML document (with `<html>`, `<head>`, etc.) rather than a fragment.
- `--template=template.html` — Uses our custom template instead of Pandoc's default.
- `--highlight-style=breezedark` — Syntax highlighting theme for code blocks.
- `--katex` — Emits math as `<span class="math">` and sets the `math` variable, which the template uses to load KaTeX only when needed.

Pandoc supports standard Markdown plus extensions: footnotes (`[^1]`), tables, fenced code blocks with language hints, definition lists, and more. See the [Pandoc Markdown docs](https://pandoc.org/MANUAL.html#pandocs-markdown) for the full list.

## Template System

`template.html` is a Pandoc template. Variables from the YAML front matter are interpolated using `$variable$` syntax:

- `$title$` — The post title
- `$subtitle$` — Optional subtitle
- `$date$` — Publication date
- `$author$` — Author name (footer)
- `$description$` — Meta / Open Graph description
- `$lang$` — `<html lang>`, defaults to `en`
- `$math$` — Set by Pandoc when the page contains math
- `$root$` — Path prefix for resolving links to CSS and nav pages
- `$body$` — The rendered Markdown content (automatically provided by Pandoc)
- `$highlighting-css$` — Syntax highlighting CSS (automatically provided when code blocks are present)

Conditionals use `$if(variable)$...$endif$`. For example, the subtitle only renders if the front matter includes one.

## Makefile Explained

```makefile
SRCDIR  := content
OUTDIR  := build
TEMPLATE := template.html
```

Source files live in `content/`, output goes to `build/`.

```makefile
SOURCES := $(shell find $(SRCDIR) -name '*.md')
TARGETS := $(patsubst $(SRCDIR)/%.md,$(OUTDIR)/%.html,$(SOURCES))
```

`find` auto-discovers all `.md` files. `patsubst` transforms each path from `content/foo.md` to `build/foo.html`, preserving subdirectory structure.

```makefile
$(OUTDIR)/%.html: $(SRCDIR)/%.md $(TEMPLATE)
	@mkdir -p $(dir $@)
	pandoc $(PANDOC_FLAGS) -o $@ $<
```

The pattern rule: any `.html` in the output depends on its corresponding `.md`, plus the template. (CSS is a separate file, so changing it only re-copies `style.css`.) `mkdir -p` ensures subdirectories exist. `$@` is the output file, `$<` is the first dependency (the `.md` file).

**Targets:**

- `make` or `make all` — Build all pages, copy `style.css` and images, generate `feed.xml`, and prune files in `build/` whose source was deleted.
- `make SITE_URL=https://your.domain` — Same, with correct absolute links in the RSS feed (default `http://localhost:8000`).
- `make clean` — Delete the `build/` directory.
- `make serve` — Build everything, then start a local server at `localhost:8000`.

## CSS Structure

`style.css` is organized into labeled sections:

| Section | What it controls |
|---------|-----------------|
| Reset & Base | Box-sizing, fonts (incl. CJK fallback), background, grid layout |
| Headings | h1–h6 sizing and spacing |
| Paragraphs & Inline | Paragraph margins, bold/italic |
| Links | `#a8b4c4`, soft underline, hover `#e8e8e8` |
| Navigation | Small-caps text links with `·` separators |
| Ornament | Fading hairline rule with a diamond |
| Article Header | Title, subtitle, date styling |
| Lists | `◆ ◇ ·` bullets, muted numbers |
| Blockquotes | Hairline left rule, italic |
| Code | Inline code, code blocks, copy button |
| KaTeX overflow | Horizontal scroll for wide equations |
| Horizontal Rule | Subtle divider |
| Footnotes | Hairline separator, smaller muted text |
| Footer | Author · RSS, small caps |
| Tables | Full-width, minimal borders |
| Figures | Centered images with captions |
| Epigraph | Centered opening quote |
| Heading Anchors | `#` links that copy section URLs |
| Reading Progress Bar | Top scroll indicator |
| Back to Top | Floating bottom-right button |
| Table of Contents | Left sidebar (≥1400px) |
| Blog Index | Title/date rows (`pageclass: blog-index`) |
| Responsive | Adjustments at ≤980px |
| Lightbox | Full-screen image viewer |

**To change the site width:** edit `min(47rem, ...)` in `body`'s `grid-template-columns` (also in the `@media (max-width: 980px)` block).

**To change colors:** the palette is inline — background is `#121212`, text is `#d4d4d4`, headings are `#e8e8e8`, links are `#a8b4c4`. See `style.md` for the full design spec. After editing `style.css`, bump `?v=` on its `<link>` in `template.html` so browsers fetch the new version.

**To change fonts:** edit the `font-family` on `body` and update the Google Fonts `<link>` in `template.html`.

## Common Tasks

**Add a new top-level page:**

1. Create `content/pagename.md` with front matter (`root: ""`).
2. Add a nav link in `template.html`.
3. Run `make`.

**Change nav links:**

Edit the `<nav>` section in `template.html`.

**Add images to a post:**

Use standard Markdown image syntax. For images with captions, use Pandoc's implicit figure syntax:

```markdown
![Caption text goes here.](https://example.com/image.jpg)
```

A paragraph containing only an image with alt text becomes a `<figure>` with a `<figcaption>`.

**Add footnotes:**

```markdown
Some text[^1] with a footnote.

[^1]: The footnote content goes here.
```

Pandoc collects footnotes and renders them at the bottom of the page.

## Deployment

The site is hosted on GitHub Pages at <https://jttninjacode.github.io/>. Every push to `main` triggers `.github/workflows/deploy.yml`, which installs Pandoc, runs `make SITE_URL=https://jttninjacode.github.io`, and publishes `build/`. You can also re-run it manually from the repo's Actions tab.
