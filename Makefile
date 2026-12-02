# Build HBNI forms. Every directory that contains a main.tex counts as a form.
#   make                 build all forms
#   make ogce            build one form
#   make clean           remove auxiliary files (keeps PDFs)
#   make distclean       remove auxiliary files and PDFs
#   make previews        build all forms and render every page to previews/<form>-<page>.png
#   make new NAME=foo    scaffold a new form (see new-form.sh)

LATEXMK := latexmk -pdf -interaction=nonstopmode -halt-on-error
FORMS   := $(patsubst %/main.tex,%,$(wildcard */main.tex))
GS      := gs -q -dSAFER -dBATCH -dNOPAUSE -sDEVICE=png16m -r100 \
           -dTextAlphaBits=4 -dGraphicsAlphaBits=4

.PHONY: all clean distclean list new previews $(FORMS)

all: $(FORMS)

$(FORMS):
	cd $@ && $(LATEXMK) main.tex

list:
	@echo $(FORMS)

clean:
	@for f in $(FORMS); do (cd $$f && latexmk -c main.tex); done

distclean:
	@for f in $(FORMS); do (cd $$f && latexmk -C main.tex); done

previews: all
	@command -v gs >/dev/null || { echo "previews need Ghostscript (gs)"; exit 1; }
	@mkdir -p previews
	@for f in $(FORMS); do \
		rm -f previews/$$f-*.png; \
		$(GS) -o "previews/$$f-%d.png" $$f/main.pdf && echo "previews/$$f-*.png"; \
	done

new:
	@test -n "$(NAME)" || { echo "usage: make new NAME=<form_dir> [FROM=<existing_form>]"; exit 1; }
	./new-form.sh $(NAME) $(FROM)
