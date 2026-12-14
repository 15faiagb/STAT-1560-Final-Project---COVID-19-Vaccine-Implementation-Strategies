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
├── run_analysis.R <- calls vax_regime() and saves results to results/
├── tests.R <- testthat tests to verify results
├── results/ results tables and visualizations 
```
### Data

- survey_load
  - A social contact data file that was the basis for UK population counts and contacts matrix creation
  - Source: https://doi.org/10.5281/zenodo.3874557
 
- covid2021reftables1.xlsx
  - An xls file containing mortality data for England and Wales (though not Scotland and Northern Ireland - limitation of project). Basis for infection fatality rates (IFRs).
  - Source: https://www.ons.gov.uk/peoplepopulationandcommunity/birthsdeathsandmarriages/deaths/datasets/deathsduetocovid19registeredinenglandandwales2020?utm_source

  
- ukpopestimatesmid2021on2021geographyfinal.xls
  - An xls file for UK population counts used along mortality_df to create IFRs.
  - Source: (2021) https://www.ons.gov.uk/Peoplepopulationandcommunity/Populationandmigration/Populationestimates/Datasets/Populationestimatesforukenglandandwalesscotlandandnorthernireland

### vaccine_function.R

- R script file that:
  -   creates vax_regime(): function that sets up a simulation to examine vaccinating both one group only and groups in a specified order


### run_analysis.R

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
- R script file that:
  -   runs tests on code to maintain accuracy and confidence in results

### Preliminary Results
Overall, vaccinating the oldest population first had the greatest absolute benefit in reducing deaths from the simulated COVID-19 epidemic
