# Keep the providers you already have, to restore them at the end
old <- options(pxweb2r.providers = getOption("pxweb2r.providers"))

# The statistical database of Statistics and Research Aland (ASUB) has PxWeb API
# v1. api_url is the address of the API, at the language and database level.
providers <- pxr_add_provider(
  "asub",
  "https://pxweb.asub.ax/PXWeb/api/v1/sv/Statistik/",
  name = "\u00c5lands statistik- och utredningsbyr\u00e5"
)
providers[providers$id == "asub", c("id", "name", "tables_url")]

# The address of the web interface, copied from the browser, works too. It is
# turned into the API address above, with a message.
providers <- pxr_add_provider(
  "asub",
  "https://pxweb.asub.ax/PXWeb/pxweb/sv/Statistik/",
  name = "\u00c5lands statistik- och utredningsbyr\u00e5"
)

# The id now works as provider in every pxr_ function. Needs internet access.
tabeller <- tryCatch(pxr_search_tabs("asub", search_str = "befolkning"),
                     error = function(e) NULL)
if (!is.null(tabeller)) head(tabeller)

# A PxWeb API v2 site: the root or the tables endpoint, with known languages
pxr_add_provider("minorg", "https://example.org/api/v2/", name = "Min organisation",
                 default_lang = "sv", languages = c("sv", "en"))

# To keep a provider in every session, see the section "A permanent provider"
# on this help page.
options(old)
