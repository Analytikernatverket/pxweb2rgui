# A GET URL copied from Statistics Sweden's statistical database
# (Spara -> API-uttag -> GET): population of two municipalities in 2024
url <- paste0(
  "https://statistikdatabasen.scb.se/api/v2/tables/TAB638/data?lang=sv",
  "&valuecodes[Region]=2080,2081&valuecodes[Civilstand]=*&valuecodes[Kon]=1,2",
  "&valuecodes[ContentsCode]=BE0101N1&valuecodes[Tid]=2024"
)
x <- pxr_url_to_query(url)
x$table
x$query

# Fetch the same data in R (needs internet access). Variables that are not in
# the URL, here Alder, are left out of the query and eliminated.
pxr_pxweb2_get_data(x$table, query = x$query, base_url = x$base_url, lang = x$lang)
