# Some tables list the periods with the latest first (Gothenburg's monthly
# population, 30_Manadsfolkm_MO21.px, has the years 2026 to 2013). "9999" must
# still be the latest period and bottom(n) the earliest, as in tables in
# ascending order. Found 2026-12-09: "9999" gave 2013.

desc_valid <- list(
  Omrade = data.frame(code = c("A", "B"), label = c("A", "B"), stringsAsFactors = FALSE),
  Ar = data.frame(code = c("2026", "2025", "2024", "2023"),
                  label = c("2026", "2025", "2024", "2023"), stringsAsFactors = FALSE)
)
desc_vars <- data.frame(code = c("Omrade", "Ar"), role = c("other", "time"),
                        stringsAsFactors = FALSE)
desc_body <- function(ar) {
  list(selection = list(
    list(variableCode = "Omrade", valueCodes = list("A")),
    list(variableCode = "Ar", valueCodes = as.list(ar))
  ))
}
latest <- function(valid, ar = "9999") {
  q <- pxweb2rgui:::.pxweb2_resolve_latest_period(desc_body(ar), desc_vars, valid)
  unlist(q$selection[[2]]$valueCodes)
}

test_that('"9999" is the latest period also when the years are in descending order', {
  expect_identical(latest(desc_valid), "2026")
  expect_identical(latest(desc_valid, c("2023", "9999")), c("2023", "2026"))
})

test_that('"9999" is still the last period when the years are in ascending order', {
  asc <- desc_valid
  asc$Ar <- asc$Ar[4:1, ]
  expect_identical(latest(asc), "2026")
})

test_that('"9999" uses the labels when the codes are running numbers', {
  run_desc <- desc_valid
  run_desc$Ar$code <- c("3", "2", "1", "0")
  expect_identical(latest(run_desc), "3")
  run_asc <- desc_valid
  run_asc$Ar <- data.frame(code = c("0", "1", "2", "3"), label = c("2023", "2024", "2025", "2026"),
                           stringsAsFactors = FALSE)
  expect_identical(latest(run_asc), "3")
})

test_that("bottom(n) in the time variable is the earliest periods in descending order", {
  b <- pxweb2rgui:::.pxweb1_post_body(desc_body("bottom(2)"), desc_valid, time_vars = "Ar")
  expect_identical(b$query[[2]]$selection, list(filter = "item", values = list("2023", "2024")))
  d <- pxweb2rgui:::.dst_post_body(desc_body("top(2)"), "T", "da", desc_valid, time_vars = "Ar")
  expect_identical(unlist(d$variables[[2]]$values), c("2025", "2026"))
})

test_that("API v1: top(n) in the time variable is the latest periods as codes", {
  # found 2026-12-10: the server's own "top" filter gave the first periods at
  # IRENA, which does not mark Year as time (the package finds it by its name)
  b <- pxweb2rgui:::.pxweb1_post_body(desc_body("top(2)"), desc_valid, time_vars = "Ar")
  expect_identical(b$query[[2]]$selection, list(filter = "item", values = list("2025", "2026")))
  run_asc <- desc_valid
  run_asc$Ar <- data.frame(code = c("0", "1", "2", "3"), label = c("2023", "2024", "2025", "2026"),
                           stringsAsFactors = FALSE)
  b <- pxweb2rgui:::.pxweb1_post_body(desc_body("top(2)"), run_asc, time_vars = "Ar")
  expect_identical(b$query[[2]]$selection, list(filter = "item", values = list("2", "3")))
})

test_that("the order of other variables is kept", {
  b <- pxweb2rgui:::.pxweb1_post_body(
    list(selection = list(list(variableCode = "Omrade", valueCodes = list("bottom(1)")))),
    desc_valid, time_vars = "Ar")
  expect_identical(b$query[[1]]$selection$values, list("B"))
})

test_that("Gothenburg: \"9999\" gives the latest year", {
  skip_on_cran()
  skip_if_offline("statistikdatabas.goteborg.se")
  tab <- "Mellanomr\u00e5den 2021-/Befolkning/Folkm\u00e4ngd/Folkm\u00e4ngd m\u00e5nadsvis/30_Manadsfolkm_MO21.px"
  ar <- pxr_get_codes("goteborg", tab, "\u00c5r")
  skip_if(length(ar) < 2 || ar[1] < ar[length(ar)], "the years are no longer in descending order")
  d <- suppressMessages(pxr_pxweb2_get_data(tab, base_url = "goteborg", query = stats::setNames(
    list(pxr_get_codes("goteborg", tab, "Omr\u00e5de")[1], pxr_get_codes("goteborg", tab, "\u00c5lder")[1],
         pxr_get_codes("goteborg", tab, "K\u00f6n")[1], "9999", pxr_get_codes("goteborg", tab, "M\u00e5nad")[1]),
    c("Omr\u00e5de", "\u00c5lder", "K\u00f6n", "\u00c5r", "M\u00e5nad"))))
  expect_identical(unique(d[["\u00c5r"]]), max(ar))
})

# from(), to() and range() in the time variable follow time, not the table's
# order: from(2024) is 2024 and later also when the latest year comes first.
# Found 2026-12-09: from(2020) gave 2020 and the years before.
spans <- function(ar, valid = desc_valid, time_vars = "Ar") {
  q <- pxweb2rgui:::.pxweb2_resolve_api_wildcards(desc_body(ar), valid, time_vars = time_vars)
  sort(unlist(q$selection[[2]]$valueCodes))
}

test_that("from() and to() in the time variable follow time in descending order", {
  expect_identical(spans("from(2024)"), c("2024", "2025", "2026"))
  expect_identical(spans("to(2024)"), c("2023", "2024"))
  expect_identical(spans("range(2024, 2025)"), c("2024", "2025"))
  expect_identical(spans("range(2025, 2024)"), c("2024", "2025"))
})

test_that("from() and to() in the time variable with running numbers in descending order", {
  run_desc <- desc_valid
  run_desc$Ar$code <- c("3", "2", "1", "0")
  expect_identical(spans("from(2024)", run_desc), c("1", "2", "3"))
  expect_identical(spans("to(2024)", run_desc), c("0", "1"))
})

test_that("from() and to() in ascending order are as before", {
  asc <- desc_valid
  asc$Ar <- asc$Ar[4:1, ]
  expect_identical(spans("from(2024)", asc), c("2024", "2025", "2026"))
  expect_identical(spans("to(2024)", asc), c("2023", "2024"))
})

test_that("from() and to() in a variable that is not time keep the table's order", {
  # without a time role the order is the table's, as documented
  expect_identical(spans("from(2024)", time_vars = character()), c("2023", "2024"))
})

test_that("Gothenburg: from(2020) gives 2020 and later", {
  skip_on_cran()
  skip_if_offline("statistikdatabas.goteborg.se")
  tab <- "Mellanomr\u00e5den 2021-/Befolkning/Folkm\u00e4ngd/Folkm\u00e4ngd m\u00e5nadsvis/30_Manadsfolkm_MO21.px"
  ar <- pxr_get_codes("goteborg", tab, "\u00c5r")
  skip_if(length(ar) < 2 || ar[1] < ar[length(ar)], "the years are no longer in descending order")
  d <- suppressMessages(pxr_pxweb2_get_data(tab, base_url = "goteborg", query = stats::setNames(
    list(pxr_get_codes("goteborg", tab, "Omr\u00e5de")[1], pxr_get_codes("goteborg", tab, "\u00c5lder")[1],
         pxr_get_codes("goteborg", tab, "K\u00f6n")[1], "from(2020)", pxr_get_codes("goteborg", tab, "M\u00e5nad")[1]),
    c("Omr\u00e5de", "\u00c5lder", "K\u00f6n", "\u00c5r", "M\u00e5nad"))))
  expect_identical(sort(unique(as.character(d[["\u00c5r"]]))), sort(ar[ar >= "2020"]))
})
