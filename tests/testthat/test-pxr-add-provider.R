hbg_url <- "https://statistik.helsingborg.se/PxWeb/api/v1/sv/Helsingborgs stads statistikdatabas/"

test_that("pxr_add_provider adds a provider that the functions resolve", {
  old <- options(pxweb2r.providers = NULL)
  on.exit(options(old), add = TRUE)
  local_mocked_bindings(.pxweb1_latest_url = function(url) url, .package = "pxweb2rgui")

  p <- pxr_add_provider("helsingborg", hbg_url, name = "Helsingborgs stad",
                        default_lang = "sv", languages = "sv")
  expect_s3_class(p, "data.frame")
  expect_named(p, c("id", "name", "api_url", "default_lang", "languages", "tables_url"),
               ignore.order = TRUE)
  rad <- p[p$id == "helsingborg", ]
  expect_identical(nrow(rad), 1L)
  expect_identical(rad$name, "Helsingborgs stad")
  expect_identical(rad$tables_url, hbg_url)
  expect_identical(rad$languages, "sv")
  expect_true("scb" %in% p$id)

  # upper case works too, as for the built-in providers
  expect_identical(pxweb2rgui:::.pxweb2_normalise_base_url("Helsingborg"), hbg_url)
})

test_that("pxr_add_provider returns invisibly, and the name defaults to the id", {
  old <- options(pxweb2r.providers = NULL)
  on.exit(options(old), add = TRUE)
  expect_invisible(p <- pxr_add_provider("minorg", "https://example.org/api/v2/tables/"))
  expect_identical(p$name[p$id == "minorg"], "minorg")
  expect_identical(p$api_url[p$id == "minorg"], "https://example.org/api/v2/")
  expect_identical(p$tables_url[p$id == "minorg"], "https://example.org/api/v2/tables/")
})

test_that("pxr_add_provider replaces a provider with the same id, also a built-in one", {
  old <- options(pxweb2r.providers = NULL)
  on.exit(options(old), add = TRUE)
  pxr_add_provider("minorg", "https://a.example/api/v2/")
  pxr_add_provider("MINORG", "https://b.example/api/v2/")
  p <- pxr_add_provider("scb", "https://c.example/api/v2/")
  expect_identical(sum(tolower(p$id) == "minorg"), 1L)
  expect_identical(p$api_url[tolower(p$id) == "minorg"], "https://b.example/api/v2/")
  expect_identical(sum(p$id == "scb"), 1L)
  expect_identical(p$api_url[p$id == "scb"], "https://c.example/api/v2/")
  # the other added provider is kept
  expect_true("MINORG" %in% p$id)
})

test_that("pxr_add_provider checks id and api_url", {
  old <- options(pxweb2r.providers = NULL)
  on.exit(options(old), add = TRUE)
  expect_error(pxr_add_provider("a/b", "https://example.org/api/v2/"), "short name")
  expect_error(pxr_add_provider("a:b", "https://example.org/api/v2/"), "short name")
  expect_error(pxr_add_provider(c("a", "b"), "https://example.org/api/v2/"), "short name")
  expect_error(pxr_add_provider(NA_character_, "https://example.org/api/v2/"), "short name")
  expect_error(pxr_add_provider("", "https://example.org/api/v2/"), "short name")
  expect_error(pxr_add_provider("minorg", "example.org/api/v2/"), "api_url")
  expect_error(pxr_add_provider("minorg", NA_character_), "api_url")
  expect_error(pxr_add_provider("minorg"), "api_url")
  # nothing was stored by the failed calls
  expect_null(getOption("pxweb2r.providers"))
})

test_that("a provider set in .Rprofile with options() works, and pxr_add_provider adds to it", {
  # what the help page tells the user to put in .Rprofile
  old <- options(pxweb2r.providers = data.frame(
    id = "helsingborg",
    name = "Helsingborgs stad",
    api_url = hbg_url,
    default_lang = "sv",
    languages = "sv"
  ))
  on.exit(options(old), add = TRUE)
  local_mocked_bindings(.pxweb1_latest_url = function(url) url, .package = "pxweb2rgui")

  expect_identical(pxweb2rgui:::.pxweb2_normalise_base_url("helsingborg"), hbg_url)
  p <- pxr_add_provider("minorg", "https://example.org/api/v2/")
  expect_true(all(c("helsingborg", "minorg") %in% p$id))

  # only id and api_url are needed
  options(pxweb2r.providers = data.frame(id = "helsingborg", api_url = hbg_url))
  p <- pxweb2rgui:::pxweb2_providers()
  expect_identical(p$name[p$id == "helsingborg"], "helsingborg")
})

test_that("the address of PxWeb's web interface is turned into the API address", {
  f <- pxweb2rgui:::.pxweb_api_url_from_web
  # as copied from the browser, with %20
  expect_identical(
    f("https://statistik.helsingborg.se/PxWeb/pxweb/sv/Helsingborgs%20stads%20statistikdatabas/"),
    hbg_url)
  # without the trailing slash and with a query string
  expect_identical(
    f("https://statistik.helsingborg.se/PxWeb/pxweb/sv/Helsingborgs%20stads%20statistikdatabas?rxid=x"),
    hbg_url)
  # "PXWEB" in capitals
  expect_identical(
    f("https://statistik.helsingborg.se/PxWeb/PXWEB/sv/Helsingborgs%20stads%20statistikdatabas/"),
    hbg_url)
  # a folder or a table in the web interface: only the database is kept
  expect_identical(
    f(paste0("https://statistik.helsingborg.se/PxWeb/pxweb/sv/Helsingborgs%20stads%20statistikdatabas/",
             "Helsingborgs%20stads%20statistikdatabas__Befolkning/BE08.px/")),
    hbg_url)
  # a site without "PxWeb" before "pxweb", another language, non-ASCII letters
  expect_identical(f("https://example.org/pxweb/en/Databas%20%C3%A5%C3%A4%C3%B6/"),
                   "https://example.org/api/v1/en/Databas åäö/")
  expect_identical(Encoding(f("https://example.org/pxweb/en/Databas%20%C3%A5%C3%A4%C3%B6/")), "UTF-8")

  # API addresses and other sites are left alone
  expect_null(f(hbg_url))
  expect_null(f("https://statistik.helsingborg.se/PxWeb/api/v1/sv/"))
  expect_null(f("https://statistikdatabasen.scb.se/api/v2/tables/"))
  expect_null(f("https://data.ssb.no/api/pxwebapi/v2/"))
  expect_null(f("https://pxweb.skogsstyrelsen.se/api/v1/sv/Skogsstyrelsens statistikdatabas/"))
  expect_null(f("https://example.org/pxwebb/sv/db/"))

  # the web interface without a database
  expect_error(f("https://statistik.helsingborg.se/PxWeb/pxweb/sv/"), "must include the database")
  expect_error(f("https://statistik.helsingborg.se/PxWeb/pxweb/sv"), "must include the database")
})

test_that("pxr_add_provider accepts the address of the web interface, with a message", {
  old <- options(pxweb2r.providers = NULL)
  on.exit(options(old), add = TRUE)
  local_mocked_bindings(.pxweb1_latest_url = function(url) url, .package = "pxweb2rgui")
  web <- "https://statistik.helsingborg.se/PxWeb/pxweb/sv/Helsingborgs%20stads%20statistikdatabas/"
  expect_message(p <- pxr_add_provider("helsingborg", web), "web interface")
  expect_identical(p$tables_url[p$id == "helsingborg"], hbg_url)
  expect_identical(getOption("pxweb2r.providers")$api_url, hbg_url)
  expect_identical(pxweb2rgui:::.pxweb2_normalise_base_url("helsingborg"), hbg_url)
  # an API address gives no message
  expect_no_message(pxr_add_provider("helsingborg", hbg_url))
})

test_that("the interface lists an added provider", {
  old <- options(pxweb2r.providers = NULL)
  on.exit(options(old), add = TRUE)
  pxr_add_provider("helsingborg", hbg_url, name = "Helsingborgs stad")
  expect_true("helsingborg" %in% unlist(pxweb2rgui:::px_provider_choices()))
})

test_that("an added API v1 provider works against Helsingborg's database (needs network)", {
  skip_on_cran()
  skip_if_offline("statistik.helsingborg.se")
  old <- options(pxweb2r.providers = NULL)
  on.exit(options(old), add = TRUE)
  pxweb2_clear_cache()
  on.exit(pxweb2_clear_cache(), add = TRUE)

  pxr_add_provider("helsingborg", hbg_url, name = "Helsingborgs stad")

  tabeller <- pxr_search_tabs("helsingborg", search_str = "befolkning")
  expect_s3_class(tabeller, "data.frame")
  expect_gt(nrow(tabeller), 0)
  expect_true(all(grepl("\\.px$", tabeller$tabellid)))

  tab <- tabeller$tabellid[1]
  expect_true(pxr_table_exists("helsingborg", tab)[[1]])

  vars <- pxr_get_variables("helsingborg", tab)
  expect_gt(nrow(vars), 0)

  # one value of every variable: a small, quick call
  forsta <- lapply(vars$code, function(v) pxr_get_codes("helsingborg", tab, v)[1])
  names(forsta) <- vars$code
  data <- pxr_pxweb2_get_data(tab, query = forsta, base_url = "helsingborg")
  expect_s3_class(data, "data.frame")
  expect_identical(nrow(data), 1L)
})

test_that("a provider added with the web interface's address works against Helsingborg (needs network)", {
  skip_on_cran()
  skip_if_offline("statistik.helsingborg.se")
  old <- options(pxweb2r.providers = NULL)
  on.exit(options(old), add = TRUE)
  pxweb2_clear_cache()
  on.exit(pxweb2_clear_cache(), add = TRUE)

  # the address as it is shown in the browser
  expect_message(pxr_add_provider(
    "helsingborg",
    "https://statistik.helsingborg.se/PxWeb/pxweb/sv/Helsingborgs%20stads%20statistikdatabas/"),
    "web interface")
  tabeller <- pxr_search_tabs("helsingborg", search_str = "befolkning")
  expect_gt(nrow(tabeller), 0)
  expect_true(pxr_table_exists("helsingborg", tabeller$tabellid[1])[[1]])
})
