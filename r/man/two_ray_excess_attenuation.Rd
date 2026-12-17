\name{two_ray_excess_attenuation}
\alias{two_ray_excess_attenuation}
\title{Two-ray excess attenuation in decibels.}
\description{Two-ray excess attenuation in decibels.}
\usage{two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection)}
\arguments{
\item{source_height}{Number or numeric vector in SI units; see the README of the package.}
\item{receiver_height}{Number or numeric vector in SI units; see the README of the package.}
\item{distance}{Number or numeric vector in SI units; see the README of the package.}
\item{wavenumber}{Number or numeric vector in SI units; see the README of the package.}
\item{reflection}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{two_ray_excess_attenuation(1, 1, 1, 1, 1)}
}
