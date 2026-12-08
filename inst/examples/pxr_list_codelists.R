# Needs internet access.
# The code lists of TAB638: value sets and aggregations of Region
cl <- pxr_list_codelists("scb", "TAB638")
cl

# Only the aggregations
cl[cl$type == "Aggregation", ]

# Fetch data for two local labour-market areas with one of the aggregations.
# The codes are taken from the aggregation as the API gives them: some of
# SCB's aggregation codes end with a space ("LA1801 ").
la <- pxr_get_values("scb", "TAB638", "Region",
                     include_aggregations = c(Region = "agg_RegionLA2018"))
la <- la[la$type == "Aggregation", ]
pxr_pxweb2_get_data("TAB638", query = list(
  Region = la$code[1:2], Civilstand = NA, Alder = NA, Kon = NA,
  ContentsCode = "BE0101N1", Tid = "9999"),
  include_aggregations = c(Region = "agg_RegionLA2018"))
