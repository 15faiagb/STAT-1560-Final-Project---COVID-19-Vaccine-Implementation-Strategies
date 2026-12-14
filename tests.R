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
  expect_equal(sum(mortality_rates_uk$deaths), 67350)
  expect_equal(sum(mortality_rates_uk$population), 59641829)
})

#function
test_that("vax_regime rejects incorrect inputs", {
  
  expect_error(vax_regime(c(1), c(100), daily_doses = 0, efficacy = 0.5)) #edge case
  expect_error(vax_regime(c(1), 0, daily_doses = 20, efficacy = 0.8))
  expect_error(vax_regime(c(1), c(100), daily_doses = 20, efficacy = 20))
  expect_error(vax_regime(c(1), c(100, NA), daily_doses = 20, efficacy = 0.7))
})

#vaccine simulation
test_that("oldest-first order of vaccination by age is correct",{ 
  expect_equal(unname(oldest_first$time_begin[4, 1]), 1)
  expect_equal(unname(oldest_first$time_begin[3, 1]), 247.268, 
               tolerance = 1e-4)
})

test_that("working-first order of vaccination by age is correct",{ 
  expect_equal(unname(working_first$time_begin[2, 1]), 1)
  expect_equal(unname(working_first$time_begin[3, 1]), 262.4375, 
               tolerance = 1e-4)
})

test_that("epidemic simulations work as expected",{
  expect_equal(max(vax_implementation[[5]]$time), 365)
  expect_true(all(vax_implementation[[5]]$value >= 0))
  expect_false(any(is.na(vax_implementation[[5]]$value)))
})

#additional edge cases
test_that("efficacy behaves as expected",{
  efficacy_zero <- vax_regime(c(4, 3, 2, 1),
                              pop_by_age = pop_by_age, 
                              daily_doses = daily_doses, 
                              efficacy = 0, 
                              start_day = 1,
                              total_days = 365)
  efficacy_one <- vax_regime(c(4, 3, 2, 1),
                             pop_by_age = pop_by_age, 
                             daily_doses = daily_doses, 
                             efficacy = 1, 
                             start_day = 1,
                             total_days = 365)
  expect_true(all(efficacy_zero$nu == 0))
  expect_true(all(efficacy_one$nu >= 0))
  
})

test_that("vaccination regimen ends as expected",{
  days_365 <- vax_regime(c(4, 3, 2, 1),
                         pop_by_age = pop_by_age, 
                         daily_doses = daily_doses, 
                         efficacy = 0, 
                         start_day = 1,
                         total_days = 365)
  expect_true(all(days_365$time_end <= 365))
  
})

test_that("vaccination regimens are different from each other",{
  expect_false(identical(oldest_first, vax_oldest_sim))
})

test_that("ifr behaves as expected",{
  ifr_zero <- ifr_by_age |> 
    mutate(ifr = 0)
  death_test <- infections_vax_uncertain[[1]][[1]] * ifr_zero$ifr
  expect_true(all(death_test == 0))
  
})
