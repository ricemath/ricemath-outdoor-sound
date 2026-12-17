\name{relaxation_frequency_oxygen}
\alias{relaxation_frequency_oxygen}
\title{Oxygen relaxation frequency in hertz.}
\description{Oxygen relaxation frequency in hertz.}
\usage{relaxation_frequency_oxygen(molar_concentration, pressure)}
\arguments{
\item{molar_concentration}{Number or numeric vector in SI units; see the README of the package.}
\item{pressure}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{relaxation_frequency_oxygen(1, 1)}
}
