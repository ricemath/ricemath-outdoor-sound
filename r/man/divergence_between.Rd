\name{divergence_between}
\alias{divergence_between}
\title{Geometric divergence between two distances in decibels.}
\description{Geometric divergence between two distances in decibels.}
\usage{divergence_between(reference_distance, distance)}
\arguments{
\item{reference_distance}{Number or numeric vector in SI units; see the README of the package.}
\item{distance}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{divergence_between(1, 1)}
}
