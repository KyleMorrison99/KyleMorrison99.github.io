# Kyle Morrison — personal academic website

A [Quarto](https://quarto.org) website, published to GitHub Pages by GitHub Actions.
Everything still waiting on content is listed in [TODO.md](TODO.md).

## Preview and build

```bash
quarto preview    # live preview in the browser while you edit
quarto render     # full build into _site/ (not committed)
```

You need Quarto, and R with `tidyverse` and `here` (only for the publications script and for posts that run R code).

## Where things are

| What | Where |
|---|---|
| Navbar, footer, theme, search | `_quarto.yml` |
| Colours, fonts, chips, cards | `styles/custom.scss` (dark-mode colours: `styles/custom-dark.scss`) |
| Home page | `index.qmd` |
| Listing layouts (publications, talks, cards) | `_ejs/*.ejs` |
| Publication source data | `data/publications.bib`, `data/publication_links.csv` |
| Images, CV and slides | `images/`, `files/` |

## How to…

### Add a publication

1. Add the entry to `data/publications.bib` (export from Zotero or Google Scholar). Journal articles use `@article`; preprints use `@misc` with `howpublished = {Server name}`.
2. Run `Rscript R/build_publications.R`. It writes `publications/<citekey>/index.qmd` and adds a blank row for the new key to `data/publication_links.csv`.
3. Optional: fill in that row, then re-run the script.
   - `status`: `published`, `in-review`, `preprint` or `protocol` (blank = decided from the entry type)
   - `preprint`, `code`, `data`, `supplement`: URLs, each becomes a link chip
   - `cover`: path to an image in the repo, e.g. `images/covers/pnas-119-30.jpg` (journal cover or a figure); shown as a thumbnail
   - `categories`: separated by `;`. The Research page uses `Reporting & appraisal`, `Chemical pollution & health` and `Meta-research`.
4. Commit the `.bib`, the `.csv` and the `publications/` folder.

Never edit `publications/<citekey>/index.qmd` by hand: it is overwritten on every run. The script never changes existing rows of the CSV.

To remove a publication, delete it from the `.bib` and delete its folder in `publications/`.

### Add a talk

Copy any folder in `presentations/`, rename it (`yyyy-mm-dd-short-name`), and edit the YAML in its `index.qmd`: `title`, `date`, `event`, `location`, `kind`, and `links` (Slides / Video / Poster). Put slide and poster files in `files/` and link them as `/files/name.pdf`. Delete the `date_display` line once you have a real date.

### Write a post

Copy `posts/_template/` to `posts/yyyy-mm-dd-short-title/` and edit `index.qmd`. If the post runs R code, render it once on your computer (`quarto render`) and commit the `_freeze/` folder that appears; the GitHub Action reuses those results and never runs R.

### Post a news item

Copy any `.qmd` in `news/`, rename it, and edit `title`, `date` and `description`. Add `image:` and `image-alt:` for your own thumbnail. The newest three appear on the home page.

### Swap the CV

Replace `files/Morrison_CV.pdf` with the new PDF, keeping the same file name.

### Change the photo or banners

Put the image in `images/` and update the path and alt text in `index.qmd` (headshot), `research.qmd` or `tools/index.qmd` (banners), or the `image:` line of a tool page (cards).

### Redeploy

Commit and push to `main`. The workflow in `.github/workflows/publish.yml` builds and deploys the site; progress is under the repo's **Actions** tab.

## One-time GitHub setup

1. Create the repo as `KyleMorrison99/KyleMorrison99.github.io` so the site is served from `https://kylemorrison99.github.io`.
2. In the repo: **Settings → Pages → Build and deployment → Source: GitHub Actions**.
3. Custom domain (optional): add a file called `CNAME` containing the domain, add `CNAME` under `resources:` in `_quarto.yml`, set the domain in Settings → Pages, and update `site-url`.
