# top(n) and bottom(n) mean the same with every API, as in PxWeb API v2:
# - in the time variable top(n) is the n latest periods, bottom(n) the n earliest
# - in other variables top(n) is the first n values in the table's order,
#   bottom(n) the last n

tb_valid <- list(
  Region = data.frame(code = c("00", "01", "03", "04", "05"), stringsAsFactors = FALSE),
  Tid = data.frame(code = c("2020", "2021", "2022", "2023", "2024"), stringsAsFactors = FALSE)
)

tb_body <- function(region, tid) {
  list(selection = list(
    list(variableCode = "Region", valueCodes = list(region)),
    list(variableCode = "Tid", valueCodes = list(tid))
  ))
}

# the selection of one variable in an API v1 body
v1_sel <- function(region, tid, var) {
  b <- pxweb2rgui:::.pxweb1_post_body(tb_body(region, tid), tb_valid, time_vars = "Tid")
  b$query[[match(var, vapply(b$query, `[[`, "", "code"))]]$selection
}

# the values of one variable in a Statistics Denmark body
dst_vals <- function(region, tid, var) {
  b <- pxweb2rgui:::.dst_post_body(tb_body(region, tid), "T", "da", tb_valid, time_vars = "Tid")
  unlist(b$variables[[match(var, vapply(b$variables, `[[`, "", "code"))]]$values)
}

test_that("API v1: top() and bottom() in a variable that is not time", {
  expect_identical(v1_sel("top(2)", "*", "Region"),
                   list(filter = "item", values = list("00", "01")))
  expect_identical(v1_sel("bottom(2)", "*", "Region"),
                   list(filter = "item", values = list("04", "05")))
})

test_that("API v1: top() and bottom() in the time variable", {
  # top(n) is the latest periods as codes, not the server's own filter, which
  # gives the first periods where the site does not mark the variable as time
  expect_identical(v1_sel("*", "top(2)", "Tid"),
                   list(filter = "item", values = list("2023", "2024")))
  expect_identical(v1_sel("*", "bottom(2)", "Tid"),
                   list(filter = "item", values = list("2020", "2021")))
})

test_that("Statistics Denmark: top() and bottom() in a variable that is not time", {
  expect_identical(dst_vals("top(2)", "*", "Region"), c("00", "01"))
  expect_identical(dst_vals("bottom(2)", "*", "Region"), c("04", "05"))
})

test_that("Statistics Denmark: top() and bottom() in the time variable", {
  expect_identical(dst_vals("*", "top(2)", "Tid"), c("2023", "2024"))
  expect_identical(dst_vals("*", "bottom(2)", "Tid"), c("2020", "2021"))
})

test_that("top() and bottom() are case insensitive and n larger than the values gives all", {
  expect_identical(v1_sel("TOP(9)", "*", "Region")$values, as.list(tb_valid$Region$code))
  expect_identical(dst_vals("Bottom(9)", "*", "Region"), tb_valid$Region$code)
})

test_that("other values are left as they are", {
  expect_identical(v1_sel("*", "*", "Region"), list(filter = "all", values = list("*")))
  expect_identical(v1_sel(c("01"), "2024", "Tid"), list(filter = "item", values = list("2024")))
  expect_identical(dst_vals("01", "2024", "Region"), "01")
})

test_that("top() and bottom() give the same values with API v2, v1 and Statistics Denmark (needs network)", {
  skip_on_cran()
  skip_if_offline()
  pxweb2_clear_cache()
  on.exit(pxweb2_clear_cache(), add = TRUE)
  # the code column of a variable, whatever case its label has
  kod <- function(d, var) unique(d[[grep(paste0("^", var, "_code$"), names(d), ignore.case = TRUE)]])

  # PxWeb API v2 is the reference: Region (not time) and Tid at Statistics Sweden
  scb <- function(region, tid) {
    pxr_pxweb2_get_data("TAB638", query = list(Region = region, Civilstand = NA, Alder = NA,
                        Kon = NA, ContentsCode = "BE0101N1", Tid = tid), code_variables = "Region")
  }
  reg <- pxr_get_codes("scb", "TAB638", "Region")
  ar <- pxr_get_codes("scb", "TAB638", "Tid")
  expect_identical(scb("top(2)", "2024")$region_code, utils::head(reg, 2))
  expect_identical(scb("bottom(2)", "2024")$region_code, utils::tail(reg, 2))
  expect_identical(scb("00", "top(2)")$år, utils::tail(ar, 2))
  expect_identical(scb("00", "bottom(2)")$år, utils::head(ar, 2))

  # API v1: the Swedish Board of Agriculture, Variabel (not time) and År
  tab <- "Animalieproduktion/Mejeriproduktion/JO0604A1.px"
  sjv <- function(var, ar) {
    pxr_pxweb2_get_data(tab, base_url = "sjv", query = list(Variabel = var, `År` = ar),
                        code_variables = c("Variabel", "År"))
  }
  var_codes <- pxr_get_codes("sjv", tab, "Variabel")
  ar_codes <- pxr_get_codes("sjv", tab, "År")
  expect_identical(kod(sjv("top(2)", "30"), "variabel"), utils::head(var_codes, 2))
  expect_identical(kod(sjv("bottom(2)", "30"), "variabel"), utils::tail(var_codes, 2))
  expect_identical(kod(sjv("0", "top(2)"), "år"), utils::tail(ar_codes, 2))
  expect_identical(kod(sjv("0", "bottom(2)"), "år"), utils::head(ar_codes, 2))

  # Statistics Denmark: KØN (not time) and Tid
  dst <- function(kon, tid) {
    pxr_pxweb2_get_data("FOLK1A", base_url = "dst",
                        query = list(OMRÅDE = "000", KØN = kon, Tid = tid),
                        code_variables = c("KØN", "Tid"))
  }
  kon <- pxr_get_codes("dst", "FOLK1A", "KØN")
  tid <- pxr_get_codes("dst", "FOLK1A", "Tid")
  d <- dst("top(1)", "top(2)")
  expect_identical(kod(d, "køn"), utils::head(kon, 1))
  expect_identical(sort(kod(d, "tid")), utils::tail(tid, 2))
  d <- dst("bottom(1)", "bottom(2)")
  expect_identical(kod(d, "køn"), utils::tail(kon, 1))
  expect_identical(sort(kod(d, "tid")), utils::head(tid, 2))
})
