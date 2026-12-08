# Needs internet access.
# The metadata of TAB638 (population by region, marital status, age and sex)
meta <- pxr_get_metadata("scb", "TAB638")
meta$label     # the title
meta$updated   # when the table was last updated
names(meta$dimension)   # the variable codes

# In English
pxr_get_metadata("scb", "TAB638", lang = "en")$label

# PxWeb API v1: a table of the Swedish Board of Agriculture, by its path
pxr_get_metadata("sjv", "Animalieproduktion/Mejeriproduktion/JO0604A1.px")$label
