# Needs internet access.
# All municipalities in Sweden
kommuner <- pxr_get_codelist("scb", "vs_RegionKommun07")
head(kommuner)

# Local labour-market areas 2018 and the municipalities in each of them
la <- pxr_get_codelist("scb", "agg_RegionLA2018")
la$value_map[[1]]

# In English
head(pxr_get_codelist("scb", "vs_RegionLän07", lang = "en"))
