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

.PHONY: all clean serve prune

all: prune $(TARGETS) $(OUTDIR)/style.css $(IMG_TARGETS)

$(OUTDIR)/%.html: $(SRCDIR)/%.md $(TEMPLATE) syntax.theme
	@mkdir -p $(dir $@)
	pandoc $(PANDOC_FLAGS) -o $@ $<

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
