SRCDIR  := content
OUTDIR  := build
TEMPLATE := template.html

# Absolute site URL, used only for links inside the RSS feed.
# Override per build: make SITE_URL=https://example.com
SITE_URL ?= http://localhost:8000

SOURCES := $(shell find $(SRCDIR) -name '*.md')
TARGETS := $(patsubst $(SRCDIR)/%.md,$(OUTDIR)/%.html,$(SOURCES))
IMAGES  := $(shell find $(SRCDIR) -path '*/images/*' -type f 2>/dev/null)
IMG_TARGETS := $(patsubst $(SRCDIR)/%,$(OUTDIR)/%,$(IMAGES))
POSTS   := $(wildcard $(SRCDIR)/blog/*.md)
FEED    := $(OUTDIR)/feed.xml

# Files in build/ whose source no longer exists (e.g. after deleting a post)
STALE = $(filter-out $(TARGETS) $(IMG_TARGETS) $(OUTDIR)/style.css $(FEED),\
          $(shell find $(OUTDIR) -type f 2>/dev/null))

PANDOC_FLAGS := --standalone --template=$(TEMPLATE) --highlight-style=breezedark --katex

.PHONY: all clean serve prune

all: prune $(TARGETS) $(OUTDIR)/style.css $(IMG_TARGETS) $(FEED)

$(OUTDIR)/%.html: $(SRCDIR)/%.md $(TEMPLATE)
	@mkdir -p $(dir $@)
	pandoc $(PANDOC_FLAGS) -o $@ $<

$(OUTDIR)/style.css: style.css
	@mkdir -p $(OUTDIR)
	cp $< $@

$(FEED): $(POSTS) feed-item.xml scripts/build-feed.sh
	@mkdir -p $(OUTDIR)
	scripts/build-feed.sh "$(SITE_URL)" > $@

$(OUTDIR)/%: $(SRCDIR)/%
	@mkdir -p $(dir $@)
	cp $< $@

prune:
	@$(if $(strip $(STALE)),rm -f $(STALE) && echo "Removed stale: $(STALE)" && find $(OUTDIR) -type d -empty -delete,true)

clean:
	rm -rf $(OUTDIR)

serve: all
	cd $(OUTDIR) && python3 -m http.server 8000
