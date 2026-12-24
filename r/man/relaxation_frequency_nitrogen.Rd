\name{relaxation_frequency_nitrogen}
\alias{relaxation_frequency_nitrogen}
\title{Nitrogen relaxation frequency in hertz.}
\description{Nitrogen relaxation frequency in hertz.}
\usage{relaxation_frequency_nitrogen(molar_concentration, temperature, pressure)}
\arguments{
\item{molar_concentration}{Number or numeric vector in SI units; see the README of the package.}
\item{temperature}{Number or numeric vector in SI units; see the README of the package.}
\item{pressure}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{relaxation_frequency_nitrogen(1, 1, 1)}
}
