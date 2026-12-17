\name{plane_wave_reflection_coefficient}
\alias{plane_wave_reflection_coefficient}
\title{Plane wave reflection coefficient as a complex number.}
\description{Plane wave reflection coefficient as a complex number.}
\usage{plane_wave_reflection_coefficient(impedance, cos_angle)}
\arguments{
\item{impedance}{Number or numeric vector in SI units; see the README of the package.}
\item{cos_angle}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number (a complex number). A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{plane_wave_reflection_coefficient(1, 1)}
}
