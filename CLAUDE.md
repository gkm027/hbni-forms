# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

LaTeX versions of Homi Bhabha National Institute (HBNI) Ph.D. forms. Each form has its own directory (`ogce/`, `progress_review_report/`, ...) containing only `main.tex`. Everything shared lives in `common/`.

## Commands

```sh
make                         # build every form (any dir containing main.tex)
make ogce                    # build one form
make clean / make distclean  # remove aux files / aux files + PDFs
make previews                # build, then render every page to previews/<form>-<page>.png with gs
./new-form.sh <dir> [base]   # scaffold a form by copying base (default ogce); also: make new NAME=<dir> FROM=<base>
```

The Makefile runs `latexmk -pdf` inside each form directory. The build must run from there, because forms load `../common/hbni` by relative path. There are no tests or linters. To check a change, build every form, since `common/` is shared, and look at the PDFs. Check page counts: the OGCE form must stay on 1 page and the progress report on 2. Ghostscript is available to render pages for a visual check: `gs -q -sDEVICE=png16m -r60 -o out_%d.png main.pdf`.

## Architecture

- `common/hbni.tex` is the shared layout, loaded with `\input{../common/hbni}` right after `\documentclass`. It is an `\input` file rather than a `.sty` so that it can be loaded by relative path without TEXINPUTS. It wraps its contents in `\makeatletter` / `\makeatother`, loads all common packages (including `geometry`, which forms adjust with `\geometry{...}`), and `\input`s `common/student.tex`. It defines:
  - `\hbnititle[<vspace>]{<lines>}`: the logo is overlaid with `\makebox` next to a centred tabular, inside `\title` (via `titling`).
  - `\committeetable`: a non-floating `tabularx` built from `\CommitteeMembers`. Each `\member{name}{email}{designation}` expands to one row. tabularx typesets its body several times, so the row counter is reset inside the first header cell; keep it there.
  - The `choices` environment: an enumerate whose labels are `\square`, or `\boxtimes` for the selected item. `\hbni@box` must stay robust, and it reads `\c@<counter>` directly because enumitem redefines `\value` while it builds labels.
  - `\hbnisignoff[..][..][..]`: the Dean sign-off. Its three optional spacings reproduce each form's original vertical spacing.
- `common/student.tex` holds the data shared across forms: student macros (`\StudentName`, `\OGCEDate`, ...) and the `\CommitteeMembers` list. Data used by a single form stays in that form's `main.tex`.
- Forms differ in page geometry: OGCE uses `\geometry{ignoreheadfoot, top=1cm, bottom=0cm}` to fit on one page, and the progress report uses `\geometry{margin=1in}`. Negative `\vspace` after `\maketitle` pulls the body up. Small layout edits can push a form onto another page.

## Conventions

- The sample student (Mr. Raju Rastogi, etc.), the committee names and the `lipsum` text are placeholders.
- In `progress_review_report`, the numbered items run across several `enumerate` environments that share numbering through enumitem's `series=boxed` / `resume=boxed`. A new numbered section needs `[resume=boxed]`. Its footnotes continue after the title's `\thanks` because of `\continuousmarks`.
- Each `main.tex` starts with a header comment block (FILE / DESCRIPTION / LAST REVISED). It carries no personal names or contact details. `new-form.sh` rewrites DESCRIPTION and LAST REVISED with awk, so keep that layout. Update `LAST REVISED` on substantive edits.
- PDFs are not committed (`*.pdf` is in `.gitignore`). `previews/*.png` are committed instead and shown in the README. Rerun `make previews` after any change that alters the output and commit the images with the `.tex` change. A new form's pages need adding to the README's Preview table.
- A new form needs a row in the README table.
- The repository is MIT-licensed except the HBNI logo, which `LICENSE` and the README exclude. Keep that exclusion if the logo moves or another third-party asset is added.
