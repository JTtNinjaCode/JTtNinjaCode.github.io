#!/usr/bin/env python3
"""List all posts and delete the ones you pick."""

import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BLOG_DIR = ROOT / "content" / "blog"
BLOG_MD = ROOT / "content" / "blog.md"
BUILD_DIR = ROOT / "build" / "blog"


def read_title(post: Path) -> str:
    match = re.search(r"^title:[ \t]*(.+)$", post.read_text(encoding="utf-8"), re.M)
    if not match:
        return post.stem
    title = match[1].strip()
    if len(title) >= 2 and title[0] == title[-1] == '"':
        title = re.sub(r"\\(.)", r"\1", title[1:-1])
    return title


def read_date(post: Path) -> str:
    """Date from the front matter, or from the filename if missing."""
    match = re.search(
        r"^date:[ \t]*[\"']?(\d{4}-\d{2}-\d{2})", post.read_text(encoding="utf-8"), re.M
    )
    return match[1] if match else post.stem[:10]


def parse_choice(text: str, count: int) -> list[int]:
    """Turn "1 3" or "1,3" into indexes. Raises ValueError on bad input."""
    numbers = sorted({int(part) for part in text.replace(",", " ").split()})
    if any(not 1 <= n <= count for n in numbers):
        raise ValueError
    return [n - 1 for n in numbers]


def delete(post: Path) -> None:
    name = post.stem
    images = BLOG_DIR / "images" / name

    lines = BLOG_MD.read_text(encoding="utf-8").splitlines(keepends=True)
    kept = [line for line in lines if f"(blog/{name}.html)" not in line]
    # Drop the year heading if that was its last post
    index = re.sub(r"^## \d{4}\s*\n(?=## |\Z)", "", "".join(kept), flags=re.M)
    BLOG_MD.write_text(index.rstrip("\n") + "\n", encoding="utf-8")

    if images.is_dir():
        shutil.rmtree(images)
    # Built output too, so stale pages are not served
    (BUILD_DIR / f"{name}.html").unlink(missing_ok=True)
    shutil.rmtree(BUILD_DIR / "images" / name, ignore_errors=True)
    post.unlink()
    print(f"Deleted: {name}")


def main() -> None:
    posts = sorted(
        BLOG_DIR.glob("*.md"), key=lambda p: (read_date(p), p.stem), reverse=True
    )  # always newest first
    if not posts:
        print("No posts found.")
        return

    for i, post in enumerate(posts, 1):
        print(f"{i:3}. {read_date(post)}  {read_title(post)}  ({post.name})")

    print()
    while True:
        answer = input("Delete which? (e.g. 1 or 1,3; Enter to cancel): ")
        try:
            chosen = [posts[i] for i in parse_choice(answer, len(posts))]
            break
        except ValueError:
            print(f"Enter numbers from 1 to {len(posts)}.")
    if not chosen:
        print("Cancelled.")
        return

    print("\nThis deletes each post, its images, its index entry and built files:")
    for post in chosen:
        print(f"  - {read_title(post)}  ({post.name})")
    if input("Continue? [y/N]: ").strip().lower() not in ("y", "yes"):
        print("Cancelled.")
        return

    for post in chosen:
        delete(post)


if __name__ == "__main__":
    try:
        main()
    except (KeyboardInterrupt, EOFError):
        print("\nCancelled.")
        sys.exit(1)
