# TODO — content still needed from Kyle

Every item here is marked in the source with `TODO KYLE` and, where it shows, with a visible `[TODO]` box on the page. Search the repo for `TODO` to find them.

## Site-wide (`_quarto.yml`)
- [ ] In the GitHub repo: **Settings → Pages → Source: GitHub Actions** (if it still says "Deploy from a branch", the site shows the README instead of the built pages).
- [ ] Decide on a custom domain (see README).
- [ ] Replace `files/Morrison_CV.pdf` (currently a one-line placeholder PDF).

## Home (`index.qmd`)
- [ ] Headshot (currently `images/headshot-placeholder.svg`): shown in the header only (`logo:` in `_quarto.yml`).
- [ ] Footer icon links: ORCID, OSF, Bluesky, LinkedIn (commented out under `page-footer: center:` in `_quarto.yml`). Email, GitHub, Google Scholar and the posts RSS feed are live; COSSEE is linked in the footer text.
- [ ] Write your bio (the page shows `[TODO: bio]`; nothing has been drafted for you).
- [ ] Confirm the Interests list.
- [ ] Confirm how the two PhD entries should read (UNSW 2022–2025, Alberta 2025–present).
- [ ] Confirm the email address to publish (the CV's Gmail address is used).

## Research (`research.qmd`)
- [ ] Banner photo (`images/banner-research.svg` is a placeholder).
- [ ] Write the programme statement and a paragraph for each of the four sections (Ecotoxicology, Environmental health, Evidence synthesis methods, Reporting guidance). They are `[TODO]` placeholders; nothing has been drafted for you.
- [ ] Check which section each paper sits in (`categories` column of `data/publication_links.csv`; I assigned them from titles and journals only). The ones I was least sure of:
  - *Mapping meta-analyses on organochlorine pesticides* (the OCP map): under Evidence synthesis methods only. Should it also be under Ecotoxicology and/or Environmental health? The title does not say whether the mapped meta-analyses cover wildlife, human health or both.
  - *Integrating primary and meta-analytic effect size estimates … PFAS and organochlorine pesticides on human health*: under Environmental health only. Also Evidence synthesis methods?
  - *Systematic map of syntheses on anthropogenic noise impacts on wildlife*: under both Ecotoxicology and Evidence synthesis methods. Is noise at home under Ecotoxicology?
  - *Title, abstract and keywords: a practical guide*: under Other. Would you rather have it under Reporting guidance?
  - Under Other because they fit none of the four: Dragon Kill Points (authorship), Lombard effect, ejaculate traits, mate choice copying, environmental enrichment in rodent models, marginal R2 for mixed models. Say if you want a fifth section (e.g. ecology and evolution) or a different name than "Other".

## Tool pages (no longer in the menu; linked from Featured work on the home page)
- [ ] `tools/mates.qmd`: who it is for, motivation, the 14 items (or checklist link), how to use it, links to materials; optional picture in place of the icon.
- [ ] `tools/ocp-map.qmd`: summary and findings, links to interactive map / data / code; optional picture in place of the icon.
- [ ] `tools/roses.qmd`: decide what goes public (scope, timeline, how to take part); optional picture in place of the icon.

## Publications (`data/publications.bib`, `data/publication_links.csv`)
- [ ] DOIs (no JOURNAL button until added): the journal versions of Nakagawa et al. 2025 (*Global Change Biology*), Pollo et al. 2025 (*Royal Society Open Science*) and Martinig et al. 2026 (*BMC Biology*); Morrison et al. 2025 (*Environmental Pollution*, fish meta-analysis); Lagisz et al. 2026; Lenz et al. 2026; Macartney et al. 2024; Williams et al. 2024; Pottier et al. 2024; Santos et al. 2026 (*Biology Open*); Morrison et al. 2024; Nakagawa et al. 2023; Kunc et al. 2022; and a link for the Yang et al. 2024 bioRxiv preprint.
- [ ] Full author lists where Google Scholar cut them to ten names ("et al."): Morrison et al. 2025 (fish meta-analysis), Martinig et al. 2026, Pottier et al. 2024.
- [ ] PRISMA extensions paper: the author order follows Google Scholar (Morrison, Lagisz, Liu, ...); your CV had Liu second. Confirm.
- [ ] MATES: the site uses your CV's details (2026, vol. 207); Google Scholar lists it as 2025. Confirm.
- [ ] Volume / pages for Lagisz et al. 2026 (*Research Synthesis Methods*) and Lenz et al. 2026 (*Environmental Science and Pollution Research*) once assigned.
- [ ] Links for the preprints that have none: item bank (OSF), PFAS + OCP integration (EcoEvoRxiv), PFAS human health (EarthArXiv), environmental enrichment (bioRxiv), bivariate meta-analysis (bioRxiv).
- [ ] Santos et al. 2026 (*Biology Open*): Google Scholar cut the author list before your name, so you are not shown in bold. Supply the full list.
- [ ] Cover images: I can't download covers from publishers' websites, so published papers without a cover show a green tile with the journal's name. To use a real cover, send it (as you did before) or put it in `images/covers/` and add the path in the `cover` column of the CSV. Check each publisher's reuse terms.
- [ ] Preprint, code, data and supplement links for any paper (CSV columns).
- [ ] Check the section given to each paper (see Research above).
- [ ] Working Papers page: confirm that everything on it is still unpublished, and say which are under review (set `status` to `in-review`). The ROSES entry is the only one marked as a protocol.
- [ ] AutoMATES is not listed anywhere; say if it should be.

## Presentations (`presentations/*/index.qmd`)
- [ ] Exact date and city for every talk (only the year is known).
- [ ] Slides / video / poster links.
- [ ] Add the SETAC Northern Prairie Chapter evidence-synthesis talk (not in the CV).

## News (`news/*.qmd`)
- [ ] Three items (SORTEE election, MATES paper, Ten simple rules paper) are hidden with `draft: true` because you hadn't confirmed them. For each one you want shown: delete that line and set the exact date. Delete the files you don't want.
- [ ] Thumbnails, if you want them (news items are text-only for now; see `news/_metadata.yml`).

## Posts
- [ ] Replace or delete the placeholder post `posts/2026-12-08-welcome/`.

## Service (`service.qmd`)
- [ ] Start years and links for editorial roles.
- [ ] Confirm "Applied Ecology" is a separate journal from "Journal of Applied Ecology".
- [ ] Teaching Assistant: courses and years.
- [ ] Year of the Donald M Ross Scholarship; decide whether award amounts should be shown (left out for now).

## Contact (`contact.qmd`)
- [ ] A line inviting people to get in touch about collaborations (placeholder at the top of the page).
- [ ] Department / building for the address.
- [ ] Link to your COSSEE profile page.
