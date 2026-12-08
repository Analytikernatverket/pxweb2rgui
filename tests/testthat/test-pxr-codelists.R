test_that("pxr_list_codelists reads the code lists from the metadata", {
  local_mocked_bindings(pxweb2_get_metadata = function(table_id, base_url, lang = NULL, ...) {
    mock_metadata(table_id)
  })
  cl <- pxr_list_codelists(tab = "TAB638")
  expect_equal(cl$id, c("vs_RegionLän07", "agg_RegionA-region"))
  expect_equal(cl$type, c("Valueset", "Aggregation"))
  expect_equal(unique(cl$variable), "Region")
})

test_that("pxr_get_codelist passes provider and lang on, and wants an id", {
  seen <- NULL
  local_mocked_bindings(pxweb2_get_codelist = function(codelist_id, lang = NULL, base_url) {
    seen <<- list(id = codelist_id, lang = lang, base_url = base_url)
    tibble::tibble(code = "01", label = "x", value_map = list("01"))
  })
  pxr_get_codelist("ssb", "vs_Fylker", lang = "en")
  expect_equal(seen$id, "vs_Fylker")
  expect_equal(seen$lang, "en")
  expect_match(seen$base_url, "ssb.no")
  expect_error(pxr_get_codelist("scb"), "must be supplied")
})

test_that("pxr_get_codelist gives a clear error outside API v2", {
  expect_error(pxr_get_codelist("sjv", "vs_x"), "no code lists")
  expect_error(pxr_get_codelist("dst", "vs_x"), "no code lists")
})

test_that("pxr_url_to_query turns a GET URL into table, query and base_url", {
  url <- paste0("https://statistikdatabasen.scb.se/api/v2/tables/TAB638/data?lang=en",
                "&valuecodes[Region]=0114,0115&codelist[Region]=agg_RegionLA2018",
                "&valuecodes[Tid]=2024&valuecodes%5BContentsCode%5D=BE0101N1")
  x <- pxr_url_to_query(url)
  expect_named(x, c("table", "query", "base_url", "lang", "codelist", "include_aggregations"))
  expect_equal(x$table, "TAB638")
  expect_equal(x$query, list(Region = c("0114", "0115"), Tid = "2024", ContentsCode = "BE0101N1"))
  expect_equal(x$base_url, "https://statistikdatabasen.scb.se/api/v2/tables/")
  expect_equal(x$lang, "en")
  expect_equal(x$include_aggregations, c(Region = "agg_RegionLA2018"))

  y <- pxr_url_to_query("https://data.ssb.no/api/pxwebapi/v2/tables/07459/data?valuecodes[Tid]=2024")
  expect_equal(y$base_url, "https://data.ssb.no/api/pxwebapi/v2/tables/")
  expect_null(y$lang)
  expect_null(y$codelist)
})

test_that("pxr_url_to_query rejects what is not a v2 GET URL", {
  expect_error(pxr_url_to_query("https://statistik.sjv.se/PXWeb/api/v1/sv/db/x.px"), "PxWeb API v2")
  expect_error(pxr_url_to_query(c("a", "b")), "one URL")
  expect_error(pxr_url_to_query(), "one URL")
})

# regression (behavior-verifier 2026-12-08): commas inside top()/range() split the
# value, and valueCodes with a capital C was not read
test_that("pxr_url_to_query keeps top() and range() whole and ignores case", {
  u <- paste0("https://statistikdatabasen.scb.se/api/v2/tables/TAB1/data?",
              "valueCodes%5BTid%5D=range(2000,2010)&valuecodes[Region]=top(5,2)&valuecodes[Kon]=1,2")
  q <- pxr_url_to_query(u)$query
  expect_identical(q$Tid, "range(2000,2010)")
  expect_identical(q$Region, "top(5,2)")
  expect_identical(q$Kon, c("1", "2"))
})