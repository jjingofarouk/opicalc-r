# OpiCalc R client

An R client for structured drug data, interaction screening, supported clinical calculator computations and guideline search. API access and quotas depend on your OpiCalc plan.

## Install

Install from R-universe.

```r
install.packages("opicalc", repos = c("https://jjingofarouk.r-universe.dev", "https://cloud.r-project.org"))
```

Create an API key at [OpiCalc Developers](https://www.opicalc.com/developers/sandbox?utm_source=github&utm_medium=developer_referral&utm_campaign=r_integration&utm_content=readme#dashboard) and set `OPICALC_API_KEY` in your environment. Keep it out of source control and shared notebooks.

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

[OpiCalc R setup guide](https://www.opicalc.com/developers/integrations/r?utm_source=github&utm_medium=repository&utm_campaign=r_integration&utm_content=readme)
