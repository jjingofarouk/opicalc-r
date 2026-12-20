\name{opicalc_client}
\alias{opicalc_client}
\alias{opicalc_search_drugs}
\alias{opicalc_drug}
\alias{opicalc_interaction}
\alias{opicalc_screen}
\alias{opicalc_compute}
\alias{opicalc_guidelines}
\alias{opicalc_usage}
\title{OpiCalc API client}
\description{Query structured drug data, interactions, calculators and guidelines.
Results are returned as R lists. Keep API keys outside source code.}
\usage{
opicalc_client(api_key = Sys.getenv("OPICALC_API_KEY"), .transport = NULL)
opicalc_search_drugs(client, query, limit = 10L)
opicalc_drug(client, slug, fields = character())
opicalc_interaction(client, first, second)
opicalc_screen(client, drugs)
opicalc_compute(client, id, inputs)
opicalc_guidelines(client, query, country = NULL)
opicalc_usage(client)
}
\arguments{
\item{api_key}{OpiCalc API key. Defaults to the OPICALC_API_KEY environment variable.}
\item{.transport}{Optional function for testing, accepting URL, method, headers and body and returning a list with status and body.}
\item{client}{An OpiCalc client.}
\item{query}{Search text.}
\item{limit}{Maximum number of drug search results, from 1 to 50.}
\item{slug}{Drug identifier.}
\item{fields}{Optional character vector of fields to retrieve.}
\item{first, second}{Drug names for an interaction check.}
\item{drugs}{Character vector of 2 to 20 drug names.}
\item{id}{Calculator identifier.}
\item{inputs}{Named list of calculator inputs.}
\item{country}{Optional guideline country filter.}
}
\value{The constructor returns a client. Other functions return a list decoded from the API response.}
\examples{
client <- opicalc_client("example-key", .transport = function(url, method, headers, body) {
  list(status = 200L, body = '{"example": true}')
})
opicalc_search_drugs(client, "amoxicillin")
}
