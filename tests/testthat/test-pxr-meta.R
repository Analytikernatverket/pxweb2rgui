test_that("pxr_get_metadata and pxr_get_variables pass provider, tab and lang on", {
  seen <- NULL
  local_mocked_bindings(pxweb2_get_metadata = function(table_id, base_url, lang = NULL, ...) {
    seen <<- list(table_id = table_id, base_url = base_url, lang = lang)
    mock_metadata(table_id)
  })
  m <- pxr_get_metadata("ssb", " 07459 ", lang = "en")
  expect_equal(seen$table_id, "07459")
  expect_match(seen$base_url, "ssb.no")
  expect_equal(seen$lang, "en")
  expect_equal(m$label, "Testtabell 07459")

  v <- pxr_get_variables(tab = "TAB638")
  expect_match(seen$base_url, "scb.se")
  expect_equal(v$code, c("Region", "Kon", "ContentsCode", "Tid"))
  expect_equal(v$role, c("geo", "other", "contents", "time"))
  expect_equal(v$size, c(25L, 2L, 2L, 10L))
  expect_equal(v$elimination, c(TRUE, TRUE, FALSE, FALSE))
})

test_that("pxr_get_metadata wants one table id", {
  expect_error(pxr_get_metadata(tab = c("A", "B")), "one table id")
  expect_error(pxr_get_metadata(tab = NA_character_), "one table id")
  expect_error(pxr_get_metadata(), "one table id")
  expect_error(pxr_get_metadata("okand", "TAB638"), "Unknown provider")
})

test_that("pxr_table_exists and pxr_table_updated are named by table id", {
  local_mocked_bindings(
    pxweb2_table_exists = function(table_id, base_url) table_id != "TAB0",
    pxweb2_table_updated = function(table, base_url) {
      if (table == "TAB0") NA_character_ else if (table == "TABNULL") NULL else "2026-02-24T07:00:00Z"
    }
  )
  expect_identical(pxr_table_exists(tab = c("TAB638", "TAB0", "TAB638")),
                   c(TAB638 = TRUE, TAB0 = FALSE))
  expect_identical(pxr_table_updated(tab = c("TAB638", "TAB0", "TABNULL")),
                   c(TAB638 = "2026-02-24T07:00:00Z", TAB0 = NA, TABNULL = NA))
  expect_error(pxr_table_exists(tab = character()), "one or more table ids")
})

test_that("pxr_table_needs_update compares with text, Date and POSIXct", {
  local_mocked_bindings(pxweb2_table_updated = function(table, base_url) {
    switch(table, A = "2026-02-24T07:00:00Z", B = "2026-02-24T07:00:00.123Z", C = NA_character_)
  })
  expect_identical(pxr_table_needs_update(tab = "A", reference_datetime = "2026-02-24T06:59:59Z"),
                   c(A = TRUE))
  expect_identical(pxr_table_needs_update(tab = "A", reference_datetime = "2026-02-24T07:00:00Z"),
                   c(A = FALSE))
  expect_identical(pxr_table_needs_update(tab = c("A", "B", "C"),
                                          reference_datetime = as.Date("2026-02-24")),
                   c(A = TRUE, B = TRUE, C = NA))
  expect_identical(pxr_table_needs_update(tab = "A",
                     reference_datetime = as.POSIXct("2026-02-24 08:00:00", tz = "Europe/Stockholm")),
                   c(A = FALSE))
  expect_identical(pxr_table_needs_update(tab = "A",
                     reference_datetime = as.POSIXct("2026-02-24 07:59:00", tz = "Europe/Stockholm")),
                   c(A = TRUE))
  expect_error(pxr_table_needs_update(tab = "A", reference_datetime = "2026-02-24"), "YYYY-MM-DD")
  expect_error(pxr_table_needs_update(tab = "A"), "must be supplied")
})

# regression (code-review 2026-12-08): an offset such as "+02:00" was ignored
test_that("pxr_table_needs_update honours UTC offsets", {
  local_mocked_bindings(pxweb2_table_updated = function(table, base_url) {
    c(A = "2026-06-02T01:30:00+02:00", B = "2026-06-02T02:30:00+02:00",
      C = "2026-06-02T00:30:00.123Z", D = "okänt")[[table]]
  })
  expect_identical(
    pxr_table_needs_update(tab = c("A", "B", "C", "D"), reference_datetime = "2026-06-02T00:00:00Z"),
    c(A = FALSE, B = TRUE, C = TRUE, D = NA)
  )
})

# regression (code-review 2026-12-08): pxr_get_labels and the other functions in
# pxr_labels.R did not take the provider's name or "msb"
test_that("the label functions take the provider's name", {
  seen <- NULL
  local_mocked_bindings(pxweb2_get_metadata = function(table_id, base_url, lang = NULL, ...) {
    seen <<- base_url
    mock_metadata(table_id)
  })
  prov <- pxweb2_providers()
  pxr_get_all_codes(prov$name[prov$id == "scb"], "TAB638")
  expect_identical(seen, pxweb2_base_url("scb"))
  pxr_get_all_codes("msb", "TAB638")
  expect_identical(seen, pxweb2_base_url("mcf"))
})