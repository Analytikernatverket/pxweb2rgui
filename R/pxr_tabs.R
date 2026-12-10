# Lists of the tables a provider publishes.

# provider given as id ("scb"), name ("Statistiska centralbyrån (SCB), Sverige",
# case-insensitive) or URL -> the tables endpoint stored in the package
.pxr_tables_url <- function(provider) {
  if (missing(provider) || is.null(provider) || length(provider) != 1 ||
      is.na(provider) || !nzchar(trimws(provider))) {
    stop("provider must be one provider id, provider name or URL", call. = FALSE)
  }
  provider <- trimws(provider)
  id <- .pxr_provider_id(provider)
  pxweb2_base_url(if (is.na(id)) provider else id)
}

# provider id ("scb"), name (case-insensitive) or the old id "msb" -> the
# provider's id; NA for a URL or an unknown provider
.pxr_provider_id <- function(provider) {
  provider <- tolower(trimws(provider))
  if (grepl("^https?://", provider)) return(NA_character_)
  prov <- pxweb2_providers()
  hit <- match(provider, c(tolower(prov$id), tolower(prov$name), "msb"))
  c(prov$id, prov$id, "mcf")[hit]
}

# "2026-05-12" -> Date; NULL stays NULL
.pxr_since_date <- function(updated_since) {
  if (is.null(updated_since)) return(NULL)
  d <- if (length(updated_since) == 1 && is.character(updated_since) &&
           grepl("^\\d{4}-\\d{2}-\\d{2}$", updated_since)) {
    as.Date(updated_since, format = "%Y-%m-%d", optional = TRUE)
  } else NA
  if (is.na(d)) {
    stop("updated_since must be a date as text in the format year-month-day, ",
         "e.g. \"2026-05-12\"", call. = FALSE)
  }
  d
}

.pxr_tabs <- function(provider, updated_since, lang, include_discontinued = FALSE) {
  if (!is.logical(include_discontinued) || length(include_discontinued) != 1 ||
      is.na(include_discontinued)) {
    stop("include_discontinued must be TRUE or FALSE", call. = FALSE)
  }
  base_url <- .pxr_tables_url(provider)
  since <- .pxr_since_date(updated_since)
  args <- list(base_url = base_url, lang = lang)
  # without the argument the APIs leave discontinued tables out
  if (include_discontinued) args$includeDiscontinued <- TRUE
  # let the API do a first selection; the exact date is checked below
  if (!is.null(since)) {
    args$pastDays <- max(1, as.integer(Sys.Date() - since) + 1)
  }
  raw <- do.call(pxweb2_search_tables, args)
  raw <- as.data.frame(raw, stringsAsFactors = FALSE)
  col <- function(name) {
    if (name %in% names(raw)) as.character(raw[[name]]) else rep(NA_character_, nrow(raw))
  }
  out <- data.frame(tabellid = col("id"),
                    tab_name = col("label"),
                    updated = as.Date(substr(col("updated"), 1, 10)),
                    stringsAsFactors = FALSE)
  if (include_discontinued) {
    disc <- as.logical(col("discontinued"))
    # API v2 and Statistics Denmark leave the field out for tables that are not
    # discontinued; API v1 does not say at all
    if (!.pxweb1_is_url(base_url)) disc[is.na(disc)] <- FALSE
    out$discontinued <- disc
  }
  if (!is.null(since)) out <- out[!is.na(out$updated) & out$updated >= since, , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' All tables of a provider
#'
#' Lists the tables that a provider publishes, optionally only those updated
#' on or after a given date.
#'
#' PxWeb API v1 has no list of tables. Sites with search list every table at
#' once. On sites without search, such as `"skolverket"`, and on sites whose
#' search was found to list tables that no longer exist or miss new ones, such
#' as `"slu_skog"` and `"karlstad"`, every folder is read instead, which on a
#' large site can take some minutes the first time in a session; a message says
#' so when it starts. In API v1 `tabellid` is the table's path, which can be used
#' as it is in the other functions.
#'
#' @param provider The statistics provider, by default `"scb"`. It can also be the
#'   provider's full name as the package stores it (e.g. the Swedish name of
#'   Statistics Sweden) or a URL to a PxWeb API v1 or v2; a provider with both
#'   versions is always used through v2. The names are case-insensitive:
#'   * `"scb"`: Statistics Sweden (API v2)
#'   * `"ssb"`: Statistics Norway (API v2)
#'   * `"dst"`: Statistics Denmark (an API of its own)
#'   * `"statfin"`: Statistics Finland (API v1)
#'   * `"fohm"`: Public Health Agency of Sweden (API v1)
#'   * `"sjv"`: Swedish Board of Agriculture (API v1)
#'   * `"tillvaxtanalys"`: Swedish Agency for Growth Policy Analysis (API v1)
#'   * `"konj"`: National Institute of Economic Research, Sweden (API v1)
#'   * `"konj_prognos"`: National Institute of Economic Research, latest
#'     forecast (API v1)
#'   * `"skolverket"`: Swedish National Agency for Education (API v1)
#'   * `"vgr_arbetsmarknad"`, `"vgr_demografi"`, `"vgr_folkhalsa"`,
#'     `"vgr_gransregional"`, `"vgr_personal"`: the databases of Region Västra
#'     Götaland (API v1)
#'   * `"nordicstats"`: Nordic Statistics database, statistics on all the Nordic
#'     countries from Nordregio (nordicstatistics.org, API v1, English only)
#'   * `"csn"`: Swedish Board of Student Finance (API v1, Swedish only)
#'   * `"energimyndigheten"`: Swedish Energy Agency (API v1)
#'   * `"mcf"`, also `"msb"`: Swedish Civil Defence and Resilience Agency, formerly
#'     MSB (API v1)
#'   * `"skogsstyrelsen"`, `"skogsstyrelsen_d"`: the two databases of the Swedish
#'     Forest Agency (API v1)
#'   * `"slu_skog"`: Swedish National Forest Inventory, SLU (API v1)
#'   * `"kulturanalys"`: Swedish Agency for Cultural Policy Analysis (API v1,
#'     Swedish only)
#'   * `"lansstyrelsen"`: the County Administrative Boards' joint database on
#'     the environment of the forest landscape (API v1, Swedish only)
#'   * `"irena"`: International Renewable Energy Agency (IRENA), renewable
#'     energy in all the world's countries (API v1, English only)
#'   * Swedish municipalities, one id per database (API v1, Swedish only):
#'     `"goteborg"` and `"goteborg_socioekonomi"` (Gothenburg), `"helsingborg"`,
#'     `"karlstad"`, `"orebro"`, the databases of Linkoping:
#'     `"linkoping"` (the whole municipality), `"linkoping_basomraden"`,
#'     `"linkoping_delomraden"`, `"linkoping_sureg14"`, `"linkoping_regso"`,
#'     `"linkoping_geoutskott"`, `"linkoping_suregsoc"`,
#'     `"linkoping_samlad_planering"`, `"linkoping_skolkvalitet"`,
#'     `"linkoping_enkater"`, `"linkoping_ungdom"`, `"linkoping_omvarld"`, and the
#'     databases of Norrkoping: `"norrkoping_arbetsmarknad"`,
#'     `"norrkoping_befolkning"`, `"norrkoping_bilinnehav"`, `"norrkoping_boende"`,
#'     `"norrkoping_flyttningar"`, `"norrkoping_folkhalsa"`,
#'     `"norrkoping_inkomster"`, `"norrkoping_skola"`, `"norrkoping_utbildning"`
#' @param updated_since Keep only tables updated on or after this date, given
#'   as text in the format year-month-day, e.g. `"2026-05-12"`. `NULL` (the
#'   default) keeps all tables.
#' @param lang Language code; `NULL` = `getOption("pxweb2r.lang")` or the
#'   provider's default language.
#' @param include_discontinued If `TRUE`, discontinued tables (tables that are
#'   no longer updated) are listed too, and the result gets the column
#'   `discontinued`. `FALSE` (the default) leaves them out. PxWeb API v1 does not
#'   say which tables are discontinued, so there every table is listed either way
#'   and `discontinued` is `NA`.
#'
#' @return A data frame with the columns `tabellid` (table id), `tab_name`
#'   (table name) and `updated` (the date the table was last updated, class
#'   `Date`), one row per table, and `discontinued` (`TRUE` or `FALSE`) if
#'   `include_discontinued = TRUE`.
#' @seealso [pxr_search_tabs()]
#' @export
#' @example inst/examples/pxr_get_all_tabs.R
pxr_get_all_tabs <- function(provider = "scb", updated_since = NULL, lang = NULL,
                             include_discontinued = FALSE) {
  .pxr_tabs(provider, updated_since, lang, include_discontinued)
}

#' Search tables by name
#'
#' Lists the tables of a provider whose names contain any of the given texts,
#' optionally only those updated on or after a given date. The matching is
#' literal (not regular expressions) and does not distinguish between upper
#' and lower case. In PxWeb API v1 the whole table list is read first, see
#' [pxr_get_all_tabs()].
#'
#' @inheritParams pxr_get_all_tabs
#' @param search_str A character vector of texts. A table is kept if its name
#'   contains at least one of them. Obligatorisk.
#'
#' @return A data frame with the columns `tabellid`, `tab_name` and `updated`,
#'   and `discontinued` if `include_discontinued = TRUE`, as [pxr_get_all_tabs()].
#'   Empty if no table matches.
#' @seealso [pxr_get_all_tabs()]
#' @export
#' @example inst/examples/pxr_search_tabs.R
pxr_search_tabs <- function(provider = "scb", updated_since = NULL, lang = NULL, search_str,
                            include_discontinued = FALSE) {
  if (missing(search_str) || is.null(search_str) || length(search_str) == 0 ||
      anyNA(search_str) || !is.character(search_str)) {
    stop("search_str must be a character vector with at least one text", call. = FALSE)
  }
  out <- .pxr_tabs(provider, updated_since, lang, include_discontinued)
  keep <- .pxr_filter(ifelse(is.na(out$tab_name), "", out$tab_name), contains = search_str)
  out <- out[keep, , drop = FALSE]
  rownames(out) <- NULL
  out
}
