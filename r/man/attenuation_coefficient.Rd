\name{attenuation_coefficient}
\alias{attenuation_coefficient}
\title{Atmospheric attenuation coefficient in dB/m.}
\description{Atmospheric attenuation coefficient in dB/m.}
\usage{attenuation_coefficient(frequency, temperature, relative_humidity, pressure)}
\arguments{
\item{frequency}{Number or numeric vector in SI units; see the README of the package.}
\item{temperature}{Number or numeric vector in SI units; see the README of the package.}
\item{relative_humidity}{Number or numeric vector in SI units; see the README of the package.}
\item{pressure}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{attenuation_coefficient(1, 1, 1, 1)}
}
