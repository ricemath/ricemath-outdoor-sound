\name{molar_concentration_water_vapour}
\alias{molar_concentration_water_vapour}
\title{Water vapour molar concentration in percent.}
\description{Water vapour molar concentration in percent.}
\usage{molar_concentration_water_vapour(relative_humidity, temperature, pressure)}
\arguments{
\item{relative_humidity}{Number or numeric vector in SI units; see the README of the package.}
\item{temperature}{Number or numeric vector in SI units; see the README of the package.}
\item{pressure}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{molar_concentration_water_vapour(1, 1, 1)}
}
