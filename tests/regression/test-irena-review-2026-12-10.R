# Regression tests from vgr-controll 2026-12-10 (new provider "irena").
# Run against a package folder (default: the package this file is in):
#   Sys.setenv(PXWEB2RGUI_PKG = "<path>")  # e.g. the before-copy
#   testthat::test_file("tests/regression/test-irena-review-2026-12-10.R")
# Not part of R CMD check (tests/regression is in .Rbuildignore).

pkg <- Sys.getenv("PXWEB2RGUI_PKG", normalizePath(testthat::test_path("..", "..")))
suppressMessages(pkgload::load_all(pkg, quiet = TRUE, export_all = TRUE))

test_that("laddningstider.Rmd names every provider that reads its folders, irena included", {
  rmd <- readLines(file.path(pkg, "vignettes", "laddningstider.Rmd"), encoding = "UTF-8")
  start <- grep("^## Vad paketet g", rmd)
  end <- grep("^Webbplatser utan s", rmd)
  expect_length(start, 1)
  expect_length(end, 1)
  section <- paste(rmd[start:end], collapse = "\n")
  ids <- pxweb2rgui:::.pxweb1_folder_providers()
  expect_true("irena" %in% ids)
  for (id in ids) {
    expect_true(grepl(paste0('`"', id, '"`'), section, fixed = TRUE), info = id)
  }
  # and the table of database configurations has a row for irena
  expect_true(any(grepl('^\\| `"irena"`', rmd)))
})

test_that("API v1: top(n) in the time variable is sent as the latest codes, not the server's filter", {
  valid <- list(Year = data.frame(code = as.character(0:3), label = as.character(2021:2024),
                                  stringsAsFactors = FALSE))
  body <- list(selection = list(list(variableCode = "Year", valueCodes = list("top(2)"))))
  b <- pxweb2rgui:::.pxweb1_post_body(body, valid, time_vars = "Year")
  expect_identical(b$query[[1]]$selection, list(filter = "item", values = list("2", "3")))
})

test_that("IRENA: Year = top(2) gives the two latest years (needs network)", {
  testthat::skip_if_offline("pxweb.irena.org")
  tab <- "Finance/PUBFIN_2026_H2_PX.px"
  years <- pxr_get_labels("https://pxweb.irena.org/api/v1/en/IRENASTAT/", tab, "Year")
  d <- suppressMessages(pxr_pxweb2_get_data(
    tab, query = list(`Country/area` = "AFG", Technology = "0", Year = "top(2)"),
    base_url = "https://pxweb.irena.org/api/v1/en/IRENASTAT/"))
  expect_identical(sort(as.character(d$Year)), utils::tail(sort(years), 2))
})

test_that("irena is at the top level of the interface's provider list, not under Kommuner", {
  ch <- pxweb2rgui:::px_provider_choices()
  top_level <- unlist(ch[!vapply(ch, is.list, TRUE)])
  expect_true("irena" %in% top_level)
  expect_false("irena" %in% unlist(ch$Kommuner))
})
