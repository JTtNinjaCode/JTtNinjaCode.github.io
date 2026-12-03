# Design System

One quiet, book-like system: dark page, serif type, hairline rules, a single cool accent. No filled buttons, no white boxes, no rounded corners. Interactive things start muted and brighten on hover.

## Hit Areas

Click targets are larger than they look, without moving anything: nav links use padding plus equal negative margins (`--hit-x`, `--hit-y`); TOC entries, blog-index/recent rows, `§` anchors and footnote markers use an invisible absolutely positioned `::after`. A TOC entry covers its whole row (marker zone included) and overlaps its neighbours, so the TOC has no dead space.

## Units

Sizes are relative: the root font size is a percentage (`150%`, `112.5%` on small screens) so the reader's browser font setting scales the whole site; everything else is `rem`/`em`, and breakpoints are in `em`. The only pixel values are 1px hairlines (they should stay the thinnest line the screen can draw) and positions JS measures at runtime.

## Tokens

| Role | Value |
|------|-------|
| Background | `#121212` |
| Body text | `#d4d4d4` |
| Bright (headings, hover, active) | `#e8e8e8` |
| Muted text (dates, captions, meta) | `#777` – `#999` |
| Quiet UI (TOC, footer, bullets, ornament) | `#666` |
| Hairlines | `#2a2a2a` / `#444` / `#666`, always as fading strokes (see Hairlines) |
| Accent (body links, progress bar) | `#a8b4c4` |
| Code surface | `#1e1e1e` |

Nothing uses pure `#fff` at rest; it appears only as a hover peak (blog-index titles).

## Chinese (`lang: zh-Hant`)

- Font: **Noto Serif TC** (思源宋體 / Source Han Serif, the companion of Source Serif 4), loaded from Google Fonts in unicode-range slices, so the browser only downloads the slices containing glyphs a page uses. Han glyphs fall through to it from Source Serif 4 (body) and Playfair Display (headings); Latin and digits stay in the Latin fonts
- Line-height 1.85 (vs 1.6), tracking 0.03em on body text, 0.06em on headings
- No italics: `<em>` becomes emphasis dots under the characters (著重號); blockquotes, subtitles and captions are upright
- Justified on desktop, left-aligned on ≤980px (mixed CJK/Latin lines stretch badly in narrow columns)
- Post dates render as `2026年12月2日`
- Test page: `content/blog/2026-12-02-chinese-typography.md` (千字文, 桃花源記, 論語 — all public domain)

## Interaction

Everything decorative or secondary is muted at rest and brightens on hover (0.3–0.4s): nav links, ornament, list bullets, blockquotes (text → `#e8e8e8`, rule → accent, cite brightens), figure captions, table rows (a `#1c1c1c` tint fading out to both sides, plus a brighter rule; both fade in over 0.35s via `@property --row-tint/--row-rule`), blog-index rows (title, date and rule together), title-block subtitle/date, footer, TOC, heading anchors.

## Diamond Motif (signature motion)

Taken from the `· ◇ ·` ornament (the ornament itself is static apart from brightening on hover): **two stacked square outlines turn +45° and −45° at the same time**, so a square opens symmetrically into one diamond of the same size, while **two dots slide out left and right**. Easing `--motif-ease: cubic-bezier(0.65, 0, 0.35, 1)`, ~0.6s. All of it is disabled under `prefers-reduced-motion`.

| Where | Component | Trigger |
|-------|-----------|---------|
| Section breaks | `<hr>` → `.section-break .motif` (JS) | Opens when scrolled into view (IntersectionObserver), once |
| Back to top | `.dbtn` | Hover / focus |

`.dbtn` (used only by back-to-top) sizes come from `--dbtn-size`, `--dbtn-reach` (dot distance), `--dbtn-bg` and `--dbtn-optical` (0.86: the opened diamond is scaled down because a diamond of equal area looks larger than the square); `.motif` from `--m-size` and `--m-reach`. Without JS, `<hr>` falls back to a static `· ◇ ·`.

## Hairlines

Every rule fades out at its ends, like the ornament's lines (long fades: solid only in the middle ~30%, `transparent → color 35% … 65% → transparent`), so it reads as a drawn stroke rather than a ruled border (`--fade-rule`, `--fade-rule-mid`, `--fade-rule-strong` in `:root`):

- Nav underline: 1px, slightly wider than the word, `#999` fading both ends (50% on hover, full on the current page)
- Blog-index row rules, table row rules (header rule stronger), footer and footnotes top rules: horizontal fades
- Blockquote and TOC vertical rules: fade at top and bottom
- Hover brightening is done by cross-fading a brighter copy of the line (gradients can't transition)

## Typography

- **Body**: Source Serif 4, 24px desktop (matches IEEE Spectrum's article body), 18px ≤980px; line-height 1.6
- **Display**: Playfair Display 400 for the page title (2.7rem, 2.1rem mobile), `h1` and `h2`
- **h3**: Source Serif 4 bold, 1.1rem
- **Code**: JetBrains Mono, 0.9rem
- **CJK**: Noto Serif TC (web font), see Chinese section
- **Meta text** (nav, dates, cites, table headers, footer, blog-index dates): `font-variant: all-small-caps` with `letter-spacing` 0.08–0.14em
- **Paragraphs**: justified with `hyphens: auto` on desktop; left-aligned on ≤980px (narrow columns make rivers). `text-wrap: pretty` on paragraphs/lists/quotes/captions, `text-wrap: balance` on headings
- **Browser chrome**: `scrollbar-gutter: stable both-edges` (column centred in the window, no shift between pages with and without a scrollbar), `color-scheme: dark`, `scrollbar-color: #3a3a3a #121212`, selection `rgba(168,180,196,.3)` with white text

## Navigation

- Centered row of all-small-caps text links (1.25rem = 30px), `#888`, separated by `·` in `#555`
- Hover → `#e8e8e8` with a `#555` 1px underline fading in; current section → `#e8e8e8` with a `#888` underline. No diamond here: the ornament right below is the only diamond in the header (JS sets `aria-current`; blog posts count as "blog")
- Same on mobile, no hamburger

## Ornament

- Under the nav: two hairlines fading outward, a small outlined diamond and two dots. `#666`, 24rem (max 90%)
- Static; brightens to `#bbb` on hover. The same `· ◇ ·` shape is reused for section breaks, the TOC marker, the back-to-top button (see Diamond Motif); list bullets are round on purpose

## Page Title Block

- Centered Playfair title
- Optional subtitle: italic, `#999`, 1.1rem
- Optional date: all-small-caps, `#777`; ISO date in frontmatter is rendered as "February 14, 2026" by JS (`<time datetime>` keeps the ISO value)

## Links

- Body: `#a8b4c4`, 1px underline at 40% opacity, offset 0.2em; hover → `#e8e8e8`
- Footnote refs/back-links: no underline

## Lists

- Unordered bullets are round, drawn in CSS: filled dot (level 1), hollow ring (level 2), small dot (level 3), `#666`, centred on the first line's x-height. The diamond is reserved for position/section marks (ornament, section breaks, TOC, back-to-top)
- Ordered: standard numbers, markers `#888`

## Blockquotes

- 1px `#444` left rule, no background, italic `#b4b4b4`, left-aligned
- Attribution: `<cite>`, all-small-caps, `#777`

## Code

- Solid `#1e1e1e` surface (no edge fade: it would leave the copy button floating on a fading background); custom `syntax.theme`: keywords `#a8b4c4`, types/builtins `#c3ccd6`, functions `#e2e2e2`, strings `#c8b89a`, numbers `#d2bf99`, comments `#6e6e6e` italic, operators `#9a9a9a`. No error highlighting (so Makefile tabs aren't flagged)
- Copy button (shown when the block is hovered): 2rem square, `1px #333` border, `#888` icon; hover → `#e8e8e8` icon, `#888` border. No motif animation. ✓ for 1.5s after copying

## Tables

- Hairline `#2a2a2a` row rules; header all-small-caps with a `#666` rule

## Figures

- Centered, max-width 100%, italic `#888` caption at 0.8rem
- Click to open the lightbox (Esc closes, ←/→ navigate)

## Footnotes

- Separated by a `#333` hairline; 0.85rem, `#999`

## Heading Anchors

- `§` (section sign) in the heading's own font (Playfair), 0.7em, lifted 0.18em so it centres on the letters instead of hanging below the baseline, `#555`, after each h2/h3; hidden until the heading is hovered; click copies the section URL

## Table of Contents

- Fixed left sidebar (11.6rem wide, `left: 0.9rem`). The current entry's text and vertical rule follow the scroll immediately (so the focus visibly moves), and once lit an entry stays lit for at least 380ms (`li.lit`) so its rule always grows all the way before retracting, even when scrolling fast; at the bottom of the page the last entry counts as current; its diamond only surfaces once scrolling has settled for 180ms (`li.active.settled`), so a smooth scroll from a TOC click doesn't flash diamonds on every entry it passes. The diamond means *current position* only: hovering an entry brightens its text and grows the rule, but never shows a diamond at ≥1720px, so it never overlaps the text column, built from h2/h3 (when there are 2+)
- The first entry is the page title, styled exactly like the other entries (links to `#top`); it is current until the first section is reached, so **exactly one entry is always lit**.
- 0.95rem, `#666`, 11.6rem wide, 0.9rem from the left edge. Hovered entries brighten to `#e8e8e8` immediately; the current entry's text turns `#e8e8e8` together with its diamond, only once scrolling has settled (it stays grey while scrolling). A **single** vertical rule (`.toc-indicator`, fading at both ends) moves to the current entry, driven by a critically damped spring in JS (so changing targets bend smoothly instead of restarting an eased transition, which looked jerky with sections of uneven length). A clicked entry becomes current immediately and stays current (even on short pages where its heading can't scroll to the top) until the reader scrolls by hand (wheel/touch/key). A small diamond (0.36rem) surfaces left of the rule only for the current entry and only once scrolling has settled (180ms); hover never shows a diamond. At the page bottom the last entry counts as current. Long items fade and marquee on hover (inside `.toc-clip`)

## Floating UI

- **Progress bar**: 2px accent `#a8b4c4` at 60% opacity
- **Back to top**: `.dbtn`, 1.72rem square outline (`#444`) with an upright `#888` arrow; sits at the bottom-right corner (1rem / 1.4rem); appears after 300px. Opens into the diamond motif on hover

## Blog Index

- `pageclass: blog-index` in `content/blog.md` frontmatter adds a body class
- The home page has `<div id="recent-posts" class="recent-posts">`; JS fetches `blog.html`, copies the first three rows (same row style) and adds an "all posts →" link
- Each post is a row: title (`#d4d4d4`, no underline) left, date (`<span class="post-date">`, all-small-caps `#777`) right, `#222` hairline between rows
- Year headings are quiet group labels: all-small-caps, `#777`, same voice as the dates (not Playfair titles)

## Footer

- 2.5rem above it; always at the bottom of the viewport on short pages (body grid rows `auto auto auto 1fr auto`, `min-height: 100dvh`)

- Short centred fading rule on top, the same width as the header ornament (the page's bookends); all-small-caps `#666` author name; omitted when the page has no `author`

## Layout

- 3-column CSS grid on `body`, gutters are equal `1fr` columns so the text column is always exactly centered; content column `min(44.4rem, 100% - 3rem)` (~1066px at 24px, ~85 characters per line); `.full-bleed` spans the full width

## Scaffolding

New posts: `python3 scripts/new_post.py YYYY-MM-DD "Post Title" [slug]`
Creates `content/blog/YYYY-MM-DD-slug.md`, `content/blog/images/YYYY-MM-DD-slug/`, and a blog-index row.
