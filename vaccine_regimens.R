#vaccination regimen simulation


#adding vaccination factors - oldest first
pop_by_age <- population_initial_inf$demography_vector
pop_by_age

#from paper
daily_doses <- 0.001 * sum(pop_by_age)
daily_doses

vax_rate_oldest <- daily_doses / pop_by_age[4]
vax_rate_oldest

vax_only_oldest <- matrix(c(0, 0, 0, 0.004060617),
                          nrow = 4,
                          ncol = 1,
                          dimnames = list(
                            c("0-19", "20-39", "40-59", "60+"),
                            "oldest"))
vax_only_oldest   

vax_oldest <- epidemics::vaccination(
  name = "oldest_first",
  nu = vax_only_oldest,
  time_begin =  matrix(c(0, 0, 0, 1),
                       nrow = 4,
                       ncol = 1),
  time_end =  matrix(c(0, 0, 0, 180),
                     nrow = 4,
                     ncol = 1)
)
vax_oldest

COVID_oldest_vax <- model_default(population_initial_inf,
                                  transmission_rate = 2.7/5.5,
                                  infectiousness_rate = 1/4,
                                  recovery_rate = 1/5.5,
                                  vaccination = vax_oldest,
                                  time_end = 180
)
COVID_oldest_vax

total_infect_oldest <- epidemic_size(COVID_oldest_vax,
                                     stage = 1,
                                     time = 180,
                                     by_group = TRUE,
                                     include_deaths = FALSE,
                                     simplify = TRUE)

total_infect_oldest

expected_death_oldest <- ifr_by_age |> 
  mutate(expected_death = c(2.143721e-05 * 14977008,
                            2.427453e-04	*	14977008 , 	
                            2.703530e-03	*	15353599, 
                            5.488640e-02 * 8774797))

expected_death_oldest                

sum_infections_oldest <- sum(total_infect_oldest)
sum_infections_oldest

deaths_oldest <- sum_infections_oldest * ifr_by_age$ifr
deaths_oldest



#adding vaccination factors - "40-59" first
vax_rate_40_59 <- daily_doses / pop_by_age[3]
vax_rate_40_59

vax_only_40_59 <- matrix(c(0, 0, 0.00386751, 0),
                         nrow = 4,
                         ncol = 1,
                         dimnames = list(
                           c("0-19", "20-39", "40-59", "60+"),
                           "oldest"))
vax_only_40_59   

vax_40_59 <- epidemics::vaccination(
  name = "40-59_first",
  nu = vax_only_40_59,
  time_begin =  matrix(c(0, 0, 1, 0),
                       nrow = 4,
                       ncol = 1),
  time_end =  matrix(c(0, 0, 180, 0),
                     nrow = 4,
                     ncol = 1)
)
vax_40_59

COVID_40_59_vax <- model_default(population_initial_inf,
                                 transmission_rate = 2.7/5.5,
                                 infectiousness_rate = 1/4,
                                 recovery_rate = 1/5.5,
                                 vaccination = vax_40_59,
                                 time_end = 180
)
COVID_40_59_vax

total_infect_40_59 <- epidemic_size(COVID_40_59_vax,
                                    stage = 1,
                                    time = 180,
                                    by_group = TRUE,
                                    include_deaths = FALSE,
                                    simplify = TRUE)

total_infect_40_59

expected_death_40_59 <- ifr_by_age |> 
  mutate(expected_death = c(2.143721e-05 * 14886139,
                            2.427453e-04	*	15956360, 	
                            2.703530e-03	*	11427021, 
                            5.488640e-02 * 11345600))

expected_death_40_59                

sum_infections_40_59 <- sum(total_infect_40_59)
sum_infections_40_59

deaths_40_59 <- sum_infections_40_59 * ifr_by_age$ifr
deaths_40_59



#adding vaccination factors - "20-39" first
vax_rate_20_39 <- daily_doses / pop_by_age[2]
vax_rate_20_39

vax_only_20_39 <- matrix(c(0, 0.003825006, 0, 0),
                         nrow = 4,
                         ncol = 1,
                         dimnames = list(
                           c("0-19", "20-39", "40-59", "60+"),
                           "oldest"))
vax_only_20_39   

vax_20_39 <- epidemics::vaccination(
  name = "20_39_first",
  nu = vax_only_20_39,
  time_begin =  matrix(c(0, 1, 0, 0),
                       nrow = 4,
                       ncol = 1),
  time_end =  matrix(c(0, 180, 0, 0),
                     nrow = 4,
                     ncol = 1)
)
vax_20_39

COVID_20_39_vax <- model_default(population_initial_inf,
                                 transmission_rate = 2.7/5.5,
                                 infectiousness_rate = 1/4,
                                 recovery_rate = 1/5.5,
                                 vaccination = vax_20_39,
                                 time_end = 180
)
COVID_20_39_vax

total_infect_20_39 <- epidemic_size(COVID_20_39_vax,
                                    stage = 1,
                                    time = 180,
                                    by_group = TRUE,
                                    include_deaths = FALSE,
                                    simplify = TRUE)

total_infect_20_39

expected_death_20_39 <- ifr_by_age |> 
  mutate(expected_death = c(2.143721e-05 * 14825398,
                            2.427453e-04	*	12008748, 	
                            2.703530e-03	*	15085466, 
                            5.488640e-02 * 11441355))

expected_death_20_39                

sum_infections_20_39 <- sum(total_infect_20_39)
sum_infections_20_39

deaths_20_39 <- sum_infections_20_39 * ifr_by_age$ifr
deaths_20_39



#adding vaccination factors - youngest first
vax_rate_0_19 <- daily_doses / pop_by_age[1]
vax_rate_0_19

vax_only_0_19 <- matrix(c(0.004278438, 0, 0, 0),
                        nrow = 4,
                        ncol = 1,
                        dimnames = list(
                          c("0-19", "20-39", "40-59", "60+"),
                          "oldest"))
vax_only_0_19   

vax_0_19 <- epidemics::vaccination(
  name = "0_19_first",
  nu = vax_only_0_19,
  time_begin =  matrix(c(1, 0, 0, 0),
                       nrow = 4,
                       ncol = 1),
  time_end =  matrix(c(180, 0, 0, 0),
                     nrow = 4,
                     ncol = 1)
)
vax_0_19

COVID_0_19_vax <- model_default(population_initial_inf,
                                transmission_rate = 2.7/5.5,
                                infectiousness_rate = 1/4,
                                recovery_rate = 1/5.5,
                                vaccination = vax_0_19,
                                time_end = 180
)
COVID_0_19_vax

total_infect_0_19 <- epidemic_size(COVID_0_19_vax,
                                   stage = 1,
                                   time = 180,
                                   by_group = TRUE,
                                   include_deaths = FALSE,
                                   simplify = TRUE)

total_infect_0_19

expected_death_0_19 <- ifr_by_age |> 
  mutate(expected_death = c(2.143721e-05 * 10654626,
                            2.427453e-04	*	15941973, 	
                            2.703530e-03	*	15218767, 
                            5.488640e-02 * 11643785))

expected_death_0_19                

sum_infections_0_19 <- sum(total_infect_0_19)
sum_infections_0_19

deaths_0_19 <- sum_infections_0_19 * ifr_by_age$ifr
deaths_0_19



#wrapping vaccinations regimes into function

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
                       total_days = 180){
  
  vax_group <- length(pop_by_age)
  start <- numeric(vax_group)
  end <- numeric(vax_group)
  nu <- numeric(vax_group)
  current_day <- as.numeric((start_day))
  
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
    duration <- pop_by_age[g] / daily_doses
    start[g] <- current_day 
    end[g] <- current_day + duration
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


# combining vaccinations regimes

vax_0_19_sim <- vax_regime(c(1),
                           pop_by_age = pop_by_age, 
                           daily_doses = daily_doses, 
                           efficacy = 1, 
                           start_day = 1)
vax_20_39_sim <- vax_regime(c(2),
                            pop_by_age = pop_by_age, 
                            daily_doses = daily_doses, 
                            efficacy = 1, 
                            start_day = 1)
vax_40_59_sim <- vax_regime(c(3),
                            pop_by_age = pop_by_age, 
                            daily_doses = daily_doses, 
                            efficacy = 1, 
                            start_day = 1)
vax_oldest_sim <- vax_regime(c(4),
                             pop_by_age = pop_by_age, 
                             daily_doses = daily_doses, 
                             efficacy = 1, 
                             start_day = 1)
vax_0_19_sim <- vax_regime(c(1),
                           pop_by_age = pop_by_age, 
                           daily_doses = daily_doses, 
                           efficacy = 1, 
                           start_day = 1)
oldest_first <- vax_regime(c(4, 3, 2, 1),
                           pop_by_age = pop_by_age, 
                           daily_doses = daily_doses, 
                           efficacy = 1, 
                           start_day = 1,
                           total_days = 180)
working_first <- vax_regime(c(2, 3, 4, 1),
                            pop_by_age = pop_by_age, 
                            daily_doses = daily_doses, 
                            efficacy = 1, 
                            start_day = 1,
                            total_days = 180)



vax_sims <- list(vax_0_19_sim,
                 vax_20_39_sim,
                 vax_40_59_sim,
                 vax_oldest_sim,
                 oldest_first,
                 working_first
                 
)

vax_sims



#vaccinations vs no vaccinations
no_vax_baseline <- COVID_base_model

vax_implementation <- lapply(vax_sims, function(vax_regime){
  epidemics::model_default(
    population_initial_inf,
    transmission_rate = 2.7/5.5,
    infectiousness_rate = 1/4,
    recovery_rate = 1/5.5,
    vaccination = vax_regime,
    time_end = 180
  )
  
})



vax_implementation <- c(list(no_vax_baseline = no_vax_baseline),
                        vax_implementation)

vax_implementation


# vaccine death and infection rates

#infections by age group

infections_vax <- list()
for (i in seq_along(vax_implementation)) {
  infections_vax[[i]] <- epidemic_size(
    vax_implementation[[i]],
    stage = 1,
    time = 180,
    by_group = TRUE,
    include_deaths = FALSE,
    simplify = TRUE
    
  )}

infections_vax


#infections by ifr = expected deaths
expected_death_vax <- list()
for (i in seq_along(infections_vax)) {
  expected_death_vax[[i]] <- infections_vax[[i]] * ifr_by_age$ifr
}

expected_death_vax



sum_vax_deaths <- numeric(length(expected_death_vax))
for (i in seq_along(expected_death_vax)) {
  sum_vax_deaths[i] <- sum(expected_death_vax[[i]])
}
sum_vax_deaths


#comparing baseline and vaccine death outcomes
baseline_deaths <- sum(expected_death$expected_death)
prevented_deaths <- baseline_deaths - sum_vax_deaths

baseline_deaths
prevented_deaths