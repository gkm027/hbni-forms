# hbni-forms

LaTeX templates for Homi Bhabha National Institute (HBNI) Ph.D. forms: the OGCE report and the annual progress review report. Fill in your details once and build every form with `make`.

| Form | Directory |
|------|-----------|
| Oral General Comprehensive Examination (OGCE) report | [`ogce/`](ogce/) |
| Annual Progress Review Report | [`progress_review_report/`](progress_review_report/) |

## Preview

Sample output, filled in with placeholder data:

| OGCE report | Progress Review Report (page 1) | Progress Review Report (page 2) |
|:-----------:|:-------------------------------:|:-------------------------------:|
| <img src="previews/ogce-1.png" width="260" alt="OGCE report"> | <img src="previews/progress_review_report-1.png" width="260" alt="Progress Review Report, page 1"> | <img src="previews/progress_review_report-2.png" width="260" alt="Progress Review Report, page 2"> |

The PDFs are not kept in the repository: run `make` to build them.

## Requirements

A TeX distribution with `pdflatex` and `latexmk` (TeX Live or MacTeX).

## Usage

1. Fill in your details and your Doctoral Committee once, in [`common/student.tex`](common/student.tex). Every form takes them from there.
2. Fill in the details that belong to one form only (meeting dates, grade, reports and so on) in `<form>/main.tex`.
3. In the OGCE form, you can print one of the observation boxes ticked by giving its number: `\begin{choices}[1]`. Without a number, all boxes are left empty to tick by hand.
4. Build:

```sh
make                  # build every form
make ogce             # build one form
make clean            # remove auxiliary files
make distclean        # also remove the PDFs
make list             # list the forms
make previews         # build, then render every page to previews/<form>-<page>.png (needs Ghostscript)
```

You can also build a form by hand from inside its directory: `cd ogce && latexmk -pdf main.tex`.

## Adding a new form

```sh
./new-form.sh <new_form_dir> [base_form_dir]   # base defaults to ogce
# or
make new NAME=<new_form_dir> [FROM=<base_form_dir>]
```

This copies `main.tex` from the base form and resets the header comment. Edit the new `main.tex`, then run `make <new_form_dir>`. Run `make previews` and add the new images to the Preview table above. `make` picks up any directory that contains a `main.tex`.

A form loads the shared layout with `\input{../common/hbni}` and can use:

| Command | What it does |
|---------|--------------|
| `\hbnititle[<space>]{<lines>}` | Logo and "Homi Bhabha National Institute" heading, followed by the given lines |
| `\committeetable` | Doctoral Committee table, built from `common/student.tex` |
| `\begin{choices}[<n>] ... \end{choices}` | List with tick boxes; box `<n>` is printed ticked |
| `\hbnisignoff[<space>][<space>][<space>]` | Dean–Academic signature, "To Dean, HBNI" and the C.C. line |
| `\StudentName`, `\Institution`, `\EnrolmentNo`, `\EnrolmentDate`, `\ThesisTitle`, `\BoardOfStudies`, `\OGCEDate` | Student details |

## Layout

```
common/
  hbni.tex       shared layout: packages, title block, committee table, tick boxes, sign-off
  student.tex    student and Doctoral Committee details (fill in once)
  logos/         hbni_logo.png
<form>/          main.tex (builds main.pdf, which is not committed)
previews/        PNG previews used in this README (make previews)
Makefile
new-form.sh
```

## License

The LaTeX sources, scripts and documentation are released under the [MIT License](LICENSE).

The HBNI logo (`common/logos/hbni_logo.png`, also shown in the `previews/` images) is **not** covered by that licence. It belongs to Homi Bhabha National Institute and is included only so that the forms match the official layout.
