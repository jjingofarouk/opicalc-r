# Fixed API origin prevents accidentally sending credentials to another host.
opicalc_client <- function(api_key = Sys.getenv("OPICALC_API_KEY"), .transport = NULL) {
  if (!is.character(api_key) || length(api_key) != 1L || is.na(api_key) ||
      !nzchar(trimws(api_key)) || grepl("\r", api_key, fixed = TRUE) || grepl("\n", api_key, fixed = TRUE)) {
    stop("A valid OpiCalc API key is required.", call. = FALSE)
  }
  if (!is.null(.transport) && !is.function(.transport)) stop("Invalid transport.")
  structure(list(key = trimws(api_key), transport = .transport), class = "opicalc_client")
}

encode_query <- function(query) {
  if (!length(query)) return("")
  encode <- function(x) utils::URLencode(as.character(x), reserved = TRUE, repeated = TRUE)
  paste0("?", paste(vapply(names(query), encode, ""), "=",
                    vapply(query, encode, ""), sep = "", collapse = "&"))
}

http_request <- function(url, method, headers, body) {
  handle <- curl::new_handle(followlocation = FALSE, timeout = 15,
                             ssl_verifypeer = TRUE, ssl_verifyhost = 2L)
  curl::handle_setheaders(handle, .list = headers)
  if (identical(method, "POST")) {
    curl::handle_setopt(handle, post = TRUE, postfields = body)
  }
  response <- curl::curl_fetch_memory(url, handle = handle)
  list(status = response$status_code, body = rawToChar(response$content))
}

request <- function(client, method, path, query = list(), body = NULL) {
  if (!inherits(client, "opicalc_client")) stop("Expected an OpiCalc client.")
  url <- paste0("https://www.opicalc.com/api/v1", path, encode_query(query))
  headers <- c(Accept = "application/json", Authorization = paste("Bearer", client$key))
  encoded <- NULL
  if (!is.null(body)) {
    headers <- c(headers, "Content-Type" = "application/json")
    encoded <- jsonlite::toJSON(body, auto_unbox = TRUE, null = "null")
  }
  transport <- if (is.null(client$transport)) http_request else client$transport
  response <- transport(url, method, headers, encoded)
  if (response$status < 200L || response$status >= 300L) {
    stop(sprintf("OpiCalc request failed (HTTP %d).", response$status), call. = FALSE)
  }
  jsonlite::fromJSON(response$body, simplifyVector = FALSE)
}

resource_id <- function(x) {
  if (!is.character(x) || length(x) != 1L || is.na(x) ||
      nchar(x) > 120L || !grepl("^[a-z0-9][a-z0-9-]*$", x)) stop("Invalid resource identifier.")
  x
}

scalar_text <- function(x) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(trimws(x))) stop("Expected nonempty text.")
  x
}

opicalc_search_drugs <- function(client, query, limit = 10L) {
  if (length(limit) != 1L || !is.numeric(limit) || is.na(limit) || limit < 1 || limit > 50 || limit != floor(limit)) stop("Invalid limit.")
  request(client, "GET", "/drugs/search", list(q = scalar_text(query), limit = limit))
}
opicalc_drug <- function(client, slug, fields = character()) {
  query <- if (length(fields)) list(fields = paste(fields, collapse = ",")) else list()
  request(client, "GET", paste0("/drugs/", resource_id(slug)), query)
}
opicalc_interaction <- function(client, first, second) {
  request(client, "GET", "/drugs/interactions", list(drug1 = scalar_text(first), drug2 = scalar_text(second)))
}
opicalc_screen <- function(client, drugs) {
  if (!is.character(drugs) || length(drugs) < 2L || length(drugs) > 20L ||
      anyNA(drugs) || any(!nzchar(trimws(drugs)))) stop("Provide 2 to 20 drug names.")
  request(client, "POST", "/drugs/interactions/batch", body = list(drugs = as.list(drugs)))
}
opicalc_compute <- function(client, id, inputs) {
  if (!is.list(inputs) || is.null(names(inputs)) || any(!nzchar(names(inputs)))) stop("Inputs must be a named list.")
  request(client, "POST", "/calculators/compute", body = list(calculator = resource_id(id), inputs = inputs))
}
opicalc_guidelines <- function(client, query, country = NULL) {
  params <- list(q = scalar_text(query))
  if (!is.null(country)) params$country <- scalar_text(country)
  request(client, "GET", "/guidelines", params)
}
opicalc_usage <- function(client) request(client, "GET", "/usage")

print.opicalc_client <- function(x, ...) {
  cat("<OpiCalc client>\n")
  invisible(x)
}
