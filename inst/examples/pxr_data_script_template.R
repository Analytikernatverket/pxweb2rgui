# Needs internet access.
# A complete call for TAB638, printed but not copied to the clipboard
pxr_data_script_template("scb", "TAB638", to_clipboard = FALSE)

# With some values given: the latest year for Dalarna county
txt <- pxr_data_script_template("scb", "TAB638", to_clipboard = FALSE,
                                overrides = list(Region = "20", Tid = "9999"))

# The text can be run as it is
eval(parse(text = txt))
dataset_df

# PxWeb API v1: the provider is written as "sjv" in the call
pxr_data_script_template("sjv", "Animalieproduktion/Mejeriproduktion/JO0604A1.px",
                         to_clipboard = FALSE)
