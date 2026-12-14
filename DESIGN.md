### Input/Output Diagram
```mermaid
---
config:
  theme : neutral
---
flowchart TD
A[Input: survey_load.xls]
A --> B[Load into R + clean into UK, 2021, age boundaries]
B --> C[create initial epidemic conditions and model]
D[Input: mortality_df.xls]
D --> E[Load into R + clean into age boundaries, 2021, England and Wales]
F[Input: ons_population_raw.xls]
F --> G[Load into R + clean into age boundaries, England and Wales, calculated IFR]
E --> H["Combine datasets"]
G --> H
H --> I["Infection and death counts from base epidemic model sim"]
C --> I
I --> J[Run sim with vaccination factors introduced by age]
J --> K[Infection and death counts from vaccine sim by age]
K --> L[Combine age specific simulations into function  to simulate epidemic over multiple days]
L --> M[Summarize infection and mortality rates by vaccination approach]
M --> N[Bootstrap contacts matrix and run vaccination simulation over multiple days]
N --> O[Summarize average infection and mortality rates by vaccination approach]
O --> P[Summarized and visualized final results]
```

### Code Review Questions

1. Is the code well-labeled and easy to follow/logical?
2. How do I make my Github more comprehensive and easy to navigate?
3. Are my checks/tests successful in building confidence in the results and where should I focus on adding more?
