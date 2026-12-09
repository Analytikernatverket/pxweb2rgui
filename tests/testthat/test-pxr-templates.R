local_meta <- function(env = parent.frame()) {
  local_mocked_bindings(
    pxweb2_get_metadata = function(table_id, base_url, lang = NULL, ...) mock_metadata(table_id),
    .env = env
  )
}

test_that("pxr_get_values gives a tibble for one variable and a list for several", {
  local_meta()
  reg <- pxr_get_values(tab = "TAB638", var = "region")
  expect_s3_class(reg, "tbl_df")
  expect_equal(sum(reg$type == "Variable"), 25)
  expect_equal(reg$code[reg$type == "AggregationCodelist"], "agg_RegionA-region")

  l <- pxr_get_values(tab = "TAB638", var = c("Kon", "Tid"), include_aggregations = "none")
  expect_named(l, c("Kon", "Tid"))
  expect_equal(l$Kon$label, c("män", "kvinnor"))

  expect_named(pxr_get_values(tab = "TAB638"), c("Region", "Kon", "ContentsCode", "Tid"))
  expect_error(pxr_get_values(tab = "TAB638", var = "Alder"), "does not exist")
})

test_that("pxr_query_list_template returns the text and prints it", {
  local_meta()
  out <- capture.output(txt <- pxr_query_list_template(tab = "TAB638",
    overrides = list(Region = c("01", "02"), Kon = NA), object_name = "q"))
  expect_equal(txt, paste0('q <- list(\n  Region = c("01", "02"),\n',
                           '  ContentsCode = "*",\n  Tid = "*"\n)'))
  expect_equal(paste(out, collapse = "\n"), txt)
})

test_that("pxr_data_script_template writes the provider id, not the URL", {
  local_meta()
  local_mocked_bindings(.pxweb2_resolve_lang = function(lang, base_url) lang %||% "sv")
  capture.output(txt <- pxr_data_script_template("SSB", "07459", to_clipboard = FALSE))
  expect_match(txt, 'base_url = "ssb")$')
  expect_match(txt, "^# Testtabell 07459\ndataset_df <- pxr_pxweb2_get_data\\(")
  capture.output(txt2 <- pxr_data_script_template("https://data.ssb.no/api/pxwebapi/v2/", "07459",
                                                  to_clipboard = FALSE, lang = "en"))
  expect_match(txt2, 'base_url = "https://data.ssb.no/api/pxwebapi/v2/tables/")$')
  expect_match(txt2, 'lang = "en"')
})

test_that("include_discontinued is passed on and adds the column", {
  seen <- NULL
  local_mocked_bindings(pxweb2_search_tables = function(...) {
    seen <<- list(...)
    tibble::tibble(id = c("A", "B"), label = c("a", "b"), updated = "2026-01-01T00:00:00Z",
                   discontinued = c(NA, TRUE))
  })
  out <- pxr_get_all_tabs()
  expect_null(seen$includeDiscontinued)
  expect_named(out, c("tabellid", "tab_name", "updated"))
  out <- pxr_search_tabs(search_str = "a", include_discontinued = TRUE)
  expect_true(seen$includeDiscontinued)
  expect_equal(out$discontinued, FALSE)
  expect_error(pxr_get_all_tabs(include_discontinued = NA), "TRUE or FALSE")
})

# regression (behavior-verifier 2026-12-08): names that are not syntactic in R
# were written without backticks
test_that("templates write non-syntactic names in backticks", {
  expect_identical(.pxweb2_r_name(c("Tid", "Reg ion-x", "if")),
                   c("Tid", "`Reg ion-x`", "`if`"))
})

# regression (behavior-verifier 2026-12-08): include_aggregations naming a
# variable not in var gave "subscript out of bounds"
test_that("pxr_get_values ignores include_aggregations for variables not in var", {
  local_mocked_bindings(pxweb2_get_metadata = function(table_id, ...) mock_metadata(table_id))
  v <- pxr_get_values(tab = "TAB638", var = "Region",
                      include_aggregations = c(Region = "codelists", Tid = "all"))
  expect_s3_class(v, "tbl_df")
  expect_true(all(c("code", "label", "type") %in% names(v)))
})