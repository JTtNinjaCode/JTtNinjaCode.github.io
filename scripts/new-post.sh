#!/usr/bin/env bash
set -euo pipefail

if [ $# -lt 2 ]; then
    echo "Usage: $0 YYYY-MM-DD \"Post Title\" [slug]"
    echo "Example: $0 2026-03-01 \"My New Post Title\""
    echo "         $0 2026-03-01 \"中文標題\" my-slug   # slug required for non-ASCII titles"
    exit 1
fi

DATE="$1"
TITLE="$2"
AUTHOR="Brian"

# Validate date format
if ! [[ "$DATE" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
    echo "Error: Date must be in YYYY-MM-DD format"
    exit 1
fi

# Slug: explicit 3rd argument, or derived from title (lowercase, spaces to hyphens, strip non-alphanumeric)
RAW_SLUG="${3:-$TITLE}"
SLUG=$(echo "$RAW_SLUG" | tr '[:upper:]' '[:lower:]' | tr ' ' '-' | sed 's/[^a-z0-9-]//g' | sed 's/--*/-/g' | sed 's/^-//;s/-$//')

if [ -z "$SLUG" ]; then
    echo "Error: could not derive an ASCII slug from \"$RAW_SLUG\"."
    echo "Pass one explicitly: $0 $DATE \"$TITLE\" my-post-slug"
    exit 1
fi

BASENAME="${DATE}-${SLUG}"
MD_PATH="content/blog/${BASENAME}.md"
IMG_DIR="content/blog/images/${BASENAME}"
BLOG_MD="content/blog.md"

# Check if files already exist
if [ -f "$MD_PATH" ]; then
    echo "Error: $MD_PATH already exists"
    exit 1
fi

# Create markdown file with frontmatter (title quoted so ":" or "#" are safe in YAML)
YAML_TITLE=${TITLE//\\/\\\\}
YAML_TITLE=${YAML_TITLE//\"/\\\"}
cat > "$MD_PATH" << EOF
---
title: "${YAML_TITLE}"
subtitle:
description:
date: ${DATE}
author: ${AUTHOR}
root: "../"
---
EOF

# Create image directory
mkdir -p "$IMG_DIR"

# Format month name and day for blog entry
MONTH_NAME=$(LC_ALL=C date -d "$DATE" '+%B' 2>/dev/null || LC_ALL=C date -j -f '%Y-%m-%d' "$DATE" '+%B' 2>/dev/null || echo "$DATE")
DAY=$(echo "$DATE" | cut -d'-' -f3 | sed 's/^0//')
YEAR=$(echo "$DATE" | cut -d'-' -f1)

ENTRY="- [${TITLE}](blog/${BASENAME}.html) <span class=\"post-date\">${MONTH_NAME} ${DAY}</span>"

# Add entry to blog.md under the correct year section, keeping entries newest-first
if grep -q "^## ${YEAR}$" "$BLOG_MD" 2>/dev/null; then
    awk -v year="## ${YEAR}" -v entry="$ENTRY" -v date="$DATE" '
        { line[NR] = $0 }
        END {
            insert = 0; last = 0; insec = 0
            for (i = 1; i <= NR; i++) {
                if (line[i] == year) { insec = 1; last = i; continue }
                if (insec && line[i] ~ /^## /) break
                if (insec && match(line[i], /\(blog\/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]/)) {
                    d = substr(line[i], RSTART + 6, 10)
                    if (d < date && !insert) insert = i
                    last = i
                }
            }
            # Before the first older entry; otherwise after the last entry of the section
            for (i = 1; i <= NR; i++) {
                if (insert && i == insert) print entry
                print line[i]
                if (!insert && i == last) print entry
            }
        }
    ' "$BLOG_MD" > "${BLOG_MD}.tmp" && mv "${BLOG_MD}.tmp" "$BLOG_MD"
else
    # Year section doesn't exist — insert before the first older year, or at the end
    awk -v year="$YEAR" -v entry="$ENTRY" '
        /^## [0-9][0-9][0-9][0-9]$/ && substr($0, 4) < year && !done {
            print "## " year; print ""; print entry; print ""; done=1
        }
        { print }
        END { if (!done) { print ""; print "## " year; print ""; print entry } }
    ' "$BLOG_MD" > "${BLOG_MD}.tmp" && mv "${BLOG_MD}.tmp" "$BLOG_MD"
fi

echo "Created: $MD_PATH"
echo "Created: $IMG_DIR/"
echo "Added entry to: $BLOG_MD"
