### Input/Output Diagram
``` mermaid ```
Flowchart TD
A[Input: survey_load.xls] --> B[Load into R + clean into UK, 2021, age boundaries]
B --> C[create initial epidemic conditions and model]
D[Input: mortality_df.xls] --> E[Load into R + clean into age boundaries, 2021, England and Wales]
F[Input: ons_population_raw.xls] --> G[Load into R + clean into age boundaries, England and Wales, calculated IFR]
E --> H["Combine datasets"]
G --> H

### Code Review Questions

1. Is the code well-labeled and easy to follow/logical?
2. How do I make my Github more comprehensive and easy to navigate?
3. Are my checks/tests successful in building confidence in the results and where should I focus on adding more?
