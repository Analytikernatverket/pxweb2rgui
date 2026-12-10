# Statistics providers (sites) that publish data through PxWeb API v1 or v2,
# and language handling.
#
# Every function that talks to the API takes `base_url` (the tables endpoint,
# e.g. "https://statistikdatabasen.scb.se/api/v2/tables/") and `lang`.
# `base_url` may also be given as a provider id ("scb", "ssb") or as the API
# root ("https://data.ssb.no/api/pxwebapi/v2"); it is normalised to the tables
# endpoint. `lang = NULL` means getOption("pxweb2r.lang") or, failing that,
# the provider's default language read from the API's /config.
#
# A URL with /v1/ (or /v0/) in it is PxWeb API v1, see pxweb1.R. Its base_url
# has no tables endpoint: it is the language and database level,
# e.g. "https://statistik.konj.se/PxWeb/api/v1/sv/KonjBar/". A provider that also
# has API v2 is always used through v2, see .pxweb1_latest_url().
#
# Statistics Denmark ("dst") has an API of its own, see dst.R.

.pxweb2_builtin_providers <- function() {
  out <- data.frame(
    id = c("scb", "ssb", "statfin", "fohm", "sjv", "tillvaxtanalys", "konj", "skolverket",
           "vgr_arbetsmarknad", "vgr_demografi", "vgr_folkhalsa", "vgr_gransregional", "vgr_personal",
           "dst", "nordicstats", "csn", "energimyndigheten", "mcf", "skogsstyrelsen", "skogsstyrelsen_d",
           "slu_skog"),
    name = c("Statistiska centralbyr\u00e5n (SCB), Sverige",
             "Statistisk sentralbyr\u00e5 (SSB), Norge",
             "Statistikcentralen (StatFin), Finland",
             "Folkh\u00e4lsomyndigheten, Sverige",
             "Jordbruksverket, Sverige",
             "Tillv\u00e4xtanalys, Sverige",
             "Konjunkturinstitutet, Sverige",
             "Skolverket, Sverige",
             # one provider per database, as for the other sites with API v1
             "V\u00e4stra G\u00f6talandsregionen: Arbetsmarknad och n\u00e4ringsliv",
             "V\u00e4stra G\u00f6talandsregionen: Demografi",
             "V\u00e4stra G\u00f6talandsregionen: Folkh\u00e4lsoenk\u00e4ten",
             "V\u00e4stra G\u00f6talandsregionen: Gr\u00e4nsregional statistik Norge-Sverige",
             "V\u00e4stra G\u00f6talandsregionen: Personalstatistik",
             "Danmarks Statistik, Danmark",
             "Nordic Statistics (Nordregio), Norden",
             "Centrala studiestödsnämnden (CSN), Sverige",
             "Energimyndigheten, Sverige",
             "Myndigheten för civilt försvar (MCF, tidigare MSB), Sverige",
             "Skogsstyrelsen, Sverige",
             "Skogsstyrelsen: statistikdatabas D (bland annat utrikeshandel), Sverige",
             "SLU Riksskogstaxeringen, Sverige"),
    api_url = c("https://statistikdatabasen.scb.se/api/v2/",
                "https://data.ssb.no/api/pxwebapi/v2/",
                "https://pxdata.stat.fi/PXWeb/api/v1/sv/StatFin/",
                "https://fohm-app.folkhalsomyndigheten.se/Folkhalsodata/api/v1/sv/A_Folkhalsodata/",
                "https://statistik.sjv.se/PXWeb/api/v1/sv/Jordbruksverkets statistikdatabas/",
                "https://statistik.tillvaxtanalys.se/PxWeb/api/v1/sv/Tillv\u00e4xtanalys statistikdatabas/",
                "https://statistik.konj.se/PxWeb/api/v1/sv/KonjBar/",
                "https://statistikdatabasen.skolverket.se/PxWeb/api/v1/sv/Skolverkets_statistikdatabas/",
                "https://pxweb2022.vgregion.se/Pxwebb/api/v1/sv/Arbetsmarknad och N\u00e4ringsliv/",
                "https://pxweb2022.vgregion.se/Pxwebb/api/v1/sv/Demografi/",
                "https://pxweb2022.vgregion.se/Pxwebb/api/v1/sv/Folkh\u00e4lsoenk\u00e4ten (H\u00e4lsa p\u00e5 lika villkor)/",
                "https://pxweb2022.vgregion.se/Pxwebb/api/v1/sv/Gr\u00e4nsregional statistik Norge-Sverige/",
                "https://pxweb2022.vgregion.se/Pxwebb/api/v1/sv/Personalstatistik V\u00e4stra G\u00f6talandsregionen/",
                .dst_base_url,
                "https://pxweb.nordicstatistics.org/api/v1/en/Nordic Statistics/",
                "https://statistik.csn.se/PXWeb/api/v1/sv/CSNstat/",
                "https://pxexternal.energimyndigheten.se/api/v1/sv/Energimyndighetens_statistikdatabas/",
                "https://statistik.mcf.se/PxWeb/api/v1/sv/PxData/",
                "https://pxweb.skogsstyrelsen.se/api/v1/sv/Skogsstyrelsens statistikdatabas/",
                "https://pxweb.skogsstyrelsen.se/api/v1/sv/Skogsstyrelsens statistikdatabas D/",
                "https://skogsstatistik.slu.se/api/v1/sv/OffStat/"),
    default_lang = c("sv", "no", "sv", "sv", "sv", "sv", "sv", "sv", rep("sv", 5), "da", "en", rep("sv", 6)),
    languages = c("sv,en", "no,en", "fi,sv,en", "sv,en", "sv", "sv", "sv,en", "sv", rep("sv", 5), "da,en", "en",
                  "sv", rep("sv,en", 5)),
    stringsAsFactors = FALSE
  )
  # added 2026-12-09; every table could be fetched, in Swedish only
  out <- rbind(out, data.frame(
    id = c("kulturanalys", "lansstyrelsen"),
    name = c("Myndigheten f\u00f6r kulturanalys, Sverige",
             "L\u00e4nsstyrelserna: Milj\u00f6tillst\u00e5ndet i skogslandskapet, Sverige"),
    api_url = c("https://statistik.kulturanalys.se/api/v1/sv/Statistikdatabas/",
                "https://pxweb.lansstyrelsen.se/api/v1/sv/Miljotillstandet_i_skogslandskapet/"),
    default_lang = "sv", languages = "sv", stringsAsFactors = FALSE
  ))
  # added 2026-12-09; every table could be fetched, in Swedish and English
  out <- rbind(out, data.frame(
    id = "konj_prognos", name = "Konjunkturinstitutet: Senaste prognosen, Sverige",
    api_url = "https://prognos.konj.se/PxWeb/api/v1/sv/SenastePrognosen/",
    default_lang = "sv", languages = "sv,en", stringsAsFactors = FALSE
  ))
  # added 2026-12-10. The site's second database, RE-STAT, answers 404 and is not
  # in the web interface. The API also answers in fr and es, but with the same
  # English texts, so only en is listed. Nordic Health & Welfare Statistics
  # (pxweb.nhwstat.org) is not here: its API answers 400 at every address.
  out <- rbind(out, data.frame(
    id = "irena", name = "International Renewable Energy Agency (IRENA), v\u00e4rlden",
    api_url = "https://pxweb.irena.org/api/v1/en/IRENASTAT/",
    default_lang = "en", languages = "en", stringsAsFactors = FALSE
  ))
  rbind(out, .pxweb2_municipal_providers())
}

# Swedish municipalities with PxWeb API v1, one provider per database, all in
# Swedish only. Every table of every database here could be fetched (checked
# 2026-12-09; Gothenburg, Karlstad and Linkoping with the table list read from
# the folders, see .pxweb1_folder_providers()). Not included: Uppsala (the API
# answers 400) and the third database of Gothenburg, on vulnerable areas, which
# answers 400.
.pxweb2_municipal_providers <- function() {
  site <- function(prefix, root, dbs) {
    data.frame(id = names(dbs), name = paste0(prefix, vapply(dbs, `[`, "", 2)),
               api_url = paste0(root, vapply(dbs, `[`, "", 1), "/"),
               default_lang = "sv", languages = "sv",
               stringsAsFactors = FALSE, row.names = NULL)
  }
  rbind(
    site("G\u00f6teborgs Stad: ", "https://statistikdatabas.goteborg.se/api/v1/sv/", list(
      goteborg = c("1. G\u00f6teborg och dess delomr\u00e5den", "G\u00f6teborg och dess delomr\u00e5den"),
      goteborg_socioekonomi = c("2. Socioekonomisk omr\u00e5desindelning",
                                "Socioekonomisk omr\u00e5desindelning"))),
    site("Helsingborgs stad", "https://statistik.helsingborg.se/PxWeb/api/v1/sv/", list(
      helsingborg = c("Helsingborgs stads statistikdatabas", ""))),
    site("Karlstads kommun", "https://pxweb2.karlstad.se/api/v1/sv/", list(
      karlstad = c("Karlstads_kommun", ""))),
    site("Link\u00f6pings kommun: ", "https://statistik.linkoping.se/PXWeb/api/v1/sv/", list(
      linkoping = c("Linkoping", "Hela kommunen"),
      linkoping_basomraden = c("Basomraden", "Basomr\u00e5den"),
      linkoping_delomraden = c("Delomraden", "Delomr\u00e5den"),
      linkoping_sureg14 = c("Sureg14", "Grupperade delomr\u00e5den"),
      linkoping_regso = c("RegSO", "Regionala statistikomr\u00e5den (RegSO)"),
      linkoping_geoutskott = c("GeoUtskott", "Geografiska utskott"),
      linkoping_suregsoc = c("SuregSoc", "Sociala ansvarsomr\u00e5den"),
      linkoping_samlad_planering = c("Samlad_planering", "Samlad planering i LA-Link\u00f6ping"),
      linkoping_skolkvalitet = c("Skolkvalitet", "Kvalitetsredovisning inom skolan"),
      linkoping_enkater = c("Enkater", "Generella enk\u00e4ter"),
      linkoping_ungdom = c("Om_mig", "Ungdomsunders\u00f6kningar"),
      linkoping_omvarld = c("Omvarld", "Omv\u00e4rld"))),
    site("Norrk\u00f6pings kommun: ", "https://statistik.norrkoping.se/PXWeb/api/v1/sv/", list(
      norrkoping_arbetsmarknad = c("Arbetsmarknad", "Arbetsmarknad"),
      norrkoping_befolkning = c("Befolkning", "Befolkning"),
      norrkoping_bilinnehav = c("Bilinnehav", "Bilinnehav"),
      norrkoping_boende = c("Hush\u00e5llens boende och bost\u00e4der", "Hush\u00e5llens boende och bost\u00e4der"),
      norrkoping_flyttningar = c("Flyttningar", "Flyttningar"),
      norrkoping_folkhalsa = c("Folkh\u00e4lsa", "Folkh\u00e4lsa"),
      norrkoping_inkomster = c("Inkomster", "Inkomster"),
      norrkoping_skola = c("Skolstatistik", "Skolstatistik"),
      norrkoping_utbildning = c("Utbildningsniv\u00e5", "Utbildningsniv\u00e5"))),
    site("\u00d6rebro kommun", "https://statistik.orebro.se/api/v1/sv/", list(
      orebro = c("\u00d6rebro kommuns statistikdatabas", "")))
  )
}

#' PxWeb API providers
#'
#' Lists the statistics providers (sites) the package knows of. Statistics
#' Sweden (SCB), Statistics Norway (SSB), Statistics Denmark (with an API of its
#' own) and sites with only API v1 are built
#' in; more can be added for
#' the session with `pxr_add_provider()` or permanently with
#' `options(pxweb2r.providers = data.frame(id =, name =, api_url =))`, e.g. in
#' `.Rprofile`. Any PxWeb API site can also be used directly by passing its
#' URL as `base_url`.
#'
#' @return A data frame with `id`, `name`, `api_url` (the API root),
#'   `tables_url` (what `base_url` should be), `default_lang` and `languages`
#'   (comma-separated, as known without asking the API; see
#'   `pxweb2_languages()` for the API's own list).
#' @noRd
pxweb2_providers <- function() {
  out <- .pxweb2_builtin_providers()
  extra <- getOption("pxweb2r.providers")
  if (!is.null(extra)) {
    extra <- as.data.frame(extra, stringsAsFactors = FALSE)
    if (!all(c("id", "api_url") %in% names(extra))) {
      stop("options(pxweb2r.providers) must have the columns id and api_url.", call. = FALSE)
    }
    for (nm in setdiff(names(out), names(extra))) extra[[nm]] <- NA_character_
    extra$name[is.na(extra$name)] <- extra$id[is.na(extra$name)]
    extra <- extra[, names(out)]
    out <- out[!tolower(out$id) %in% tolower(extra$id), , drop = FALSE]
    out <- rbind(out, extra)
  }
  out$api_url <- vapply(out$api_url, .pxweb2_api_root_from_url, "", USE.NAMES = FALSE)
  out$tables_url <- vapply(out$api_url, .pxweb2_tables_url_from_root, "", USE.NAMES = FALSE)
  rownames(out) <- NULL
  out
}

#' Add a statistics provider
#'
#' Adds a site with a PxWeb API (v1 or v2) that is not among the built-in
#' providers, so that its id can be used as `provider` in the `pxr_` functions,
#' as `base_url` in [pxr_pxweb2_get_data()] and in the list of providers in
#' [pxweb2_gui()]. The provider is kept for the rest of the R session.
#'
#' An id that is already taken is replaced, also when it is one of the built-in
#' providers such as `"scb"`. Ids are not case sensitive. The API is not
#' contacted when the provider is added, so an error in `api_url` shows the
#' first time the provider is used.
#'
#' An address in the web interface, `.../pxweb/<language>/<database>/...`, is
#' turned into `.../api/v1/<language>/<database>/`, which is where PxWeb puts
#' the API. Folders and tables after the database are dropped, so the
#' address of a table in the web interface works too. A site that has its
#' API somewhere else needs the API address.
#'
#' @section A permanent provider:
#' `pxr_add_provider()` stores the provider in
#' `options(pxweb2r.providers)`, which is emptied when R restarts. To have the
#' provider in every session, set the option in your `.Rprofile`, which R runs
#' at start-up. Open the file with `usethis::edit_r_profile()` or
#' `file.edit("~/.Rprofile")`, add the lines below and restart R. Every row is
#' a provider; only `id` and `api_url` are needed.
#'
#' ```
#' options(pxweb2r.providers = data.frame(
#'   id = "asub",
#'   name = "ASUB, Aland",
#'   api_url = "https://pxweb.asub.ax/PXWeb/api/v1/sv/Statistik/",
#'   default_lang = "sv",
#'   languages = "sv"
#' ))
#' ```
#'
#' To also make it the default provider, add
#' `options(pxweb2r.base_url = "asub")` for the functions and
#' `options(pxweb2rgui.provider = "asub")` for the interface. Providers
#' added with `pxr_add_provider()` later in a session are added to the ones in
#' `.Rprofile`.
#'
#' @param id Short name for the provider, e.g. `"asub"`, without `/` or
#'   `:`. Obligatorisk.
#' @param api_url Address of the API. For PxWeb API v2 the API root, e.g.
#'   `"https://example.org/api/v2/"` (the tables endpoint
#'   `".../api/v2/tables/"` is accepted too). For API v1 the language and
#'   database level, e.g.
#'   `"https://pxweb.asub.ax/PXWeb/api/v1/sv/Statistik/"`.
#'   The address of a database in PxWeb's web interface, as shown in the
#'   browser, is accepted too, e.g.
#'   `"https://pxweb.asub.ax/PXWeb/pxweb/sv/Statistik/"`:
#'   it is turned into the API v1 address, with a message. Obligatorisk.
#' @param name Name shown in the interface. Default is `id`.
#' @param default_lang Language code used when `lang` is not given, e.g.
#'   `"sv"`, if the API does not name a default language itself. For API v1
#'   the language in `api_url` is always the default. Default `NA`.
#' @param languages Language codes the provider offers, e.g. `c("sv", "en")`.
#'   API v2 lists its languages itself, and these are used only if it does not.
#'   API v1 has no such list, so these are the languages `lang` may be; with
#'   `NA` (default) any language code is accepted.
#'
#' @return All providers the package knows of, invisibly: a data frame with
#'   `id`, `name`, `api_url` (the API root), `tables_url` (the address the
#'   functions use), `default_lang` and `languages` (comma-separated).
#' @seealso [pxr_get_all_tabs()] to list the tables of the new provider.
#' @export
#' @example inst/examples/pxr_add_provider.R
pxr_add_provider <- function(id, api_url, name = id,
                             default_lang = NA_character_,
                             languages = NA_character_) {
  if (!is.character(id) || length(id) != 1 || is.na(id) || !nzchar(id) || grepl("[/:]", id)) {
    stop("id must be a short name without '/' or ':'.", call. = FALSE)
  }
  if (!is.character(api_url) || length(api_url) != 1 || is.na(api_url) ||
      !grepl("^https?://", trimws(api_url))) {
    stop("api_url must be the address of a PxWeb API, starting with http:// or https://.",
         call. = FALSE)
  }
  web <- .pxweb_api_url_from_web(api_url)
  if (!is.null(web)) {
    message("api_url is the address of the web interface. The API address is used: ", web)
    api_url <- web
  }
  languages <- as.character(languages)
  languages <- languages[!is.na(languages) & nzchar(languages)]
  row <- data.frame(id = id, name = name, api_url = api_url,
                    default_lang = as.character(default_lang)[1],
                    languages = if (length(languages) == 0) NA_character_ else
                      paste(languages, collapse = ","),
                    stringsAsFactors = FALSE)
  extra <- getOption("pxweb2r.providers")
  if (!is.null(extra)) {
    extra <- as.data.frame(extra, stringsAsFactors = FALSE)
    extra <- extra[!tolower(extra$id) %in% tolower(id), , drop = FALSE]
    for (nm in setdiff(names(row), names(extra))) extra[[nm]] <- NA_character_
    row <- rbind(extra[, names(row)], row)
  }
  options(pxweb2r.providers = row)
  invisible(pxweb2_providers())
}

# The address of a database in PxWeb's web interface -> its API v1 address, or
# NULL if url is not such an address. PxWeb puts the API next to the web
# interface: ".../PxWeb/pxweb/sv/<database>/" -> ".../PxWeb/api/v1/sv/<database>/".
# Deeper parts of the address (".../<database>__<folder>/<table>.px/") are
# not API paths and are dropped.
.pxweb_api_url_from_web <- function(url) {
  url <- sub("[?#].*$", "", trimws(url))
  if (.pxweb1_is_url(url) || .dst_is_url(url)) return(NULL)
  m <- regmatches(url, regexec("(?i)^(https?://.+?)/pxweb/([a-z]{2})(?=/|$)(?:/([^/]*))?",
                               url, perl = TRUE))[[1]]
  if (length(m) == 0) return(NULL)
  if (!nzchar(m[4])) {
    stop("The address of PxWeb's web interface must include the database, e.g. ",
         m[2], "/pxweb/", m[3], "/<database>/ (got ", url, ").", call. = FALSE)
  }
  db <- utils::URLdecode(m[4])
  Encoding(db) <- "UTF-8"
  paste0(m[2], "/api/v1/", m[3], "/", db, "/")
}

#' Base URL for a provider
#'
#' @param provider A provider id from `pxweb2_providers()` (e.g. `"scb"`,
#'   `"ssb"`) or a URL to a PxWeb API (API root or tables endpoint).
#'
#' @return The tables endpoint, ending in `"tables/"`, to use as `base_url`.
#'   For API v1 the language and database level, ending in `"/"`.
#' @noRd
pxweb2_base_url <- function(provider = "scb") {
  .pxweb2_normalise_base_url(provider)
}

# Default base_url for every function: getOption("pxweb2r.base_url") (a
# provider id or URL) or Statistics Sweden.
.pxweb2_default_base_url <- function() {
  getOption("pxweb2r.base_url", "https://statistikdatabasen.scb.se/api/v2/tables/")
}

# "…/api/v2", "…/api/v2/", "…/api/v2/tables" -> "…/api/v2/"
.pxweb2_api_root_from_url <- function(url) {
  if (.dst_is_url(url)) return(.dst_base_url)
  if (.pxweb1_is_url(url)) return(.pxweb1_normalise_url(url))
  url <- sub("/+$", "", trimws(url))
  url <- sub("/tables$", "", url)
  paste0(url, "/")
}

.pxweb2_tables_url_from_root <- function(root) {
  if (.pxweb1_is_url(root) || .dst_is_url(root)) root else paste0(root, "tables/")
}

.pxweb2_normalise_base_url <- function(base_url) {
  if (is.null(base_url) || length(base_url) != 1 || is.na(base_url) || !nzchar(trimws(base_url))) {
    base_url <- .pxweb2_default_base_url()
  }
  base_url <- trimws(base_url)
  if (!grepl("^https?://", base_url)) {
    prov <- pxweb2_providers()
    hit <- match(tolower(base_url), tolower(prov$id))
    # MSB is now MCF; the old name works but has no row of its own in the list
    if (is.na(hit) && tolower(base_url) == "msb") hit <- match("mcf", prov$id)
    if (is.na(hit)) {
      stop("Unknown provider '", base_url, "'. Known providers: ",
           paste(prov$id, collapse = ", "),
           ". Give a URL to a PxWeb API or add a provider with pxr_add_provider().",
           call. = FALSE)
    }
    return(.pxweb1_latest_url(prov$tables_url[hit]))
  }
  .pxweb2_tables_url_from_root(.pxweb2_api_root_from_url(.pxweb1_latest_url(base_url)))
}

#' Languages offered by a PxWeb API
#'
#' Reads the languages from the API's `/config`. If that cannot be read, the
#' languages listed in `pxweb2_providers()` are used. API v1 has no list of
#' languages, so it always uses the provider list and the language in the URL.
#'
#' @param base_url Provider id or base URL, see `pxweb2_base_url()`.
#'
#' @return A data frame with `id` and `label`, and the attribute `default`
#'   (the API's default language).
#' @noRd
pxweb2_languages <- function(base_url = .pxweb2_default_base_url()) {
  base_url <- .pxweb2_normalise_base_url(base_url)
  config <- .pxweb2_get_config(base_url)
  .pxweb2_languages_from_config(config, base_url)
}

.pxweb2_languages_from_config <- function(config, base_url) {
  if (.pxweb1_is_url(base_url)) return(.pxweb1_languages(base_url))
  langs <- config$languages
  ids <- character(); labels <- character()
  if (is.list(langs) && length(langs) > 0) {
    ids <- vapply(langs, function(l) as.character(l$id %||% NA_character_), "")
    labels <- vapply(langs, function(l) as.character(l$label %||% l$id %||% NA_character_), "")
  } else if (is.data.frame(langs) && "id" %in% names(langs)) {
    ids <- as.character(langs$id)
    labels <- as.character(langs$label %||% langs$id)
  }
  default <- as.character(config$defaultLanguage %||% NA_character_)[1]

  if (length(ids) == 0) {
    prov <- pxweb2_providers()
    hit <- match(base_url, prov$tables_url)
    if (!is.na(hit)) {
      ids <- strsplit(prov$languages[hit] %||% "", ",")[[1]]
      ids <- trimws(ids)
      ids <- ids[!is.na(ids) & nzchar(ids) & ids != "NA"]
      if (is.na(default) && length(ids) > 0) default <- prov$default_lang[hit]
    }
    labels <- ids
  }
  if (is.na(default) && length(ids) > 0) default <- ids[1]
  out <- data.frame(id = ids, label = labels, stringsAsFactors = FALSE)
  attr(out, "default") <- default
  out
}

# NULL -> getOption("pxweb2r.lang") -> the API's default language -> "sv".
# A language the API does not offer is an error.
.pxweb2_resolve_lang <- function(lang, base_url) {
  if (is.null(lang)) lang <- getOption("pxweb2r.lang")
  langs <- tryCatch(
    .pxweb2_languages_from_config(.pxweb2_get_config(base_url), base_url),
    error = function(e) NULL
  )
  if (is.null(lang)) {
    lang <- attr(langs, "default") %||% NA_character_
    if (is.na(lang)) lang <- "sv"
    return(lang)
  }
  if (!is.character(lang) || length(lang) != 1 || is.na(lang) || !nzchar(lang)) {
    stop("lang must be a single language code, e.g. \"sv\" or \"en\".", call. = FALSE)
  }
  if (!is.null(langs) && nrow(langs) > 0) {
    hit <- match(tolower(lang), tolower(langs$id))
    if (is.na(hit)) {
      # an API v1 site outside the provider list: its languages are not known
      if (identical(attr(langs, "complete"), FALSE)) return(lang)
      stop("Language '", lang, "' is not offered by ", base_url, ". Available: ",
           paste(langs$id, collapse = ", "), ".", call. = FALSE)
    }
    lang <- langs$id[hit]   # the API's own spelling, e.g. "en" for "EN"
  }
  lang
}
