\name{getDirectory}
\alias{getDirectory}
\title{Fetch directory data from a Google Sheet}
\usage{
getDirectory(google_address)
}
\arguments{
\item{google_address}{Character. The full URL to the Google Sheet.}
}
\value{
A data frame (tibble) of the spreadsheet contents.
}
\description{
Downloads a publicly shared Google Sheet and returns it as a data frame.
The sheet must be accessible via a public sharing link (no authentication
required).
}
