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
| Colours, fonts, link buttons, list layouts | `styles/custom.scss` (dark-mode colours: `styles/custom-dark.scss`) |
| Home page | `index.qmd` (hero, research-area cards, number tiles, lists) |
| Header photo, name, one-line description, menu, footer icons | `_quarto.yml` (`navbar:` and `page-footer:`) |
| Research sections | `research.qmd` |
| Working Papers page | `working-papers.qmd` (filled automatically, see below) |
| Listing layouts (publications, working papers, talks, tools) | `_ejs/*.ejs` |
| Publication source data | `data/publications.bib`, `data/publication_links.csv` |
| Images, CV and slides | `images/`, `files/` |

## How to…

### Add a publication

1. Add the entry to `data/publications.bib` (export from Zotero or Google Scholar). Journal articles use `@article`; preprints use `@misc` with `howpublished = {Server name}`.
2. Run `Rscript R/build_publications.R`. It writes `publications/<citekey>/index.qmd` and adds a blank row for the new key to `data/publication_links.csv`.
3. Optional: fill in that row, then re-run the script.
   - `status`: `published`, `in-review`, `preprint` or `protocol` (blank = decided from the entry type). Anything not `published` is listed on the Working Papers page instead of Publications; change it to `published` when the paper is out.
   - `preprint`, `code`, `data`, `supplement`: URLs, each becomes a link button
   - `cover`: path to an image in the repo, e.g. `images/covers/pnas-119-30.jpg` (journal cover or a figure); shown as a thumbnail. Published papers without one get a green tile with the journal's name, made by the script in `images/journal-tiles/` (don't edit those files).
   - `categories`: separated by `;`. Use the research section names exactly: `Ecotoxicology`, `Environmental health`, `Evidence synthesis methods`, `Reporting guidance`, or `Other` for papers that fit none. A paper can have more than one. They decide which section of the Research page lists the paper, and they are the filter on the Publications page.
4. Commit the `.bib`, the `.csv` and the `publications/` folder.

Never edit `publications/<citekey>/index.qmd` by hand: it is overwritten on every run. The script never changes existing rows of the CSV.

To remove a publication, delete it from the `.bib` and delete its folder in `publications/`.

### Move a working paper to Publications

The Working Papers page lists every entry whose status is `preprint`, `in-review` or `protocol`; the Publications page lists the rest. When a paper comes out: update its entry in `data/publications.bib` (change `@misc` to `@article`, add the journal, volume, pages and DOI), set `status` to `published` (or leave it blank) in `data/publication_links.csv`, put the preprint's URL in the `preprint` column if you want to keep that link, and re-run `Rscript R/build_publications.R`.

### Add or rename a research section

Sections live in `research.qmd`: each has a `listing` block in the YAML at the top (with a `category`) and a heading, paragraph and `::: {#id}` block in the text. The `category` must match, letter for letter, a name used in the `categories` column of `data/publication_links.csv`. To rename a section, change the name in both places and re-run the script.

### Add a talk

Copy any folder in `presentations/`, rename it (`yyyy-mm-dd-short-name`), and edit the YAML in its `index.qmd`: `title`, `date`, `event`, `location`, `kind`, and `links` (Slides / Video / Poster). Put slide and poster files in `files/` and link them as `/files/name.pdf`. Delete the `date_display` line once you have a real date.

### Write a post

Copy `posts/_template/` to `posts/yyyy-mm-dd-short-title/` and edit `index.qmd`. If the post runs R code, render it once on your computer (`quarto render`) and commit the `_freeze/` folder that appears; the GitHub Action reuses those results and never runs R.

### Post a news item

Copy any `.qmd` in `news/`, rename it, and edit `title`, `date` and `description`. Add `image:` and `image-alt:` for your own thumbnail. The newest three appear on the home page.

### Swap the CV

Replace `files/Morrison_CV.pdf` with the new PDF, keeping the same file name.

### Change the photo or banners

Put the image in `images/` and update the path and alt text in `_quarto.yml` (`logo:` and `logo-alt:`, the photo in the header; it is the only photo, as the home page hero shows artwork from `R/make_hero_art.R`), `research.qmd` (banner), or a tool page: swap its `icon:` line for `image:` and `image-alt:` (the comment at the top of each tool page shows how).

### Redeploy

Commit and push to `main`. The workflow in `.github/workflows/publish.yml` builds and deploys the site; progress is under the repo's **Actions** tab.

### Design notes

The look borrows from four sites, without copying their files: the header and footer from Jekyll Now (github.com/barryclark/jekyll-now); the home page's small uppercase labels, cards, number tiles and round buttons from patricepottierlab.com; the thin rules between home-page sections from bobwonglab.org; and the publication, working-paper and featured-work lists from jepusto.com. Colours are set once at the top of `styles/custom.scss` (dark mode: `styles/custom-dark.scss`), with the contrast ratio noted beside each.

The "At a glance" numbers on the home page are counted from the files (papers in `publications/`, talks and seminars in `presentations/`), so they update themselves.

The artwork in the home page's hero (a funnel plot of green dots, in a light and a dark version) is drawn by `Rscript R/make_hero_art.R`, which writes `images/hero-art-light.svg` and `images/hero-art-dark.svg`. Change `seed` in that script for a different arrangement of dots.

Dark mode: visitors whose device is set to dark mode see the dark theme first (`respect-user-color-scheme: true` in `_quarto.yml`); the switch in the header toggles it.

## One-time GitHub setup

1. The repo is `KyleMorrison99/KyleMorrison99.github.io`, so the site is served from `https://kylemorrison99.github.io`.
2. In the repo: **Settings → Pages → Build and deployment → Source: GitHub Actions**.
3. Custom domain (optional): add a file called `CNAME` containing the domain, add `CNAME` under `resources:` in `_quarto.yml`, set the domain in Settings → Pages, and update `site-url`.
