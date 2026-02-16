\name{new_directory_project}
\alias{new_directory_project}
\title{Create a new directory project}
\usage{
new_directory_project(
  path,
  org_name = "My Community",
  include_sample_sections = FALSE
)
}
\arguments{
\item{path}{Character. Path where the project directory will be created.}

\item{org_name}{Character. Organization name, used to customize the
config template. Default: "My Community".}

\item{include_sample_sections}{Logical. If TRUE, copies all default .tex
section files into the project's \code{sections/} subdirectory so the user
can edit them directly. Default: FALSE.}
}
\value{
The path to the created project directory, invisibly.
}
\description{
Scaffolds a project directory with a YAML configuration template,
image directory, and optional copies of the default static content
sections for customization.
}
