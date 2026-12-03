#!/usr/bin/env python3
"""Create a post and add it to the blog index."""

import argparse
import re
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BLOG_DIR = ROOT / "content" / "blog"
BLOG_MD = ROOT / "content" / "blog.md"
AUTHOR = "Brian Hsu"

ENTRY_DATE = re.compile(r"\(blog/(\d{4}-\d{2}-\d{2})-")
YEAR_HEADING = re.compile(r"## (\d{4})\s*$")


def parse_date(text: str) -> date:
    if not re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}", text):
        raise argparse.ArgumentTypeError("date must be in YYYY-MM-DD format")
    try:
        return date.fromisoformat(text)
    except ValueError:
        raise argparse.ArgumentTypeError(f"{text} is not a real date") from None


def slugify(text: str) -> str:
    text = re.sub(r"[^a-z0-9-]", "", text.lower().replace(" ", "-"))
    return re.sub(r"-+", "-", text).strip("-")


def add_entry(index: str, entry: str, day: date) -> str:
    """Insert entry under its year, newest first."""
    lines = index.rstrip("\n").split("\n")
    insert_at = None
    in_year = False
    for i, line in enumerate(lines):
        if heading := YEAR_HEADING.match(line):
            year = int(heading[1])
            if in_year:
                break
            if year == day.year:
                in_year = True
                insert_at = i + 1
            elif year < day.year:
                lines[i:i] = [f"## {day.year}", "", entry, ""]
                return "\n".join(lines) + "\n"
        elif in_year:
            if line.startswith("## "):
                break
            if found := ENTRY_DATE.search(line):
                if found[1] < day.isoformat():
                    insert_at = i
                    break
                insert_at = i + 1
            elif not line.strip() and insert_at == i:
                # Keep the blank line between the heading and the list
                if YEAR_HEADING.match(lines[i - 1]):
                    insert_at = i + 1
    if insert_at is None:
        lines += ["", f"## {day.year}", "", entry]
    else:
        lines.insert(insert_at, entry)
    return "\n".join(lines) + "\n"


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("date", type=parse_date, help="YYYY-MM-DD")
    parser.add_argument("title")
    parser.add_argument("slug", nargs="?", help="required for non-ASCII titles")
    args = parser.parse_args()

    slug = slugify(args.slug or args.title)
    if not slug:
        parser.error("could not derive an ASCII slug; pass one as the third argument")

    name = f"{args.date}-{slug}"
    post = BLOG_DIR / f"{name}.md"
    images = BLOG_DIR / "images" / name
    if post.exists():
        parser.error(f"{post.relative_to(ROOT)} already exists")

    # Quoted so ":" or "#" in the title are safe in YAML
    title = args.title.replace("\\", "\\\\").replace('"', '\\"')
    entry = (
        f"- [{args.title}](blog/{name}.html) "
        f'<span class="post-date">{args.date:%B} {args.date.day}</span>'
    )
    index = add_entry(BLOG_MD.read_text(encoding="utf-8"), entry, args.date)

    post.write_text(
        f'---\ntitle: "{title}"\nsubtitle:\ndescription:\ndate: {args.date}\n'
        f'author: {AUTHOR}\nroot: "../"\n---\n',
        encoding="utf-8",
    )
    images.mkdir(parents=True, exist_ok=True)
    BLOG_MD.write_text(index, encoding="utf-8")

    print(f"Created: {post.relative_to(ROOT)}")
    print(f"Created: {images.relative_to(ROOT)}/")
    print(f"Added entry to: {BLOG_MD.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
