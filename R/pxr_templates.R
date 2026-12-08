# Values with aggregations, and code templates for scripts.

#' Values of a table's variables, with aggregations
#'
#' Fetches the values that the variables of a table can take, as a tibble per
#' variable with code, label and type. Unlike [pxr_get_all_codes()] it can also
#' list the aggregations of PxWeb API v2 (values grouped into larger units,
#' e.g. local labour-market areas) and the codes they group together.
#'
#' @inheritParams pxr_get_metadata
#' @param var Variable codes or labels (case-insensitive), e.g. `"Region"`.
#'   `NULL` (the default) gives every variable. It is an error if the table
#'   lacks one of them.
#' @param include_aggregations Which aggregations to list:
#'   * `"codelists"` (the default): the ids of the aggregations, with type
#'     `"AggregationCodelist"`, but not their values. No extra calls to the API.
#'   * `"none"`: no aggregations.
#'   * `"all"`: every aggregation with its values. One call per aggregation,
#'     which can be many.
#'   * `"auto"`: `"all"` if the table has at most 30 aggregations, otherwise
#'     `"codelists"`.
#'   * a named vector per variable, e.g. `c(Region = "agg_RegionLA2018")`: those
#'     aggregations with their values. The variables not named get
#'     `"codelists"`, and names of variables not in `var` are ignored.
#'
#' @return A tibble if there is one variable (one in `var`, or a table with only
#'   one variable), otherwise a named list with one tibble per variable (named
#'   by the variable code). Each tibble has the
#'   columns `code`, `label` and `type`: `"Variable"` for the table's own
#'   values, `"Aggregation"` for the values of an aggregation (with the extra
#'   columns `agg_id`, `agg_label` and `members`, the grouped codes separated by
#'   `;`) and `"AggregationCodelist"` for an aggregation that was not fetched.
#' @seealso [pxr_get_all_codes()], [pxr_list_codelists()]
#' @export
#' @example inst/examples/pxr_get_values.R
pxr_get_values <- function(provider = "scb", tab, var = NULL,
                           include_aggregations = "codelists", lang = NULL) {
  metadata <- pxr_get_metadata(provider, tab, lang)
  vars <- NULL
  if (!is.null(var)) {
    if (!is.character(var) || length(var) == 0 || anyNA(var)) {
      stop("var must be NULL or variable codes or labels as text", call. = FALSE)
    }
    vars <- unique(vapply(var, function(v) .pxr_find_var(metadata, v), "", USE.NAMES = FALSE))
  }
  pxweb2_get_values(metadata, variables = vars, return_df_if_only_one_variable = TRUE,
                    include_aggregations = include_aggregations, quiet = TRUE, lang = lang)
}

# provider -> its id ("scb") if it has one, otherwise the URL, so that a
# template writes base_url = "scb" instead of the long URL
.pxr_template_base <- function(provider) {
  url <- .pxr_tables_url(provider)
  id <- .pxr_provider_id(provider)
  if (is.na(id)) url else id
}

#' Query template for a table
#'
#' Writes a query list with every variable of a table, as text to paste into a
#' script. Each variable gets `default_value` unless `overrides` gives it a
#' value. Edit the text and pass the list as `query` to [pxr_pxweb2_get_data()].
#'
#' @inheritParams pxr_get_metadata
#' @param default_value The value each variable gets, by default `"*"` (all
#'   values). `NA` leaves the variables out of the list.
#' @param overrides A named list of values for some variables, e.g.
#'   `list(Region = "20", Tid = "9999")`. `NA` leaves a variable out.
#' @param object_name The name of the list in the text, by default
#'   `"query_list"`.
#'
#' @return The text, invisibly. It is also printed.
#' @seealso [pxr_data_script_template()]
#' @export
#' @example inst/examples/pxr_query_list_template.R
pxr_query_list_template <- function(provider = "scb", tab, default_value = "*",
                                    overrides = list(), object_name = "query_list",
                                    lang = NULL) {
  pxweb2_query_list_template(
    .pxr_one_tab(tab), default_value = default_value, overrides = overrides,
    object_name = object_name, base_url = .pxr_tables_url(provider), lang = lang)
}

#' Ready-made data call for a table
#'
#' Writes a complete call to [pxr_pxweb2_get_data()] for a table, with the
#' table's title as a comment and every variable in the query, as text to paste
#' into a script. The text is also copied to the clipboard if possible.
#'
#' @inheritParams pxr_query_list_template
#' @param to_clipboard If `TRUE` (the default), the text is also copied to the
#'   clipboard. This needs the package clipr and a clipboard; without them the
#'   text is only printed.
#'
#' @return The text, invisibly. It is also printed.
#' @seealso [pxr_query_list_template()], [pxweb2_gui()] for choosing the values
#'   in a graphical interface
#' @export
#' @example inst/examples/pxr_data_script_template.R
pxr_data_script_template <- function(provider = "scb", tab, default_value = "*",
                                     overrides = list(), to_clipboard = TRUE,
                                     lang = NULL) {
  pxweb2_data_script_template(
    .pxr_one_tab(tab), default_value = default_value, overrides = overrides,
    to_clipboard = isTRUE(to_clipboard), base_url = .pxr_template_base(provider),
    lang = lang)
}
