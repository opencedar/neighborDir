\name{build_directory_data}
\alias{build_directory_data}
\title{Build all directory data from a Google Sheet}
\usage{
build_directory_data(config)
}
\arguments{
\item{config}{A validated config list (from \code{read_config()}).}
}
\value{
A named list with components:
\describe{
  \item{directory_entries}{Character vector of LaTeX strings for the
    alphabetical directory.}
  \item{street_entries}{Character vector of LaTeX strings for the street
    index.}
  \item{business_entries}{Character vector of LaTeX strings for the
    business directory.}
  \item{cross_references}{Character vector of cross-reference strings.}
  \item{raw_frame}{The fetched data frame from the Google Sheet.}
}
}
\description{
Runs the full data processing pipeline: fetches data from the Google Sheet,
builds sorted name frames, generates LaTeX strings for directory entries,
street index, business directory, and cross-references.
}
