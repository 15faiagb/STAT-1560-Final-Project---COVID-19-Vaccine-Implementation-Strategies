#bootstrapping the contact matrix to add uncertainty and summarizing results


#adding variability to contact matrix
set.seed(1560)

n_sims <- 100

variable_contacts <- vector("list", n_sims)

for(i in seq_len(n_sims)) {
  
  bootstrap_contacts <- contact_matrix(survey = survey_load,
                                       countries = "United Kingdom",
                                       age_limits = c(0, 20, 40, 60),
                                       symmetric = TRUE,
                                       sample_participants = TRUE,
                                       survey_pop = uk_age_pop)
  
  variable_contacts[[i]] <- bootstrap_contacts$matrix
}

vax_implementation_uncertain <-  vector("list", n_sims)

for(i in seq_len(n_sims)) {
  
  bootstrap_population <- population(
    name = "United Kingdom",
    contact_matrix = variable_contacts[[i]],
    demography_vector = demography_vector,
    initial_conditions = initial_infect
  )
  
  vax_implementation_uncertain[[i]] <- vector("list", n_sims)
  
  
  for(j in seq_along(vax_sims)) {
    vax_implementation_uncertain[[i]][[j]] <- model_default(
      bootstrap_population,
      transmission_rate = 2.7/5.5,
      infectiousness_rate = 1/4,
      recovery_rate = 1/5.5,
      vaccination = vax_sims[[j]],
      time_end = 180
    )
    
  }
}



# vaccine death and infection rates

#infections by age group

infections_vax_uncertain <- vector("list", n_sims)

for (i in seq_len(n_sims)) {
  infections_vax_uncertain[[i]] <- vector("list", length(vax_sims))
  
  for (j in seq_along(vax_sims)) {
    
    infections_vax_uncertain[[i]][[j]] <- epidemic_size(
      vax_implementation_uncertain[[i]][[j]],
      time = 180,
      by_group = TRUE,
      include_deaths = FALSE,
      simplify = TRUE
    )}
}
head(infections_vax_uncertain)

#summarize infections
sum_infections_vax_uncertain <- t(sapply(infections_vax_uncertain, function(x){
  sapply(x, sum)
}))
mean_infections_vax_uncertain <- colMeans(sum_infections_vax_uncertain)

mean_infections_vax_uncertain

below_95 <- apply(sum_infections_vax_uncertain, 2, quantile, prob = 0.025)
above_95 <- apply(sum_infections_vax_uncertain, 2, quantile, prob = 0.975)

sum_uncertain_inf_results <- data.frame(regimen = seq_along(vax_sims),
                                        average_infect = mean_infections_vax_uncertain,
                                        low_95 = below_95,
                                        high_95 = above_95)

sum_uncertain_inf_results


#infections by ifr = expected deaths
expected_death_vax_uncert <- vector("list", n_sims)

for (i in seq_len(n_sims)) {
  expected_death_vax_uncert[[i]] <- vector("list", length(vax_sims))
  
  for(j in seq_along((vax_sims))){
    expected_death_vax_uncert[[i]][[j]] <- 
      infections_vax_uncertain[[i]][[j]] * ifr_by_age$ifr
  }
}

expected_death_vax_uncert



sum_vax_deaths_uncertain <- t(sapply(expected_death_vax_uncert, function(x){
  sapply(x, sum)
}))

for (i in seq_len(n_sims)) {
  for (j in seq_along(vax_sims)) {
    
    sum_vax_deaths_uncertain[i, j] <- sum(expected_death_vax_uncert[[i]][[j]],
                                          na.rm = TRUE)
  }
}

sum_vax_deaths_uncertain



#comparing baseline and vaccine death outcomes
prevented_deaths_uncertain <- baseline_deaths - sum_vax_deaths_uncertain

baseline_deaths
prevented_deaths
prevented_deaths_uncertain


#summarize deaths

mean_prevented_deaths_uncertain <- colMeans(prevented_deaths_uncertain)
mean_prevented_deaths_uncertain

below_95 <- apply(prevented_deaths_uncertain, 2, quantile, prob = 0.025)
above_95 <- apply(prevented_deaths_uncertain, 2, quantile, prob = 0.975)

sum_uncertain_deaths_results <- data.frame(regimen = seq_along(vax_sims),
                                           average_deaths = mean_prevented_deaths_uncertain,
                                           low_95 = below_95,
                                           high_95 = above_95)

sum_uncertain_deaths_results




#visualizations / summarizing results

#key summary tables
sum_uncertain_inf_results$regimen <- 
  factor(sum_uncertain_inf_results$regimen,
         levels = as.character((1:6),
                               labels = c("vax_0_19_sim",
                                          "vax_20_39_sim",
                                          "vax_40_59_sim",
                                          "vax_oldest_sim",
                                          "oldest_first",
                                          "working_first")
                               
         ))
sum_uncertain_inf_results


sum_uncertain_deaths_results$regimen <- 
  factor(sum_uncertain_death_results$regimen,
         levels = c(1, 2, 3, 4, 5, 6),
         labels = c("vax_0_19_sim",
                    "vax_20_39_sim",
                    "vax_40_59_sim",
                    "vax_oldest_sim",
                    "oldest_first",
                    "working_first")
         
  )
sum_uncertain_deaths_results

#epidemic curves
infect_by_day <- data.frame()
for (i in seq_len(n_sims)) {
  for (j in seq_along(vax_sims)){
    x <- vax_implementation_uncertain[[i]][[j]] |> 
      filter(compartment == "infectious") |> 
      group_by((time)) |> 
      summarize(infections = sum(value),
                .groups = "drop") |> 
      mutate(simulation = i,
             regimen = j)
  }
}
infect_by_day <- bind_rows(infect_by_day, x)
infect_by_day

ggplot(infect_by_day) +
  geom_line(aes(y = infections, x = "(time)", 
                color = regimen)) +
  labs(x = "time in Days", 
       y = "Infection Count",
       title = "Epidemic Outlooks by Vaccinaton Regimen") +
  theme_minimal()


#infections and deaths
ggplot(sum_uncertain_inf_results)+
  geom_col(aes(y = average, x = regimen, 
               fill = average), alpha = 0.5) +
  geom_errorbar(aes(x = regimen,
                    ymin = low_95,
                    ymax = high_95)) +
  scale_y_continuous(labels = scales::label_number(
    scale = 1e-6,
    suffix = "M"
  )) +
  labs(x = "Vaccine Regimen", 
       y = "Average Infection Count",
       title = "Infection Counts by Vaccive Regimen") +
  theme_minimal()

ggplot(sum_uncertain_deaths_results)+
  geom_col(aes(y = average, x = regimen, 
               fill = average), alpha = 0.5) +
  geom_errorbar(aes(x = regimen,
                    ymin = low_95,
                    ymax = high_95)) +
  labs(x = "Vaccine Regimen", 
       y = "Average Death Count",
       title = "Death Counts by Vaccive Regimen") +
  theme_minimal()
