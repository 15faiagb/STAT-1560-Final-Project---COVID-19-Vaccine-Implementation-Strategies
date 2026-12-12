#tests

#mortality table 
test_that(
  "all deaths are accounted for", {
    raw_death <- 67350
    clean_death <- sum(mortality_by_age$deaths)
    expect_equal(raw_death, clean_death)
  }
)
#ONS table
test_that("ONS table was accurately cleaned", {
  expect_equal(sum(uk_mortality$deaths), 67350)
  expect_equal(sum(uk_mortality$population), 59641829)
})

#function
test_that("vax_regime rejects incorrect inputs", {
  expect_error(vax_regime(c(1), c(100), daily_doses = 0, efficacy = 0.5))
  expect_error(vax_regime(c(1), 0, daily_doses = 20, efficacy = 0.8))
  expect_error(vax_regime(c(1), c(100), daily_doses = 20, efficacy = 20))
  expect_error(vax_regime(c(1), c(100, NA), daily_doses = 20, efficacy = 0.7))
})


