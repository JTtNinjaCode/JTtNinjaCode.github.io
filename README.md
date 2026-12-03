# Personal Site

A static site built with [Pandoc](https://pandoc.org/), Make, and plain CSS. Live at <https://jttninjacode.github.io/>.

Requires `pandoc`, `make`, and `python3` 3.8+ (preview server and post scripts).

## Build

```bash
make          # build into build/
make serve    # build and preview at localhost:8000
make clean    # delete build/
```

## Posts

```bash
python3 scripts/new_post.py 2026-03-01 "My Post Title"
python3 scripts/new_post.py 2026-03-01 "中文標題" my-slug   # non-ASCII titles need a slug
python3 scripts/delete_post.py                             # pick posts from a list
```

`new_post.py` creates the Markdown file and image folder, and adds the link to `content/blog.md`.

Add `lang: zh-Hant` to the front matter of Chinese posts. Keep `root: "../"` in posts, and use `root: ""` for top-level pages; a wrong value breaks styles and nav links.

## Layout

- `content/`: Markdown pages; posts and images in `content/blog/`
- `template.html`: page template and inline JavaScript
- `style.css`: styles; design spec in `style.md`
- `syntax.theme`: code highlighting colors

To add a top-level page, create `content/pagename.md` and add a link in the `<nav>` section of `template.html`.

## Deployment

Pushing to `main` builds and publishes the site through GitHub Actions.
