SRCDIR  := content
OUTDIR  := build
TEMPLATE := template.html

SOURCES := $(shell find $(SRCDIR) -name '*.md')
TARGETS := $(patsubst $(SRCDIR)/%.md,$(OUTDIR)/%.html,$(SOURCES))
IMAGES  := $(shell find $(SRCDIR) -path '*/images/*' -type f 2>/dev/null)
IMG_TARGETS := $(patsubst $(SRCDIR)/%,$(OUTDIR)/%,$(IMAGES))

# Files in build/ whose source no longer exists (e.g. after deleting a post)
STALE = $(filter-out $(TARGETS) $(IMG_TARGETS) $(OUTDIR)/style.css,\
          $(shell find $(OUTDIR) -type f 2>/dev/null))

PANDOC_FLAGS := --standalone --template=$(TEMPLATE) --highlight-style=syntax.theme --katex
# Every page depends on the blog index: its titles feed the CJK font subset
DEPS := $(TEMPLATE) syntax.theme $(SRCDIR)/blog.md scripts/font-vars.sh
# Per page: load only the CJK glyphs that page (and the blog index) uses
FONT_VARS = $$(scripts/font-vars.sh $< $(SRCDIR)/blog.md)

.PHONY: all clean serve prune

all: prune $(TARGETS) $(OUTDIR)/style.css $(IMG_TARGETS)

$(OUTDIR)/%.html: $(SRCDIR)/%.md $(DEPS)
	@mkdir -p $(dir $@)
	pandoc $(PANDOC_FLAGS) $(FONT_VARS) -o $@ $<

# Home page: recent posts are filled in from the blog index at build time
$(OUTDIR)/index.html: $(SRCDIR)/index.md scripts/recent-posts.sh $(DEPS)
	@mkdir -p $(dir $@)
	scripts/recent-posts.sh $< $(SRCDIR)/blog.md | pandoc $(PANDOC_FLAGS) $(FONT_VARS) -f markdown -o $@

$(OUTDIR)/style.css: style.css
	@mkdir -p $(OUTDIR)
	cp $< $@

$(OUTDIR)/%: $(SRCDIR)/%
	@mkdir -p $(dir $@)
	cp $< $@

prune:
	@$(if $(strip $(STALE)),rm -f $(STALE) && echo "Removed stale: $(STALE)" && find $(OUTDIR) -type d -empty -delete,true)

clean:
	rm -rf $(OUTDIR)

serve: all
	cd $(OUTDIR) && python3 -m http.server 8000
