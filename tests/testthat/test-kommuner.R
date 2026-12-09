kommuner <- c(
  helsingborg = "https://statistik.helsingborg.se/PxWeb/api/v1/sv/Helsingborgs stads statistikdatabas/",
  norrkoping_arbetsmarknad = "https://statistik.norrkoping.se/PXWeb/api/v1/sv/Arbetsmarknad/",
  norrkoping_befolkning = "https://statistik.norrkoping.se/PXWeb/api/v1/sv/Befolkning/",
  norrkoping_bilinnehav = "https://statistik.norrkoping.se/PXWeb/api/v1/sv/Bilinnehav/",
  norrkoping_boende = "https://statistik.norrkoping.se/PXWeb/api/v1/sv/Hush\u00e5llens boende och bost\u00e4der/",
  norrkoping_flyttningar = "https://statistik.norrkoping.se/PXWeb/api/v1/sv/Flyttningar/",
  norrkoping_folkhalsa = "https://statistik.norrkoping.se/PXWeb/api/v1/sv/Folkh\u00e4lsa/",
  norrkoping_inkomster = "https://statistik.norrkoping.se/PXWeb/api/v1/sv/Inkomster/",
  norrkoping_skola = "https://statistik.norrkoping.se/PXWeb/api/v1/sv/Skolstatistik/",
  norrkoping_utbildning = "https://statistik.norrkoping.se/PXWeb/api/v1/sv/Utbildningsniv\u00e5/",
  orebro = "https://statistik.orebro.se/api/v1/sv/\u00d6rebro kommuns statistikdatabas/"
)

test_that("the Swedish municipalities are built-in API v1 providers in Swedish", {
  pxweb2_clear_cache()
  on.exit(pxweb2_clear_cache())
  local_mocked_bindings(
    .pxweb2_GET = function(url, ...) structure(list(url = url, status_code = 404L), class = "response"),
    .package = "pxweb2rgui"
  )
  old <- options(pxweb2r.providers = NULL)
  on.exit(options(old), add = TRUE)
  p <- pxweb2_providers()
  expect_true(all(names(kommuner) %in% p$id))
  expect_identical(anyDuplicated(p$id), 0L)
  expect_identical(anyDuplicated(p$tables_url), 0L)
  # municipalities whose databases could not all be read are left out
  expect_false(any(grepl("^(linkoping|karlstad|uppsala|goteborg)", p$id)))
  k <- p[match(names(kommuner), p$id), ]
  expect_identical(unname(k$tables_url), unname(kommuner))
  expect_true(all(vapply(k$tables_url, .pxweb1_is_url, TRUE)))
  expect_true(all(k$default_lang == "sv"))
  expect_true(all(k$languages == "sv"))
  for (id in names(kommuner)) {
    expect_identical(pxweb2_base_url(id), kommuner[[id]])
    expect_identical(pxweb2_base_url(toupper(id)), kommuner[[id]])
  }
  expect_true(all(startsWith(k$name[startsWith(k$id, "norrkoping")], "Norrk\u00f6pings kommun: ")))
  expect_identical(k$name[k$id == "orebro"], "\u00d6rebro kommun")
  # the choices in the app include them
  expect_true(all(names(kommuner) %in% pxweb2rgui:::px_provider_choices()))
  # a provider added by the user still replaces a built-in one with the same id
  pxr_add_provider("orebro", "https://x.example/api/v1/sv/db/")
  expect_identical(pxweb2_base_url("orebro"), "https://x.example/api/v1/sv/db/")
})

test_that("data can be fetched from municipal databases with difficult names", {
  skip_on_cran()
  skip_if_offline("statistik.orebro.se")
  pxweb2_clear_cache()
  on.exit(pxweb2_clear_cache())
  # "Hushållens boende och bostäder" (spaces, å, ä), "Folkhälsa" (ä), "Örebro kommuns ..." (Ö)
  for (id in c("norrkoping_boende", "norrkoping_folkhalsa", "orebro")) {
    tabs <- suppressMessages(pxr_get_all_tabs(id))
    expect_gt(nrow(tabs), 0)
    tab <- tabs$tabellid[1]
    vars <- pxr_get_variables(id, tab)
    q <- stats::setNames(as.list(rep("top(1)", nrow(vars))), vars$code)
    d <- suppressMessages(pxr_pxweb2_get_data(tab, query = q, base_url = id))
    expect_s3_class(d, "data.frame")
    expect_identical(nrow(d), 1L, info = id)
  }
})
