#'  
#' Vaccination Regimen
#'  
#' @description sets up a simulation to examine vaccinating both one group 
#' only and groups in a specified order 
#'   
#' @param order order of age groups to be vaccinated (1 = 0-19, 2 = 20-39, 
#' 3 = 40-59, 4 = 60+)
#' @param pop_by_age numeric list of 4 - population count split into age groups
#' @param daily_doses numeric value - represents a scenario where there enough 
#' doses for 0.1% of the population per day
#' @param efficacy numeric value between 0 and 1 - what proportion of 
#' vaccinations result in protection against infection
#' @param start_day numeric value - day 1 of simulated vaccination rollout
#' @param total_days numeric value - number of simulated vaccination rollout days
#' @return <vaccination> object - # of beginning and ending doses 
#' and vaccination rate

vax_regime <- function(order, 
                       pop_by_age, 
                       daily_doses, 
                       efficacy, 
                       start_day = 1,
                       total_days = 365){
  
  vax_group <- length(pop_by_age)
  start <- numeric(vax_group)
  end <- numeric(vax_group)
  nu <- numeric(vax_group)
  current_day <- as.numeric(start_day)
  
  stopifnot(
    vax_group > 0,
    is.numeric(order), length(order) > 0,
    is.numeric(pop_by_age), all(pop_by_age > 0), all(!is.na(pop_by_age)), 
    is.numeric(daily_doses), daily_doses > 0,
    is.numeric(efficacy), efficacy >= 0, efficacy <= 1, 
    length(efficacy) == 1, !is.na(efficacy),
    is.numeric(start_day), start_day >= 0, length(start_day) == 1, 
    !is.na(start_day),
    is.numeric(total_days), total_days >= 0, length(total_days) == 1, 
    !is.na(total_days)
  )
  
  for (g in order) {
    if (current_day >= total_days) break
    duration <- pop_by_age[g] / daily_doses
    start[g] <- current_day 
    end[g] <- min(current_day + duration, total_days)
    nu[g] <- efficacy * daily_doses / pop_by_age[g]
    current_day <- end[g]
  }
  
  stopifnot(
    all(end >= start),
    all(is.finite(start)),
    all(is.finite(end)),
    all(is.finite(nu)),
    all(nu >= 0)
  )
  
  vax_results <- epidemics::vaccination(
    name = "vax_sequence",
    nu = matrix(nu),
    time_begin = matrix(start),
    time_end = matrix(end)
  )
  
  
  return(vax_results)
  
}