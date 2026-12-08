# Needs internet access.
# The variables of TAB638: which can be left out (elimination) and which is the
# time variable (role)
pxr_get_variables("scb", "TAB638")

# Statistics Norway, in English
pxr_get_variables("ssb", "07459", lang = "en")

# Statistics Denmark
pxr_get_variables("dst", "FOLK1A")
