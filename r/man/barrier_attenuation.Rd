\name{barrier_attenuation}
\alias{barrier_attenuation}
\title{Barrier attenuation with caller coefficients in decibels.}
\description{Barrier attenuation with caller coefficients in decibels.}
\usage{barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor)}
\arguments{
\item{path_difference}{Number or numeric vector in SI units; see the README of the package.}
\item{wavelength}{Number or numeric vector in SI units; see the README of the package.}
\item{c2}{Number or numeric vector in SI units; see the README of the package.}
\item{c3}{Number or numeric vector in SI units; see the README of the package.}
\item{meteorological_factor}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{barrier_attenuation(1, 1, 1, 1, 1)}
}
