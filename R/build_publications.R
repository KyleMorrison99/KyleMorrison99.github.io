# =============================================================================
# build_publications.R
#
# Turns data/publications.bib into one Quarto page per publication:
#     publications/<citekey>/index.qmd
# Three pages then pick these up: Publications (publications/index.qmd),
# Working Papers (working-papers.qmd) and Research (research.qmd).
#
# How to use
#   1. Export / edit data/publications.bib (Zotero, Google Scholar, by hand).
#   2. Run from the project root:   Rscript R/build_publications.R
#   3. Optionally fill in extra links (preprint, code, data, supplement),
#      status and categories in data/publication_links.csv, then re-run.
#
# What is safe
#   * data/publication_links.csv is only ever APPENDED to (new citation keys
#     get a blank row). Existing rows are never changed, so links you typed
#     survive every re-run.
#   * publications/<citekey>/index.qmd files are fully regenerated each run.
#     Never edit them by hand - edit the .bib or the .csv instead.
#   * Folders whose key is no longer in the .bib are reported, not deleted.
#
# Dependencies: tidyverse and here only (no BibTeX package needed).
# =============================================================================

suppressPackageStartupMessages({
  library(tidyverse)
  library(here)
})

# ---- Settings ----------------------------------------------------------------

bib_file   <- here("data", "publications.bib")
links_file <- here("data", "publication_links.csv")
out_dir    <- here("publications")

# The author to print in bold: family name + first initial.
my_family  <- "Morrison"
my_initial <- "K"

# Columns of the links CSV. `status` is one of: published, in-review, preprint,
# protocol (a registered protocol). Blank = decided from the BibTeX entry type.
# Anything other than published is listed on the Working Papers page instead of
# Publications. `categories` is a semicolon-separated list, e.g.
# "Ecotoxicology; Evidence synthesis methods". The names must match the section
# names in research.qmd exactly, or be "Other".
# `cover` is an optional image path such as images/covers/pnas-119-30.jpg (the
# journal cover or a figure); it is shown as a thumbnail beside the entry.
# Published papers with no cover get a plain green tile with the journal's
# name instead (written to images/journal-tiles/, see section 4b).
link_cols <- c("key", "status", "preprint", "code", "data", "supplement", "categories", "cover")

# ---- 1. A small BibTeX parser --------------------------------------------------
# Handles the usual Zotero / Google Scholar export: @type{key, field = {value},
# field = "value", field = 2026 }. Nested braces inside values are fine.

# Position of the brace that closes the one opened at `open_pos`.
find_closing_brace <- function(chars, open_pos) {
  depth <- 0
  for (i in seq(open_pos, length(chars))) {
    if (chars[i] == "{") depth <- depth + 1
    if (chars[i] == "}") {
      depth <- depth - 1
      if (depth == 0) return(i)
    }
  }
  stop("Unbalanced braces in the .bib file (entry starting near character ", open_pos, ").")
}

# Parse the "field = value, field = value" part of one entry into a named list.
parse_fields <- function(body) {
  chars  <- str_split(body, "")[[1]]
  n      <- length(chars)
  fields <- list()
  i <- 1
  while (i <= n) {
    rest <- str_sub(body, i)
    # Next "name =" (field names are letters, digits, - or _)
    m <- str_match(rest, "^[\\s,]*([A-Za-z][A-Za-z0-9_-]*)\\s*=\\s*")
    if (is.na(m[1, 1])) break
    name <- str_to_lower(m[1, 2])
    i <- i + str_length(m[1, 1])
    if (i > n) break
    if (chars[i] == "{") {                      # {braced value}
      close <- find_closing_brace(chars, i)
      value <- str_sub(body, i + 1, close - 1)
      i <- close + 1
    } else if (chars[i] == "\"") {              # "quoted value"
      close <- i + str_locate(str_sub(body, i + 1), "\"")[1, "start"]
      value <- str_sub(body, i + 1, close - 1)
      i <- close + 1
    } else {                                    # bare value, e.g. year = 2026
      value <- str_match(str_sub(body, i), "^[^,\\s]+")[1, 1]
      i <- i + str_length(value)
    }
    # Tidy: drop protective braces {MATES}, collapse whitespace, -- to en dash.
    value <- value |>
      str_replace_all("[{}]", "") |>
      str_replace_all("\\\\&", "&") |>
      str_squish()
    fields[[name]] <- value
  }
  fields
}

# Parse a whole .bib file into a tibble: one row per entry, one column per field,
# plus `type`, `key` and `raw` (the original entry text, used for the BibTeX button).
parse_bib <- function(path) {
  # Drop % comment lines, then work on one long string.
  text  <- read_lines(path) |> discard(\(x) str_detect(x, "^\\s*%")) |> str_c(collapse = "\n")
  chars <- str_split(text, "")[[1]]
  starts <- str_locate_all(text, "@[A-Za-z]+\\s*\\{")[[1]]

  map(seq_len(nrow(starts)), function(r) {
    open  <- starts[r, "end"]
    close <- find_closing_brace(chars, open)
    type  <- str_to_lower(str_extract(str_sub(text, starts[r, "start"], open), "[A-Za-z]+"))
    if (type %in% c("comment", "string", "preamble")) return(NULL)
    inner <- str_sub(text, open + 1, close - 1)
    key   <- str_trim(str_extract(inner, "^[^,]+"))
    body  <- str_remove(inner, "^[^,]+,")
    as_tibble(c(list(type = type, key = key,
                     raw = str_trim(str_sub(text, starts[r, "start"], close))),
                parse_fields(body)))
  }) |>
    compact() |>
    bind_rows()
}

# ---- 2. Formatting helpers -----------------------------------------------------

# "Morrison, Kyle" / "Kyle Morrison" / "Morrison, K." -> list(family, given initials)
split_name <- function(name) {
  if (str_detect(name, ",")) {
    parts  <- str_split_fixed(name, ",", 2)
    family <- str_trim(parts[1]); given <- str_trim(parts[2])
  } else {
    words  <- str_split(name, "\\s+")[[1]]
    family <- last(words); given <- str_c(head(words, -1), collapse = " ")
  }
  # Already initials (contains a full stop)? keep. Otherwise reduce to initials.
  if (!str_detect(given, "\\.") && given != "") {
    # "Hansjoerg P" -> "H.P."; short all-caps tokens are already initials,
    # so "Aneesh PH" -> "A.P.H." (this is how Google Scholar exports them).
    given <- str_split(given, "[\\s]+")[[1]] |>
      map_chr(\(w) if (str_detect(w, "^[[:upper:]]{1,3}$")) str_c(str_split(w, "")[[1]], ".", collapse = "")
                   else str_c(str_sub(w, 1, 1), ".")) |>
      str_c(collapse = "")
  }
  list(family = family, given = given)
}

# Author string for display. `bold` = wrapper put around my own name, e.g.
# c("<strong>", "</strong>") for HTML or c("**", "**") for markdown.
format_authors <- function(author_field, bold = c("", "")) {
  if (is.na(author_field)) return("")
  names <- str_split(author_field, "\\s+and\\s+")[[1]]
  out <- map_chr(names, function(nm) {
    if (str_to_lower(str_trim(nm)) == "others") return("et al.")
    p   <- split_name(nm)
    txt <- if (p$given == "") p$family else str_c(p$family, ", ", p$given)
    is_me <- p$family == my_family && str_starts(p$given, my_initial)
    if (is_me) str_c(bold[1], txt, bold[2]) else txt
  })
  str_c(out, collapse = ", ")
}

# Shortened author list for listings: long lists (more than `max_n` names)
# keep the first names up to and including mine, then "…" and the last author,
# plus a muted count, e.g. "A, B, Morrison, K., … Nakagawa, S. (39 authors)".
# The publication's own page always shows the full list.
format_authors_short <- function(author_field, max_n = 10, keep = 6) {
  if (is.na(author_field)) return("")
  names <- str_split(author_field, "\\s+and\\s+")[[1]]
  real  <- names[str_to_lower(str_trim(names)) != "others"]
  if (length(names) <= max_n) return(format_authors(author_field, c("<strong>", "</strong>")))
  is_me <- map_lgl(real, \(nm) { p <- split_name(nm); p$family == my_family && str_starts(p$given, my_initial) })
  upto  <- max(keep, if (any(is_me)) which(is_me)[1] else 0)
  first <- format_authors(str_c(real[seq_len(min(upto, length(real)))], collapse = " and "), c("<strong>", "</strong>"))
  has_others <- length(real) < length(names)
  tail_txt <- if (has_others || upto >= length(real) - 1) " et al." else
    str_c(" … ", format_authors(last(real)))
  count <- if (has_others) "" else str_c(" <span class=\"author-count\">(", length(real), " authors)</span>")
  str_c(first, ",", tail_txt, count)
}

# "Journal, 22(10), e1014841" - journal wrapped in `em` (HTML tags or markdown *).
format_venue <- function(journal, volume, number, pages, em = c("<em>", "</em>")) {
  if (is.na(journal)) return("")
  out <- str_c(em[1], journal, em[2])
  if (!is.na(volume)) {
    out <- str_c(out, ", ", volume)
    if (!is.na(number)) out <- str_c(out, "(", number, ")")
  }
  if (!is.na(pages)) out <- str_c(out, ", ", str_replace_all(pages, "-+", "–"))
  out
}

html_escape <- function(x) {
  x |> str_replace_all("&", "&amp;") |> str_replace_all("<", "&lt;") |>
    str_replace_all(">", "&gt;") |> str_replace_all("\"", "&quot;")
}

# A safe double-quoted YAML string.
yaml_str <- function(x) {
  str_c("\"", x |> str_replace_all("\\\\", "\\\\\\\\") |> str_replace_all("\"", "\\\\\""), "\"")
}

blank_to_na <- function(x) if_else(is.na(x) | str_trim(x) == "", NA_character_, str_trim(x))

# ---- 3. Read the .bib and the links CSV ----------------------------------------

bib <- parse_bib(bib_file)
if (nrow(bib) == 0) stop("No entries found in ", bib_file)
if (any(duplicated(bib$key))) stop("Duplicate citation keys: ", str_c(bib$key[duplicated(bib$key)], collapse = ", "))

# Make sure every field the script uses exists as a column, even if no entry has it.
needed <- c("author", "title", "journal", "howpublished", "year", "date",
            "volume", "number", "pages", "doi", "url")
for (col in setdiff(needed, names(bib))) bib[[col]] <- NA_character_

# Links CSV: create it if missing; append blank rows for new keys; never
# modify existing rows.
if (file.exists(links_file)) {
  links <- read_csv(links_file, col_types = cols(.default = col_character()))
  for (col in setdiff(link_cols, names(links))) links[[col]] <- NA_character_
} else {
  links <- tibble(!!!set_names(rep(list(character()), length(link_cols)), link_cols))
}
new_keys <- setdiff(bib$key, links$key)
if (length(new_keys) > 0) {
  links <- bind_rows(links, tibble(key = new_keys))
  write_csv(links, links_file, na = "")
  message("Added ", length(new_keys), " new row(s) to data/publication_links.csv: ",
          str_c(new_keys, collapse = ", "))
}

# ---- 4. Combine and derive the fields the site needs ---------------------------

pubs <- bib |>
  left_join(links |> select(all_of(link_cols)) |> mutate(across(everything(), blank_to_na)),
            by = "key") |>
  mutate(
    # Status: CSV wins; otherwise journal articles are "published" and
    # everything else (@misc, @unpublished, ...) is a "preprint".
    status = coalesce(status, if_else(type == "article", "published", "preprint")),
    # Where it appeared: journal for articles, server name for preprints.
    journal = coalesce(journal, howpublished),
    doi     = str_remove(doi, "^https?://(dx\\.)?doi\\.org/"),
    doi_url = if_else(is.na(doi), url, str_c("https://doi.org/", doi)),
    # Listing date: exact `date` field if given, else 1 January of the year.
    date    = coalesce(date, str_c(year, "-01-01"))
  )

bad_status <- setdiff(pubs$status, c("published", "in-review", "preprint", "protocol"))
if (length(bad_status) > 0) stop("Unknown status value(s) in the CSV: ", str_c(bad_status, collapse = ", "))

# ---- 4b. Journal-name tiles for papers without a cover ---------------------------
# Real journal covers can't be downloaded automatically, so every published
# paper without a `cover` in the CSV gets a simple tile (an SVG file) showing
# the journal's name, one file per journal, in images/journal-tiles/. These
# files are regenerated on every run: don't edit them. To use a real cover,
# put the image in images/covers/ and its path in the CSV's `cover` column;
# the tile is then no longer used.
tile_dir <- here("images", "journal-tiles")

journal_tile_svg <- function(journal) {
  # Wrap the name onto short lines, then pick a font size that fits the tile
  # (120 x 160 units; about 104 units of width and 110 of height for text).
  # 0.68 em per character leaves room for wide bold serif fonts (Georgia,
  # DejaVu Serif) as well as narrow ones.
  lines <- str_split(str_wrap(journal, width = 11), "\n")[[1]]
  size  <- min(17, 104 / (0.68 * max(nchar(lines))), 110 / (1.25 * length(lines)))
  step  <- size * 1.25
  first <- 80 - step * (length(lines) - 1) / 2 + size * 0.35   # centre the block
  text  <- str_c(
    "<tspan x=\"60\" y=\"", round(first + step * (seq_along(lines) - 1), 1), "\">",
    html_escape(lines), "</tspan>", collapse = "")
  str_c(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 120 160\" role=\"img\">",
    "<rect width=\"120\" height=\"160\" fill=\"#2F6B41\"/>",
    "<rect x=\"6\" y=\"6\" width=\"108\" height=\"148\" fill=\"none\" stroke=\"#FFFFFF\" stroke-opacity=\"0.4\"/>",
    "<line x1=\"40\" y1=\"138\" x2=\"80\" y2=\"138\" stroke=\"#FFFFFF\" stroke-opacity=\"0.6\"/>",
    "<text fill=\"#FFFFFF\" font-family=\"Georgia, 'Times New Roman', serif\" font-weight=\"bold\" ",
    "font-size=\"", round(size, 1), "\" text-anchor=\"middle\">", text, "</text></svg>")
}

pubs <- pubs |>
  mutate(
    tile = status == "published" & is.na(cover) & !is.na(journal),
    tile_file = if_else(tile, str_c(str_replace_all(str_to_lower(journal), "[^a-z0-9]+", "-"), ".svg"), NA_character_),
    cover_alt = case_when(
      tile ~ str_c("Tile showing the name of the journal, ", journal, "."),
      !is.na(cover) ~ str_c("Cover image for ", coalesce(journal, "this publication"), "."),
      .default = NA_character_
    ),
    cover = if_else(tile, str_c("images/journal-tiles/", tile_file), cover)
  )
dir.create(tile_dir, showWarnings = FALSE)
pubs |> filter(tile) |> distinct(journal, tile_file) |>
  pwalk(\(journal, tile_file) write_lines(journal_tile_svg(journal), file.path(tile_dir, tile_file)))
# Remove tiles for journals no longer used.
unused <- setdiff(list.files(tile_dir, pattern = "\\.svg$"), pubs$tile_file)
invisible(file.remove(file.path(tile_dir, unused)))

# ---- 5. Write one index.qmd per publication ------------------------------------

write_publication <- function(p) {
  authors_html <- format_authors(p$author, c("<strong>", "</strong>"))
  authors_md   <- format_authors(p$author, c("**", "**"))
  authors_text <- format_authors(p$author)
  venue_html   <- format_venue(p$journal, p$volume, p$number, p$pages)
  venue_md     <- format_venue(p$journal, p$volume, p$number, p$pages, em = c("*", "*"))

  # Link buttons, in display order. The entry's own DOI/URL is the PRE-PRINT
  # link for preprints and papers in review (they have no journal version yet),
  # the PROTOCOL link for protocols, and the JOURNAL link otherwise. BibTeX is
  # added by the page templates.
  doi_label <- switch(p$status, "preprint" = , "in-review" = "Pre-print", "protocol" = "Protocol", "Journal")
  # Skip the CSV's `preprint` link when the entry's own link is already
  # labelled PRE-PRINT, so the same button is not shown twice.
  own_link_is_preprint <- doi_label == "Pre-print" && !is.na(p$doi_url)
  chips <- tribble(
    ~text,        ~url,
    doi_label,    p$doi_url,
    "Pre-print",  if (own_link_is_preprint) NA_character_ else p$preprint,
    "Code",       p$code,
    "Data",       p$data,
    "Supplement", p$supplement
  ) |> filter(!is.na(url))

  cats <- if (is.na(p$categories)) character() else str_trim(str_split(p$categories, ";")[[1]])

  yaml <- c(
    "---",
    "# GENERATED by R/build_publications.R - do not edit by hand.",
    "# Edit data/publications.bib or data/publication_links.csv and re-run.",
    str_c("title: ", yaml_str(p$title)),
    str_c("date: ", p$date),
    str_c("year: ", p$year),
    str_c("status: ", p$status),
    # Unfinished work (preprints, in review, protocols) goes on the Working
    # Papers page; everything else on Publications.
    str_c("working_paper: ", if (p$status %in% c("preprint", "in-review", "protocol")) "true" else "false"),
    str_c("description: ", yaml_str(str_c(authors_text, " (", p$year, "). ", coalesce(p$journal, ""), "."))),
    str_c("authors_html: ", yaml_str(authors_html)),
    str_c("authors_text: ", yaml_str(authors_text)),
    str_c("authors_short_html: ", yaml_str(format_authors_short(p$author))),
    str_c("venue: ", yaml_str(coalesce(p$journal, ""))),
    str_c("venue_html: ", yaml_str(venue_html)),
    # Thumbnail (root-relative so it works from any page). A real cover goes in
    # `image:`, which Quarto also uses as the preview picture when the page is
    # shared; a journal-name tile goes in `tile:` instead, because social sites
    # can't show SVG previews. The listing templates show either. `image: false`
    # stops Quarto picking the tile from the page body as the preview instead.
    if (isTRUE(p$tile)) "image: false",
    if (!is.na(p$cover)) c(
      str_c(if (isTRUE(p$tile)) "tile: " else "image: ", yaml_str(str_c("/", str_remove(p$cover, "^/")))),
      str_c(if (isTRUE(p$tile)) "tile-alt: " else "image-alt: ", yaml_str(p$cover_alt))),
    if (length(cats) > 0) c("categories:", str_c("  - ", map_chr(cats, yaml_str))),
    if (nrow(chips) > 0) c("links:", map2(chips$text, chips$url, \(t, u) c(
      str_c("  - text: ", yaml_str(t)), str_c("    url: ", yaml_str(u)))) |> unlist()),
    "bibtex: |",
    str_c("  ", str_split(p$raw, "\n")[[1]]),
    "---"
  )

  status_note <- switch(p$status,
    "preprint"  = " [Preprint]{.pub-status}",
    "in-review" = " [In review]{.pub-status}",
    "protocol"  = " [Protocol]{.pub-status}",
    "")

  # Small outlined buttons with Bootstrap icons, matching the listing template.
  icon_for <- c(Journal = "newspaper", "Pre-print" = "unlock-fill", Code = "code-slash",
                Data = "table", Supplement = "box2", Protocol = "file-earmark-text")
  btn <- "publication-link btn btn-outline-primary"
  chip_html <- c(
    "```{=html}",
    "<ul class=\"publication-links\">",
    map2_chr(chips$text, chips$url, \(t, u) str_c(
      "  <li><a class=\"", btn, "\" href=\"", html_escape(u), "\"><i class=\"bi bi-",
      coalesce(icon_for[t], "link-45deg"), "\" aria-hidden=\"true\"></i> ", html_escape(t), "</a></li>")),
    str_c("  <li><button type=\"button\" class=\"", btn, " bibtex-copy\" data-bibtex=\"",
          str_replace_all(html_escape(p$raw), "\n", "&#10;"),
          "\"><i class=\"bi bi-quote\" aria-hidden=\"true\"></i> <span class=\"bibtex-label\">BibTeX</span></button></li>"),
    "</ul>",
    "```"
  )

  cover_md <- if (is.na(p$cover)) character() else c(
    str_c("![](/", str_remove(p$cover, "^/"), "){.pub-cover-large fig-alt=\"", p$cover_alt, "\"}"), "")

  body <- c(
    "",
    cover_md,
    str_c(authors_md, " (", p$year, "). ", p$title, ". ", venue_md,
          if (venue_md == "") "" else ".", status_note),
    "",
    chip_html,
    "",
    "## BibTeX",
    "",
    "::: {.bibtex-block}",
    "```bibtex",
    p$raw,
    "```",
    ":::",
    ""
  )

  dir.create(file.path(out_dir, p$key), showWarnings = FALSE, recursive = TRUE)
  write_lines(c(yaml, body), file.path(out_dir, p$key, "index.qmd"))
}

pubs |> pwalk(\(...) write_publication(list(...)))
message("Wrote ", nrow(pubs), " publication page(s) to publications/<citekey>/index.qmd")

# ---- 6. Report leftovers ---------------------------------------------------------

existing <- list.dirs(out_dir, full.names = FALSE, recursive = FALSE)
stale    <- setdiff(existing, pubs$key)
if (length(stale) > 0) {
  message("Note: these folders in publications/ have no entry in the .bib ",
          "(delete them by hand if no longer wanted): ", str_c(stale, collapse = ", "))
}
