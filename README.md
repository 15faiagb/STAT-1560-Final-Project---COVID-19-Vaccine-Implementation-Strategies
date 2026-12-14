# STAT-1560-Final-Project
## COVID-19-Vaccine-Implementation-Strategies
## Overview

This repository is centered around a function that synthesizes six different vaccine regimens in order to answer one culminating question: **Would vaccinating older adults first to reduce COVID mortality rates be more impactful than vaccinating higher contact younger adults first in efforts to flatten the case curve?** Through the simulated vaccine regimens, infection and mortality outcomes seek to examine which regimen has the greatest absolute benefit.  

## Packages Required 

The following packages are required to run the code in this repository: `contactsurveys`, `socialmixr`, `epidemics`, `tidyverse`, `wpp2024`, `dplyr`, `ggplot2`, `readxl`, `testthat`.

Install them once and they will load automatically:
```{r}
install.packages(c("contactsurveys", "socialmixr", "epidemics", "tidyverse", "wpp2024", "dplyr", "ggplot2", "readxl", "testthat"))
```

## Repository Structure
```
├── README.md <- provides a project overview and instructions on how to use a repository
├── .gitignore <- keeps data off of GitHub
├── vaccine_function.R <- defines vax_regime()
├── run_analysis.R <- calls vax_regime(), runs workflow, and saved to results.pdf
├── tests.R <- testthat tests to verify results
├── results/ results tables and visualizations 
```

## Short Demo/Basic Structure
```
contacts <- contact_matrix() #create simulated contacts
population <- population() #combine contacts information with population age info for population df
vax_implementation <- model_default() #simulates epidemic by age considering contacts
infections_vax <- epidemic_size() #simulates infections
expected_death_vax <- infections_vax * ifr_by_age$ifr #calculates deaths
```

### Data

- survey_load
  - A social contact data file that was the basis for UK population counts and contacts matrix creation
  - Source: https://doi.org/10.5281/zenodo.3874557
 
- covid2021reftables1.xlsx
  - An xls file containing mortality data for England and Wales (though not Scotland and Northern Ireland - limitation of project). Basis for infection fatality rates (IFRs).
  - Source: https://www.ons.gov.uk/peoplepopulationandcommunity/birthsdeathsandmarriages/deaths/datasets/deathsduetocovid19registeredinenglandandwales2020?utm_source

- ukpopestimatesmid2021on2021geographyfinal.xls
  - An xls file for UK population counts used along covid2021reftables1 to create IFRs.
  - Source: (2021) https://www.ons.gov.uk/Peoplepopulationandcommunity/Populationandmigration/Populationestimates/Datasets/Populationestimatesforukenglandandwalesscotlandandnorthernireland

### vaccine_function.R
Open the project's main folder in R, then run:

```
source("vaccine_function.R")
```

- R script file that:
  -   creates vax_regime(): function that sets up a simulation to examine vaccinating both one group only and groups in a specified order


### run_analysis.R
From the project's main folder:
```
source("run_analysis.R")
```

- R script file that:
  -   defines the simulation propulation
  -   creates a contact matrix
  -   defines mortality rates and infection fatality rates per age group
  -   creates an epidemic simulation when no vaccination regimens are in place
  -   creates 6 simulated vaccination regimens that differ in targeted ages/age sequences and projects infection and death rates for each
  -   combines regimens and calculates an expected infection and death rate per regimen
  -   loosely compares baseline and vaccine deaths
  -   bootstraps the contact matrix to add uncertainty and confidence intervals to infection and death outcomes
  -   summarizes and visualizes final results
  
### tests.R
- R script file that runs tests on code to maintain accuracy and confidence in results

From the project's main folder:

```
source("tests.R")
```
- `mortality_by_age` did not lose and death observation in the cleaning process
- `mortality_rates_uk` maintained population and death counts during cleaning process
- `vax_regime()` rejects various invalid inputs
- `oldest_first` starts vaccinating the oldest age group and only continues once to 2nd oldest age group when everyone from the old age group is vaccinated
- `working_first` starts vaccinating the highest working age group and only continues once to 2nd highest working age group when everyone from the highest working age group is vaccinated
- `vax_implementation` adheres to time constraints and does not produce NA values
- `vax_regime()`  group-specific rate of vaccination is 0 when efficacy is 0 and greater than or equal to 0 when efficacy is 1
- `vax_regime()` ends as expected
- Regimens with a sequential vaccine order like `oldest_first` behaves differently than a regimen that only vaccinates the first age group independently like `vax_oldest_sim`
- `ifr_by_age` does not calculate any deaths when ifr = 0

### Modeling Decisions and Assumptions
- **2021 metrics.** The epidemic metrics such as the transmission_rate, infectiousness_rate, and recovery_rate are derived from a paper from late 2021. In order to reduce confounding as much as possible, other variables such as population counts were also taken from a 2021 source. The only exception is the IFR, which was derived from a 2020 paper (still pre-vaccine numbers however).
- **England and Wales mortality.** Though the contact matrix and population is based on the entirety of the UK, the mortality metrics are based on an only England and Wales population.
- **365 day simulation.** The paper uses an 180 day model but in order to see the impacts oldest_first and working_first vaccine regimens, this simulation is over 365 days.
- **Efficacy option.** There is an option built into the function to change vaccine efficacy between 0 and 1. Though efficacy is set to 1 throughout this project to reduce dependent variable amount, future projects can readily simulate vaccine efficacy's effects on this population. 

### Results and Recommendation
Average infections remained the highest by a slight margin in the oldest_first vaccine regimen. This is logical because as older adults in the population with the fewest contacts in the population are vaccinated first, there is nothing slowing the transmission of disease in the higher contact younger age groups. The working_first vaccine regimen which targeted the age groups with the highest contacts, had the lowest average infection count. The oldest_first vaccine regimen had the largest count of deaths averted by an extremely large margin, in agreeance with the consensus found in the utilized papers. Taking this all into account, implementing the **oldest_first** regimen would most likely result in the greatest absolute benefit out of all the regimens. Though it would come with a slightly higher infection count, it would ultimately reduce the most adverse outcome, death, at such a greater degree. 

### References
Epiverse-TRACE. (n.d.). Scenario modelling for outbreak analytics with R: Summary and setup. https://epiverse-trace.github.io/tutorials-late/index.html#motivation

Levin, A. T., Hanage, W. P., Owusu-Boaitey, N., Cochran, K. B., Walsh, S. P., & Meyerowitz-Katz, G. (2020). Assessing the age specificity of infection fatality rates for COVID-19: Systematic review, meta-analysis, and public policy implications. European Journal of Epidemiology, 35(12), 1123–1138. https://doi.org/10.1007/s10654-020-00698-1
(for IFR caluculation)

Yang, C., Yang, Y., & Li, Y. (2021). Assessing vaccination priorities for different ages and age-specific vaccination strategies of COVID-19 using an SEIR modelling approach. PLOS ONE, 16(12), Article e0261236. https://doi.org/10.1371/journal.pone.0261236
(for epidemic simulation metrics)
