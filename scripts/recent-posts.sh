#!/usr/bin/env bash
# Print a page's Markdown with the "<!-- recent-posts -->" line replaced by
# the newest N entries of the blog index, so the home page lists recent
# posts at build time (no runtime fetch).
# Usage: scripts/recent-posts.sh PAGE.md BLOG.md [N]
set -euo pipefail

PAGE="$1"
BLOG="$2"
N="${3:-3}"

awk -v n="$N" -v blog="$BLOG" '
    $0 == "<!-- recent-posts -->" {
        print "::: recent-posts"
        count = 0
        while ((getline line < blog) > 0) {
            if (line ~ /^- \[/ && count < n) { print line; count++ }
        }
        close(blog)
        print ""
        print "[all posts](blog.html){.all-posts}"
        print ":::"
        next
    }
    { print }
' "$PAGE"
