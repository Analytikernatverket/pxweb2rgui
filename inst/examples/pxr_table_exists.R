# Needs internet access.
# Does TAB638 exist? And a table id that does not?
pxr_table_exists("scb", c("TAB638", "TAB9999999"))

# PxWeb API v1: the table id is the table's path
pxr_table_exists("sjv", "Animalieproduktion/Mejeriproduktion/JO0604A1.px")
