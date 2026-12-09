# Needs internet access.
# The values of Region in TAB638, with the ids of its aggregations last
reg <- pxr_get_values("scb", "TAB638", "Region")
tail(reg)

# Several variables give a list with one tibble per variable
pxr_get_values("scb", "TAB638", c("Kon", "Tid"))

# The values of one aggregation, local labour-market areas 2018, and the
# municipalities each of them groups together
la <- pxr_get_values("scb", "TAB638", "Region",
                     include_aggregations = c(Region = "agg_RegionLA2018"))
head(la[la$type == "Aggregation", c("code", "label", "members")])
