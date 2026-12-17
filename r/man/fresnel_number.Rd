\name{fresnel_number}
\alias{fresnel_number}
\title{Dimensionless Fresnel number.}
\description{Dimensionless Fresnel number.}
\usage{fresnel_number(path_difference, wavelength)}
\arguments{
\item{path_difference}{Number or numeric vector in SI units; see the README of the package.}
\item{wavelength}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{fresnel_number(1, 1)}
}
