# What the help page of pxr_pxweb2_get_data() says under "Selecting values"

wc_valid <- list(Region = data.frame(
  code = c("14", "1401", "1480", "1481", "0180", "1080", "1280"),
  label = c("Västra Götalands län", "Härryda", "Göteborg", "Mölndal", "Stockholm",
            "Karlskrona", "Malmö"),
  type = "Variable", stringsAsFactors = FALSE))

wc_resolve <- function(vals, allow = TRUE) {
  q <- list(selection = list(list(variableCode = "Region", valueCodes = as.list(vals))))
  out <- pxweb2rgui:::.pxweb2_resolve_api_wildcards(q, wc_valid, allow_api_wildcards = allow)
  unlist(out$selection[[1]]$valueCodes, use.names = FALSE)
}

wc_sanitize <- function(vals, on = "stop") {
  q <- list(selection = list(list(variableCode = "Region", valueCodes = as.list(vals))))
  out <- pxweb2rgui:::.pxweb2_sanitize_query_values(q, wc_valid, on_all_values_invalid = on,
                                                     warn = FALSE)
  unlist(out$selection[[1]]$valueCodes, use.names = FALSE)
}

test_that("* is any number of characters and ? exactly one, matched against the whole code", {
  expect_identical(wc_resolve("14??"), c("1401", "1480", "1481"))
  expect_identical(wc_resolve("14*"), c("14", "1401", "1480", "1481"))
  expect_identical(wc_resolve("?480"), "1480")
  expect_identical(wc_resolve("1?80"), c("1480", "1080", "1280"))
  # anchored: "80" alone does not match codes that end with 80
  expect_identical(wc_resolve("8*"), "8*")
})

test_that("patterns can be mixed with codes, and duplicates are dropped", {
  expect_identical(wc_resolve(c("14*", "0180", "1480")), c("14", "1401", "1480", "1481", "0180"))
})

test_that("patterns match codes only, not labels", {
  expect_identical(wc_resolve("Göte*"), "Göte*")
  expect_error(wc_sanitize(wc_resolve("Göte*")), "Invalid values")
})

test_that("a pattern without hits is an invalid value for on_all_values_invalid", {
  expect_identical(wc_resolve("99*"), "99*")
  expect_error(wc_sanitize(wc_resolve("99*")), "Invalid values")
  expect_identical(wc_sanitize(wc_resolve("99*"), on = "*"), "*")
  expect_null(wc_sanitize(wc_resolve("99*"), on = "null"))
})

test_that("from(), to() and range() take codes or labels, in the table's order", {
  expect_identical(wc_resolve("from(1481)"), c("1481", "0180", "1080", "1280"))
  expect_identical(wc_resolve("to(1401)"), c("14", "1401"))
  expect_identical(wc_resolve("range(Göteborg, Mölndal)"), c("1480", "1481"))
})

test_that("allow_api_wildcards = FALSE leaves patterns and from()/to()/range() as values", {
  expect_identical(wc_resolve("14*", allow = FALSE), "14*")
  expect_identical(wc_resolve("from(1481)", allow = FALSE), "from(1481)")
  expect_error(wc_sanitize(wc_resolve("14*", allow = FALSE)), "Invalid values")
  expect_error(wc_sanitize(wc_resolve("from(1481)", allow = FALSE)), "Invalid values")
})

test_that("'*' alone, top(n) and bottom(n) work also with allow_api_wildcards = FALSE", {
  for (v in c("*", "top(2)", "bottom(3)")) {
    expect_identical(wc_resolve(v, allow = FALSE), v)
    expect_identical(wc_resolve(v, allow = TRUE), v)
    expect_identical(wc_sanitize(v), v)
  }
})
