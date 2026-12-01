#!/usr/bin/env bash
# Print an RSS 2.0 feed of all blog posts (newest first) to stdout.
# Usage: scripts/build-feed.sh SITE_URL
set -euo pipefail

SITE_URL="${1%/}"
cd "$(dirname "$0")/.."

cat <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0">
  <channel>
    <title>Brian's Blog</title>
    <link>${SITE_URL}/blog.html</link>
    <description>Notes on things I've been reading, thinking about, and building.</description>
EOF

for f in $(ls content/blog/*.md | sort -r); do
    slug=$(basename "$f" .md)
    date="${slug:0:10}"
    rfcdate=$(LC_ALL=C date -u -d "$date" '+%a, %d %b %Y 00:00:00 +0000' 2>/dev/null \
        || LC_ALL=C date -u -j -f '%Y-%m-%d' "$date" '+%a, %d %b %Y 00:00:00 +0000')
    pandoc "$f" --katex -t html --template=feed-item.xml \
        -V site_url="$SITE_URL" -V slug="$slug" -V rfcdate="$rfcdate"
done

cat <<EOF
  </channel>
</rss>
EOF
