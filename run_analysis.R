survey_files <- contactsurveys::download_survey(
  survey = "link_to.survey",
  verbose = FALSE
)


#mostly from epiverse github
survey_load <- socialmixr::load_survey(files = survey_files)
levels(survey_load$participants$country)

data(popAge1dt, package = "wpp2024")

#making contacts matrix
uk_age_pop <- popAge1dt |> 
  filter(name == "United Kingdom",
         year == 2021) |> 
  select(lower.age.limit = age, 
         population = pop) |> 
  mutate(population = population * 1000)

contacts_by_age <- socialmixr::contact_matrix(
  survey = survey_load,
  countries = "United Kingdom",
  age_limits = c(0, 20, 40, 60),
  symmetric = TRUE,
  survey_pop = uk_age_pop
)

contacts_df <- contacts_by_age$matrix
demography_vector <- contacts_by_age$demography$population

contacts_df
demography_vector


#base model where everyone is only susceptible 
initial_condition_base <- matrix(c(1, 0, 0, 0, 0,
                                   1, 0, 0, 0, 0,
                                   1, 0, 0, 0, 0,
                                   1, 0, 0, 0, 0
),
nrow = 4,
byrow = TRUE,
dimnames = list(
  c("0-19", "20-39", "40-59", "60+"),
  c("S", "E", "I", "R", "V")
))

#making population matrix
population_df <- epidemics::population(
  name = "United Kingdom",
  contact_matrix = contacts_df,
  demography_vector = demography_vector,
  initial_conditions = initial_condition_base
)

population_df

#paper stats to set up baseline model before vaccination
COVID_base_model <- model_default(population_df,
                                  transmission_rate = 2.7/5.5,
                                  infectiousness_rate = 1/4,
                                  recovery_rate = 1/5.5,
                                  time_end = 365
)

COVID_base_model 


#cleaning mortality data  - limitation: only England and Wales
mortality_df <- read_excel("covid2021reftables1.xlsx",
                           sheet = "2a",
                           skip = 5)

mortality_df_clean <- mortality_df |> 
  select(year = 1, country = 2, age = 3, deaths = 4, rate = 5) |>
  filter(year == 2021,
         country == "England and Wales",
         age != "All ages") |> 
  mutate(age = case_when(
    age %in% c("Under 1", "1 to 4", "5 to 9", "10 to 14", "15 to 19") ~ "0-19",
    age %in% c("20 to 24", "25 to 29", "30 to 34", "35 to 39") ~ "20-39",
    age %in% c("40 to 44","45 to 49", "50 to 54", "55 to 59") ~ "40-59",
    age %in% c("60 to 64", "65 to 69", "70 to 74", "75 to 79",
               "80 to 84", "85 to 89", "90 and over") ~ "60+",
    TRUE ~ NA_character_
    
  ))


mortality_df_clean <- mortality_df_clean |> 
  mutate(rate = as.numeric(rate))

mortality_df_clean |> 
  filter(is.na(age))

mortality_by_age <- mortality_df_clean |> 
  group_by(age) |> 
  summarize(deaths = sum(deaths, na.rm = TRUE),
            mean_rate = mean(rate, na.rm = TRUE),
            .groups = "drop")

mortality_by_age


#adding mortality rates
ons_population_raw <- read_excel("ukpopestimatesmid2021on2021geographyfinal.xls", 
                                 sheet= "MYE2 - Persons",
                                 skip = 7)
ons_population_raw

ons_population_clean <- ons_population_raw |> 
  filter(Name == "ENGLAND AND WALES") |> 
  select(-"Code", -"Name", -"Geography", -"All ages") |> 
  pivot_longer(everything(),
               names_to = "age",
               values_to = "population") |> 
  mutate(age = case_when(age == "90+" ~ 90,
                         .default = as.numeric(age)),
         age_groups = case_when(age < 20 ~ "0-19",
                                age < 40 ~ "20-39",
                                age < 60 ~ "40-59",
                                TRUE ~ "60+"),
         ifr = 10^(-3.27 + 0.0524 * age) / 100) |>
  group_by(age = age_groups) |> 
  summarize(ifr = weighted.mean(ifr, population),
            population = sum(population),
            .groups = "drop")

ons_population_clean

#ifr model
ifr_by_age <- ons_population_clean |> 
  select(age, ifr)
ifr_by_age

# mortality rates by population
mortality_rates_uk <- mortality_by_age |> 
  select(age, deaths) |> 
  left_join(ons_population_clean, by = "age") |> 
  mutate(rates_by_100k = round(deaths / population * 1e5, 1))

mortality_rates_uk


#infections and deaths initial baseline simulation 
initial_infect <- matrix(c(0.999, 0, 0.001, 0, 0,
                           0.999, 0, 0.001, 0, 0,
                           0.999, 0, 0.001, 0, 0,
                           0.999, 0, 0.001, 0, 0
),
nrow = 4,
byrow = TRUE,
dimnames = list(
  c("0-19", "20-39", "40-59", "60+"),
  c("S", "E", "I", "R", "V")
))

population_initial_inf <- epidemics::population(
  name = "United Kingdom",
  contact_matrix = contacts_df,
  demography_vector = demography_vector,
  initial_conditions = initial_infect
)

population_initial_inf



#used paper stats
COVID_base_inf <- model_default(population_initial_inf,
                                transmission_rate = 2.7/5.5,
                                infectiousness_rate = 1/4,
                                recovery_rate = 1/5.5,
                                time_end = 365
)

COVID_base_inf       

#infections by age group
infections_age <- epidemic_size(COVID_base_inf,
                                stage = 1,
                                time = 365,
                                by_group = TRUE,
                                include_deaths = FALSE,
                                simplify = TRUE
)
infections_age


#infections by ifr = expected deaths
expected_death <- ifr_by_age |> 
  mutate(expected_death = c(2.143721e-05 * 15028573,
                            2.427453e-04	*	16299662, 	
                            2.703530e-03	*	15578211, 
                            5.488640e-02 * 12051328))

expected_death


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
  time_end =  matrix(c(0, 0, 0, 365),
                     nrow = 4,
                     ncol = 1)
)
vax_oldest

COVID_oldest_vax <- model_default(population_initial_inf,
                                  transmission_rate = 2.7/5.5,
                                  infectiousness_rate = 1/4,
                                  recovery_rate = 1/5.5,
                                  vaccination = vax_oldest,
                                  time_end = 365
)
COVID_oldest_vax

total_infect_oldest <- epidemic_size(COVID_oldest_vax,
                                     stage = 1,
                                     time = 365,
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
  time_end =  matrix(c(0, 0, 365, 0),
                     nrow = 4,
                     ncol = 1)
)
vax_40_59

COVID_40_59_vax <- model_default(population_initial_inf,
                                 transmission_rate = 2.7/5.5,
                                 infectiousness_rate = 1/4,
                                 recovery_rate = 1/5.5,
                                 vaccination = vax_40_59,
                                 time_end = 365
)
COVID_40_59_vax

total_infect_40_59 <- epidemic_size(COVID_40_59_vax,
                                    stage = 1,
                                    time = 365,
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
  time_end =  matrix(c(0, 365, 0, 0),
                     nrow = 4,
                     ncol = 1)
)
vax_20_39

COVID_20_39_vax <- model_default(population_initial_inf,
                                 transmission_rate = 2.7/5.5,
                                 infectiousness_rate = 1/4,
                                 recovery_rate = 1/5.5,
                                 vaccination = vax_20_39,
                                 time_end = 365
)
COVID_20_39_vax

total_infect_20_39 <- epidemic_size(COVID_20_39_vax,
                                    stage = 1,
                                    time = 365,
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
  time_end =  matrix(c(365, 0, 0, 0),
                     nrow = 4,
                     ncol = 1)
)
vax_0_19

COVID_0_19_vax <- model_default(population_initial_inf,
                                transmission_rate = 2.7/5.5,
                                infectiousness_rate = 1/4,
                                recovery_rate = 1/5.5,
                                vaccination = vax_0_19,
                                time_end = 365
)
COVID_0_19_vax

total_infect_0_19 <- epidemic_size(COVID_0_19_vax,
                                   stage = 1,
                                   time = 365,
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
                           total_days = 365)
working_first <- vax_regime(c(2, 3, 4, 1),
                            pop_by_age = pop_by_age, 
                            daily_doses = daily_doses, 
                            efficacy = 1, 
                            start_day = 1,
                            total_days = 365)



vax_sims <- list(vax_0_19_sim,
                 vax_20_39_sim,
                 vax_40_59_sim,
                 vax_oldest_sim,
                 oldest_first,
                 working_first
                 
)

vax_sims

#updated model of no vaccinations
no_vax_baseline <- COVID_base_model

vax_implementation <- lapply(vax_sims, function(vax_regime){
  epidemics::model_default(
    population_initial_inf,
    transmission_rate = 2.7/5.5,
    infectiousness_rate = 1/4,
    recovery_rate = 1/5.5,
    vaccination = vax_regime,
    time_end = 365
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
    time = 365,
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


#bootstrapping contact matrix for confidence intervals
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
      time_end = 365
    )
    
  }
}



#bootstrapped vaccine death and infection rates

#infections by age group
infections_vax_uncertain <- vector("list", n_sims)

for (i in seq_len(n_sims)) {
  infections_vax_uncertain[[i]] <- vector("list", length(vax_sims))
  
  for (j in seq_along(vax_sims)) {
    
    infections_vax_uncertain[[i]][[j]] <- epidemic_size(
      vax_implementation_uncertain[[i]][[j]],
      time = 365,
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
                                           average_deaths = 
                                             mean_prevented_deaths_uncertain,
                                           low_95 = below_95,
                                           high_95 = above_95)

sum_uncertain_deaths_results


#visualizations / summarizing results

#key summary tables
sum_uncertain_inf_results$regimen <- 
  factor(sum_uncertain_inf_results$regimen,
         levels = c(1, 2, 3, 4, 5, 6),
         labels = c("vax_0_19",
                    "vax_20_39",
                    "vax_40_59",
                    "vax_oldest",
                    "oldest_first",
                    "working_first")
         
  )
sum_uncertain_inf_results


sum_uncertain_deaths_results$regimen <- 
  factor(sum_uncertain_deaths_results$regimen,
         levels = c(1, 2, 3, 4, 5, 6),
         labels = c("vax_0_19",
                    "vax_20_39",
                    "vax_40_59",
                    "vax_oldest",
                    "oldest_first",
                    "working_first")
         
  )
sum_uncertain_deaths_results




#epidemic curve - infections
infect_by_day <- data.frame()
for (i in seq_len(n_sims)) {
  for (j in seq_along(vax_sims)){
    x <- vax_implementation_uncertain[[i]][[j]] |> 
      filter(compartment == "infectious") |> 
      group_by(time) |> 
      summarize(infections = sum(value),
                .groups = "drop") |> 
      mutate(simulation = i,
             regimen = j)
    
    infect_by_day <- bind_rows(infect_by_day, x)
    
  }
}
infect_by_day_avg <- infect_by_day |> 
  group_by(regimen, time) |> 
  summarize(mean_infections = mean(infections),
            .groups = "drop")

infect_by_day_avg$regimen <- 
  factor(infect_by_day_avg$regimen,
         levels = c(1, 2, 3, 4, 5, 6),
         labels = c("vax_0_19",
                    "vax_20_39",
                    "vax_40_59",
                    "vax_oldest",
                    "oldest_first",
                    "working_first")
         
  )

ggplot(infect_by_day_avg) +
  geom_line(aes(y = mean_infections, x = time, 
                color = factor(regimen))) +
  labs(x = "Time in Days", 
       y = "Average Infection Count",
       color = "Regimen",
       title = "Epidemic Infection Outlooks by Vaccine Regimen") +
  theme_minimal()




#epidemic curve - averted deaths
deaths_by_day <- data.frame()
for (i in seq_len(n_sims)) {
  for (j in seq_along(vax_sims)){
    
    vax_implementation_uncertain[[i]][[j]] <- 
      vax_implementation_uncertain[[i]][[j]] |> 
      mutate(age = factor(demography_group, levels = 
                            c("[0,20)", "[20,40)", "[40,60)", "[60,Inf)"),
                          labels = 
                            c("0-19", "20-39", "40-59", "60+")))
    
    x <- vax_implementation_uncertain[[i]][[j]] |> 
      filter(compartment == "infectious") |> 
      left_join(ifr_by_age, by = "age") |> 
      mutate(expected_death = value * ifr) |> 
      group_by(time) |> 
      summarize(expected_death = sum(expected_death, na.rm = TRUE),
                .groups = "drop") |> 
      mutate(simulation = i,
             regimen = j)
    
    deaths_by_day <- bind_rows(deaths_by_day, x)
    
  }
}
deaths_by_day_avg <- deaths_by_day |> 
  group_by(regimen, time) |> 
  summarize(mean_deaths = mean(expected_death),
            .groups = "drop")

deaths_by_day_avg$regimen <- 
  factor(deaths_by_day_avg$regimen,
         levels = c(1, 2, 3, 4, 5, 6),
         labels = c("vax_0_19",
                    "vax_20_39",
                    "vax_40_59",
                    "vax_oldest",
                    "oldest_first",
                    "working_first")
         
  )

ggplot(deaths_by_day_avg) +
  geom_line(aes(y = mean_deaths, x = time, 
                color = factor(regimen))) +
  labs(x = "Time in Days", 
       y = "Average Expected Death Counts",
       color = "Regimen",
       title = "Epidemic Death Outlooks by Vaccine Regimen") +
  theme_minimal()




#infections and deaths bar charts
ggplot(sum_uncertain_inf_results)+
  geom_col(aes(y = average_infect, x = regimen, 
               fill = average_infect), alpha = 0.5) +
  geom_errorbar(aes(x = regimen,
                    ymin = low_95,
                    ymax = high_95)) +
  scale_y_continuous(labels = scales::label_number(
    scale = 1e-6,
    suffix = "M"
  )) +
  labs(x = "Vaccine Regimen", 
       y = "Average Infection Count",
       title = "Infection Counts by Vaccine Regimen") +
  theme_minimal()

ggplot(sum_uncertain_deaths_results)+
  geom_col(aes(y = average_deaths, x = regimen, 
               fill = average_deaths), alpha = 0.5) +
  geom_errorbar(aes(x = regimen,
                    ymin = low_95,
                    ymax = high_95)) +
  labs(x = "Vaccine Regimen", 
       y = "Average Prevented Death Count",
       title = "Prevented Death Counts by Vaccine Regimen") +
  theme_minimal()
