# Needs internet access.
# Has TAB638 been updated since the start of 2025? The time is given as text in UTC.
pxr_table_needs_update("scb", "TAB638", "2025-01-01T00:00:00Z")

# A Date works too, here a week ago
pxr_table_needs_update("scb", c("TAB638", "TAB5557"), Sys.Date() - 7)

# In a script that runs regularly: fetch only when the table has changed since
# the time the data were last fetched (here a made-up time)
last_fetched <- as.POSIXct("2026-01-01 12:00", tz = "Europe/Stockholm")
if (pxr_table_needs_update("scb", "TAB638", last_fetched)) {
  pop <- pxr_pxweb2_get_data("TAB638", query = list(
    Region = "20", Civilstand = NA, Alder = "tot", Kon = NA,
    ContentsCode = "BE0101N1", Tid = "9999"))
}
