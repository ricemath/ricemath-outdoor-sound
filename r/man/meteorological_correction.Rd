\name{meteorological_correction}
\alias{meteorological_correction}
\title{Meteorological correction in decibels.}
\description{Meteorological correction in decibels.}
\usage{meteorological_correction(c0, source_height, receiver_height, distance)}
\arguments{
\item{c0}{Number or numeric vector in SI units; see the README of the package.}
\item{source_height}{Number or numeric vector in SI units; see the README of the package.}
\item{receiver_height}{Number or numeric vector in SI units; see the README of the package.}
\item{distance}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{meteorological_correction(1, 1, 1, 1)}
}
