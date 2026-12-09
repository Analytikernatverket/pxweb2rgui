# Metadata of a table: its variables, whether it exists and when it was updated.
# Thin wrappers around the internal pxweb2_* functions, with the arguments of
# the other pxr_ functions (provider, tab, lang).

# tab must be one table id (a metadata object is not accepted here)
.pxr_one_tab <- function(tab) {
  if (missing(tab) || is.null(tab) || !is.character(tab) || length(tab) != 1 ||
      is.na(tab) || !nzchar(trimws(tab))) {
    stop("tab must be one table id as text", call. = FALSE)
  }
  trimws(tab)
}

# tab may be several table ids; duplicates are dropped
.pxr_tabs_arg <- function(tab) {
  if (missing(tab) || is.null(tab) || !is.character(tab) || length(tab) == 0 ||
      anyNA(tab) || !all(nzchar(trimws(tab)))) {
    stop("tab must be one or more table ids as text", call. = FALSE)
  }
  unique(trimws(tab))
}

# "2026-06-02T00:59:31Z", a Date or a POSIXct -> "2026-06-02T00:59:31Z" (UTC)
.pxr_datetime_arg <- function(x) {
  if (inherits(x, "POSIXt") && length(x) == 1 && !is.na(x)) {
    return(format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
  }
  if (inherits(x, "Date") && length(x) == 1 && !is.na(x)) {
    return(paste0(format(x, "%Y-%m-%d"), "T00:00:00Z"))
  }
  if (is.character(x) && length(x) == 1 && !is.na(x) &&
      grepl("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$", x)) {
    return(x)
  }
  stop("reference_datetime must be one Date, one POSIXct or text in the format ",
       "'YYYY-MM-DDTHH:MM:SSZ', e.g. '2025-05-28T06:00:00Z'", call. = FALSE)
}

#' Metadata of a table
#'
#' Fetches a table's metadata: its title, variables, values, time of the
#' latest update, notes and, in PxWeb API v2, the code lists of the variables.
#' Metadata that has been fetched before in the session is reused, see
#' `options(pxweb2r.cache_minutes)`. Use [pxr_get_variables()] for a table of
#' the variables and [pxr_get_all_codes()] or [pxr_get_all_labels()] for their
#' values.
#'
#' @inheritParams pxr_get_all_tabs
#' @param tab Table id, e.g. `"TAB638"`. In PxWeb API v1 the table's path below
#'   the provider's URL, e.g. `"indikatorer/Indikatorm.px"`, or an id without
#'   folders that is looked up in the table list. Obligatorisk.
#'
#' @return A list in the form of json-stat2 metadata, the same for every
#'   provider: among others `label` (the title), `updated`, `id` (the variable
#'   codes in the table's order), `role` and `dimension` (one element per
#'   variable, with its label and values). An error is thrown if the table does
#'   not exist.
#' @seealso [pxr_get_variables()], [pxr_table_exists()]
#' @export
#' @example inst/examples/pxr_get_metadata.R
pxr_get_metadata <- function(provider = "scb", tab, lang = NULL) {
  pxweb2_get_metadata(.pxr_one_tab(tab), base_url = .pxr_tables_url(provider), lang = lang)
}

#' Variables of a table
#'
#' Lists the variables of a table with their codes, labels, number of values
#' and role. Useful before writing a query: it shows which variables can be
#' left out (eliminated) and which is the time variable.
#'
#' @inheritParams pxr_get_metadata
#'
#' @return A tibble with one row per variable in the table's order and the
#'   columns `code`, `label`, `size` (number of values), `elimination` (`TRUE`
#'   if the variable can be left out of a query, which then sums over it or uses
#'   its default value), `role` (`"time"`, `"contents"`, `"geo"` or `"other"`)
#'   and `show` (how the provider shows the values: `"value"`, `"code"` or
#'   `"code_value"`; `NA` if not given).
#' @seealso [pxr_get_metadata()], [pxr_get_all_codes()]
#' @export
#' @example inst/examples/pxr_get_variables.R
pxr_get_variables <- function(provider = "scb", tab, lang = NULL) {
  v <- pxweb2_get_variables(pxr_get_metadata(provider, tab, lang))
  v[] <- lapply(v, unname)
  v
}

#' Check whether tables exist
#'
#' Asks the provider whether each table id exists. Only a "not found" answer
#' gives `FALSE`; other errors, such as no network, are errors.
#'
#' @inheritParams pxr_get_all_tabs
#' @param tab One or more table ids, e.g. `c("TAB638", "TAB9999999")`. In
#'   PxWeb API v1 the table's path below the provider's URL. Obligatorisk.
#'
#' @return A logical vector named by the table ids: `TRUE` if the table exists,
#'   `FALSE` otherwise.
#' @seealso [pxr_get_all_tabs()]
#' @export
#' @example inst/examples/pxr_table_exists.R
pxr_table_exists <- function(provider = "scb", tab) {
  base_url <- .pxr_tables_url(provider)
  tabs <- .pxr_tabs_arg(tab)
  vapply(tabs, function(t) pxweb2_table_exists(t, base_url = base_url), logical(1))
}

#' When tables were last updated
#'
#' Asks the provider when each table was last updated. The answer is always
#' fetched anew, so a table updated during the session is not missed.
#'
#' @inheritParams pxr_table_exists
#'
#' @return A character vector named by the table ids with the time of the
#'   latest update in UTC, in the format `"2026-06-02T00:59:31Z"`, or `NA` if the
#'   provider does not give it. PxWeb API v1 only gives the provider's local
#'   time, which is returned as it is with `Z` added, so it can be an hour or two
#'   off.
#' @seealso [pxr_table_needs_update()]
#' @export
#' @example inst/examples/pxr_table_updated.R
pxr_table_updated <- function(provider = "scb", tab) {
  base_url <- .pxr_tables_url(provider)
  tabs <- .pxr_tabs_arg(tab)
  vapply(tabs, function(t) {
    as.character(pxweb2_table_updated(t, base_url = base_url) %||% NA_character_)[1]
  }, character(1))
}

#' Check whether tables have been updated since a given time
#'
#' Compares the time each table was last updated with a time of your own, for
#' example when your data were last fetched. Use it in a script that runs
#' regularly to fetch data only when something has changed.
#'
#' @inheritParams pxr_table_exists
#' @param reference_datetime The time to compare with: a `Date` (midnight UTC),
#'   a `POSIXct`, or text in the format `"YYYY-MM-DDTHH:MM:SSZ"` (UTC), e.g.
#'   `"2025-05-28T06:00:00Z"`. Obligatorisk.
#'
#' @return A logical vector named by the table ids: `TRUE` if the table was
#'   updated after `reference_datetime`, `FALSE` otherwise and `NA` if the
#'   provider does not give the time of the update.
#' @seealso [pxr_table_updated()]
#' @export
#' @example inst/examples/pxr_table_needs_update.R
pxr_table_needs_update <- function(provider = "scb", tab, reference_datetime) {
  if (missing(reference_datetime)) stop("reference_datetime must be supplied", call. = FALSE)
  ref <- .pxr_datetime_arg(reference_datetime)
  updated <- pxr_table_updated(provider, tab)
  stats::setNames(.pxr_utc_text(updated) > .pxr_utc_text(ref), names(updated))
}

# "2026-06-02T00:59:31Z", with fractions of a second or an offset such as
# "+02:00", -> "2026-06-02T00:59:31" in UTC, so the times compare as text.
# Without a zone the time is taken as UTC; NA for anything else.
.pxr_utc_text <- function(x) {
  x <- as.character(x)
  ok <- grepl("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}", x)
  x <- sub("\\.\\d+", "", x)
  x <- sub("[Zz]$", "+0000", x)
  x <- sub("([+-]\\d{2}):?(\\d{2})$", "\\1\\2", x)
  x <- ifelse(grepl("[+-]\\d{4}$", x), x, paste0(x, "+0000"))
  t <- as.POSIXct(ifelse(ok, x, NA), format = "%Y-%m-%dT%H:%M:%S%z", tz = "UTC")
  format(t, "%Y-%m-%dT%H:%M:%S", tz = "UTC")
}
