---
title: First Post
subtitle: Getting this site off the ground
date: 2026-02-14
description: "Getting this site off the ground."
author: Brian
root: "../"
---

This site is now live. It took about an afternoon to set up — a Pandoc template, a CSS file, and a Makefile. That's the whole stack.

## Why Static

I wanted a site I could understand completely. No frameworks, no build pipelines with dozens of dependencies, no databases. Just text files transformed into HTML.

The workflow is simple:

1. Write a Markdown file
2. Run `make`
3. Done

Here's the entire build command for a single page:

```bash
pandoc --standalone --template=template.html \
       --highlight-style=breezedark \
       -o build/blog/post.html content/blog/post.md
```

## Typography Matters

I chose Libre Baskerville because it's one of the few web fonts that captures the spirit of a proper book typeface. Baskerville was designed in 1757 by John Baskerville in Birmingham — a typeface that prioritized clarity and elegance.

> "Having been an early admirer of the beauty of Letters, I became insensibly desirous of contributing to the perfection of them."
>
> <cite>— John Baskerville, 1758</cite>

The dark background is a deliberate choice. I find it easier on the eyes for long reading sessions, and it gives the text a quality reminiscent of printed pages seen under warm lamplight.

## What's Here

Not much yet. I plan to write about:

- Books I'm reading
- Tools and workflows I find useful
- Occasional notes on programming

Nothing on a schedule. Just whenever something seems worth writing down.

## A Code Sample

Since this is partly a test of the site's styling, here's a snippet of the Makefile that builds it:

```makefile
$(OUTDIR)/%.html: $(SRCDIR)/%.md $(TEMPLATE) style.css
	@mkdir -p $(dir $@)
	pandoc $(PANDOC_FLAGS) -o $@ $<
```

And some Python, because why not:

```python
def words_per_page(text, wpp=250):
    """Estimate page count from a string of text."""
    words = len(text.split())
    return words / wpp
```

That should be enough to verify the syntax highlighting looks right.
