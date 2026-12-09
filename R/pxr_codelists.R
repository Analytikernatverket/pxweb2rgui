# Code lists (value sets and aggregations) and GET URLs from PxWeb API v2.

#' Code lists of a table
#'
#' Lists the code lists that the variables of a table offer: value sets (other
#' selections of the values, e.g. only the counties) and aggregations (values
#' grouped into larger units, e.g. local labour-market areas). Only PxWeb API v2
#' has code lists; a table elsewhere gives an empty result. Fetch one of them
#' with [pxr_get_codelist()], or use its id in `include_aggregations` in
#' [pxr_pxweb2_get_data()].
#'
#' @inheritParams pxr_get_metadata
#'
#' @return A tibble with one row per code list and the columns `variable` (the
#'   variable the code list belongs to), `id`, `type` (`"Valueset"` or
#'   `"Aggregation"`) and `label`. No rows if the table has no code lists.
#' @seealso [pxr_get_codelist()]
#' @export
#' @example inst/examples/pxr_list_codelists.R
pxr_list_codelists <- function(provider = "scb", tab, lang = NULL) {
  pxweb2_list_codelists(pxr_get_metadata(provider, tab, lang), lang = lang)
}

#' One code list
#'
#' Fetches the values of a code list by its id. Code-list ids are the same in
#' every table of a provider, so no table is needed, e.g.
#' `"vs_RegionKommun07"` (the municipalities of Sweden) or `"agg_RegionLA2018"`
#' (local labour-market areas). Find the ids of a table with
#' [pxr_list_codelists()]. Only PxWeb API v2 has code lists.
#'
#' @inheritParams pxr_get_all_tabs
#' @param codelist_id Code-list id, e.g. `"vs_RegionKommun07"`. Obligatorisk.
#'
#' @return A tibble with one row per value and the columns `code`, `label` and
#'   `value_map` (a list column with the codes the value stands for: the code
#'   itself in a value set, the codes that are grouped together in an
#'   aggregation).
#' @seealso [pxr_list_codelists()]
#' @export
#' @example inst/examples/pxr_get_codelist.R
pxr_get_codelist <- function(provider = "scb", codelist_id, lang = NULL) {
  if (missing(codelist_id)) stop("codelist_id must be supplied", call. = FALSE)
  pxweb2_get_codelist(codelist_id, lang = lang, base_url = .pxr_tables_url(provider))
}

#' Table and query from a GET URL
#'
#' Turns the GET URL of a selection in a PxWeb API v2 into a table id and a
#' query for [pxr_pxweb2_get_data()]. At Statistics Sweden the URL is shown in
#' the statistical database under *Spara* -> *API-uttag* -> *GET*. Make the
#' selection in the database, copy the URL and get the same data in R.
#'
#' Only URLs to the data of a table in PxWeb API v2 are understood, that is
#' URLs with `/tables/<table id>/data` in them.
#'
#' @param url The GET URL as text, e.g.
#'   `"https://statistikdatabasen.scb.se/api/v2/tables/TAB638/data?lang=sv&valuecodes[Tid]=2024"`.
#'   Obligatorisk.
#'
#' @return A list with `table` (the table id), `query` (a named list with the
#'   selected codes per variable), `base_url` (the tables endpoint of the API,
#'   to use as `base_url` in [pxr_pxweb2_get_data()]), `lang` (the language in
#'   the URL, or `NULL`), `codelist` (a named character vector of the code lists
#'   in the URL, or `NULL`) and `include_aggregations` (the aggregations among
#'   them, to pass as `include_aggregations` to [pxr_pxweb2_get_data()], or
#'   `NULL`).
#' @seealso [pxr_pxweb2_get_data()]
#' @export
#' @example inst/examples/pxr_url_to_query.R
pxr_url_to_query <- function(url) {
  if (missing(url) || !is.character(url) || length(url) != 1 || is.na(url)) {
    stop("url must be one URL as text", call. = FALSE)
  }
  url <- trimws(url)
  if (!grepl("^https?://[^?]*/tables/[^/?]+/data", url)) {
    stop("url must be a GET URL to the data of a table in a PxWeb API v2, with ",
         "/tables/<table id>/data in it", call. = FALSE)
  }
  out <- pxweb2_GET_url_to_px(url)
  c(out[c("table", "query")],
    list(base_url = sub("^([^?]*/tables/).*$", "\\1", url)),
    out[c("lang", "codelist", "include_aggregations")])
}
