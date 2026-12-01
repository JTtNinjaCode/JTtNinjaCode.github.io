#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Usage: $0 <post-slug>"
    echo "Example: $0 2026-03-01-my-new-post-title"
    echo ""
    echo "This will remove:"
    echo "  - content/blog/<slug>.md"
    echo "  - content/blog/images/<slug>/"
    echo "  - The corresponding entry in content/blog.md"
    echo "  - The built files in build/ (if any)"
    exit 1
fi

SLUG="$1"
MD_PATH="content/blog/${SLUG}.md"
IMG_DIR="content/blog/images/${SLUG}"
BLOG_MD="content/blog.md"

# Check if the post exists
if [ ! -f "$MD_PATH" ]; then
    echo "Error: $MD_PATH does not exist"
    exit 1
fi

# Remove the markdown file
rm "$MD_PATH"
echo "Removed: $MD_PATH"

# Remove the image directory if it exists
if [ -d "$IMG_DIR" ]; then
    rm -rf "$IMG_DIR"
    echo "Removed: $IMG_DIR/"
fi

# Remove the entry from blog.md (match lines containing the slug's html filename)
HTML_NAME="blog/${SLUG}.html"
if [ -f "$BLOG_MD" ]; then
    grep -vF "($HTML_NAME)" "$BLOG_MD" > "${BLOG_MD}.tmp" || true
    mv "${BLOG_MD}.tmp" "$BLOG_MD"
    echo "Removed entry from: $BLOG_MD"
fi

# Remove built output so stale pages are not served
rm -f "build/blog/${SLUG}.html"
rm -rf "build/blog/images/${SLUG}"
