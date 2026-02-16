\name{read_config}
\alias{read_config}
\title{Read and validate a directory configuration file}
\usage{
read_config(config_path)
}
\arguments{
\item{config_path}{Character. Path to the YAML configuration file.}
}
\value{
A validated config list.
}
\description{
Reads a YAML configuration file and validates required fields, applying
defaults for optional fields.
}
