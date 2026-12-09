# Keep the providers you already have, to restore them at the end
old <- options(pxweb2r.providers = getOption("pxweb2r.providers"))

# Helsingborg's statistical database has PxWeb API v1. api_url is the address of
# the API, at the language and database level.
providers <- pxr_add_provider(
  "helsingborg",
  "https://statistik.helsingborg.se/PxWeb/api/v1/sv/Helsingborgs stads statistikdatabas/",
  name = "Helsingborgs stad"
)
providers[providers$id == "helsingborg", c("id", "name", "tables_url")]

# The address of the web interface, copied from the browser, works too. It is
# turned into the API address above, with a message.
providers <- pxr_add_provider(
  "helsingborg",
  "https://statistik.helsingborg.se/PxWeb/pxweb/sv/Helsingborgs%20stads%20statistikdatabas/",
  name = "Helsingborgs stad"
)

# The id now works as provider in every pxr_ function. Needs internet access.
tabeller <- tryCatch(pxr_search_tabs("helsingborg", search_str = "befolkning"),
                     error = function(e) NULL)
if (!is.null(tabeller)) head(tabeller)

# A PxWeb API v2 site: the root or the tables endpoint, with known languages
pxr_add_provider("minorg", "https://example.org/api/v2/", name = "Min organisation",
                 default_lang = "sv", languages = c("sv", "en"))

# To keep a provider in every session, see the section "A permanent provider"
# on this help page.
options(old)
