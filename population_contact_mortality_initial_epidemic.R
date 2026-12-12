#setting up base/initial population, contact, mortality and epidemic settings

#mostly from epiverse github
survey_files <- contactsurveys::download_survey(
  survey = "link",
  verbose = FALSE
)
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

#paper stats
COVID_base_model <- model_default(population_df,
                                  transmission_rate = 2.7/5.5,
                                  infectiousness_rate = 1/4,
                                  recovery_rate = 1/5.5,
                                  time_end = 180
)

COVID_base_model 


#cleaning mortality data  - limitation: only England and Wales
mortality_df <- read_excel("location.xlsx",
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
ons_population_raw <- read_excel("location.xls", sheet= "MYE2 - Persons", skip = 7)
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

# mortality rates by poulation
mortality_rates_uk <- mortality_by_age |> 
  select(age, deaths) |> 
  left_join(ons_population_clean, by = "age") |> 
  mutate(rates_by_100k = round(deaths / population * 1e5, 1))

mortality_rates_uk


#infections and deaths initial simulation 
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



#paper stats
COVID_base_inf <- model_default(population_initial_inf,
                                transmission_rate = 2.7/5.5,
                                infectiousness_rate = 1/4,
                                recovery_rate = 1/5.5,
                                time_end = 180
)

COVID_base_inf       

#infections by age group
infections_age <- epidemic_size(COVID_base_inf,
                                stage = 1,
                                time = 180,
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
