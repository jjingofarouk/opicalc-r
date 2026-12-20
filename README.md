# OpiCalc R client

An R client for structured drug data, interaction screening, supported clinical calculator computations and guideline search. API access and quotas depend on your OpiCalc plan.

## Install

Until a registry release is accepted, install the tagged source with remotes.

```r
install.packages("remotes")
remotes::install_github("jjingofarouk/opicalc-r@v1.0.0")
```

Create an API key at [OpiCalc Developers](https://www.opicalc.com/developers) and set `OPICALC_API_KEY` in your environment. Keep it out of source control and shared notebooks.

```r
library(opicalc)
client <- opicalc_client()
opicalc_search_drugs(client, "amoxicillin")
opicalc_drug(client, "amoxicillin", fields = c("dosing", "warnings"))
opicalc_interaction(client, "warfarin", "aspirin")
opicalc_screen(client, c("warfarin", "aspirin"))
opicalc_compute(client, "egfr-ckd-epi-2021",
                list(creatinine_mg_dl = 1.2, age_years = 58, sex = "female"))
opicalc_guidelines(client, "hypertension", country = "uganda")
opicalc_usage(client)
```

Responses are lists. The client raises an error for unsuccessful HTTP responses. Examples use synthetic inputs. Clinical outputs require appropriate professional review.

[API documentation](https://www.opicalc.com/developers/docs) · [Contact](mailto:hello@opicalc.com)
