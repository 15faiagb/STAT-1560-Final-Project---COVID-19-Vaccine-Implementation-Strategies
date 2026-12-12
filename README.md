# STAT-1560-Final-Project
## COVID-19-Vaccine-Implementation-Strategies
## Overview

This repository is centered around a function that synthesizes six different vaccine regimens in order to answer one culminating question: **Would vaccinating older adults first to reduce COVID mortality rates be more impactful than vaccinating higher contact younger adults first in efforts to flatten the case curve?** Through the simulated vaccine regimens, infection and mortality outcomes seek to examine which regimen has the greatest absolute benefit.  

## Packages Required 

The following packages are required to run the functions in this repository:

- contactsurveys
- socialmixr
- epidemics
- tidyverse
- wpp2024
- dplyr
- ggplot2
- readxl
- testthat

## Repository Structure

### README.MD

- This file, a markdown file explaining the repository, its structure, and the packages that are required to run it.

### Data

- survey_load
  - A social contact data file that was the basis for UK population counts and contacts matrix creation
 
- mortality_df
  - An xls file containing mortality data for England and Wales (though not Scotland and Northern Ireland - limitation of project). Basis for infectation fatality rates (IFRs).
  
- ons_population_raw
  - An xls file for UK population counts used along mortality_df to create IFRs.

###
