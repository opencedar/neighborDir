\name{render_directory}
\alias{render_directory}
\title{Render a community directory PDF}
\usage{
render_directory(
  project_dir = ".",
  config_path = NULL,
  output_file = NULL,
  output_dir = NULL
)
}
\arguments{
\item{project_dir}{Character. Path to the project directory containing
\code{_directory.yml} and image assets. Default: current working directory.}

\item{config_path}{Character. Path to the YAML config file. If NULL,
looks for \code{_directory.yml} in \code{project_dir}. Default: NULL.}

\item{output_file}{Character. Name of the output PDF file. If NULL,
uses the value from config. Default: NULL.}

\item{output_dir}{Character. Directory for the output PDF. If NULL,
uses \code{project_dir}. Default: NULL.}
}
\value{
The path to the rendered PDF, invisibly.
}
\description{
Reads the configuration, fetches data from the Google Sheet, processes it,
and renders a PDF directory using the package's R Markdown template.
}
