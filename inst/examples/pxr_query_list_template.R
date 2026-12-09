# Needs internet access.
# A query list for TAB638 with every variable set to "*"
pxr_query_list_template("scb", "TAB638")

# Region and Tid given, Civilstand left out, the rest "*"
pxr_query_list_template("scb", "TAB638",
                        overrides = list(Region = "20", Tid = "9999", Civilstand = NA),
                        object_name = "befolkning_query")
