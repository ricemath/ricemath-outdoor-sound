\name{ground_attenuation_alternative}
\alias{ground_attenuation_alternative}
\title{Alternative ground attenuation in decibels.}
\description{Alternative ground attenuation in decibels.}
\usage{ground_attenuation_alternative(mean_height, distance)}
\arguments{
\item{mean_height}{Number or numeric vector in SI units; see the README of the package.}
\item{distance}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{ground_attenuation_alternative(1, 1)}
}
