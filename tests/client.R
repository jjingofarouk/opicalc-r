library(opicalc)
calls <- new.env(parent = emptyenv())
fake <- function(url, method, headers, body) {
  calls$url <- url
  calls$method <- method
  calls$headers <- headers
  calls$body <- body
  list(status = 200L, body = '{"ok":true}')
}
client <- opicalc_client("test-key", .transport = fake)
stopifnot(isTRUE(opicalc_search_drugs(client, "a b")$ok))
stopifnot(grepl("q=a%20b", calls$url, fixed = TRUE),
          identical(unname(calls$headers["Authorization"]), "Bearer test-key"))
opicalc_drug(client, "amoxicillin", c("dosing", "warnings"))
stopifnot(grepl("/drugs/amoxicillin", calls$url, fixed = TRUE))
opicalc_interaction(client, "warfarin", "aspirin")
stopifnot(grepl("drug1=warfarin", calls$url, fixed = TRUE))
opicalc_screen(client, c("warfarin", "aspirin"))
stopifnot(identical(calls$method, "POST"), grepl('"drugs":\\[', calls$body))
opicalc_compute(client, "egfr-ckd-epi-2021", list(age_years = 58))
stopifnot(grepl('"calculator":"egfr-ckd-epi-2021"', calls$body, fixed = TRUE))
opicalc_guidelines(client, "hypertension", "uganda")
stopifnot(grepl("/guidelines?", calls$url, fixed = TRUE))
opicalc_usage(client)
stopifnot(inherits(try(opicalc_client("bad\nkey"), silent = TRUE), "try-error"),
          inherits(try(opicalc_drug(client, "../escape"), silent = TRUE), "try-error"),
          inherits(try(opicalc_screen(client, "one"), silent = TRUE), "try-error"))
failure <- opicalc_client("test", .transport = function(...) list(status = 429L, body = "{}"))
stopifnot(inherits(try(opicalc_usage(failure), silent = TRUE), "try-error"))
stopifnot(!any(grepl("test-key", capture.output(print(client)), fixed = TRUE)))
