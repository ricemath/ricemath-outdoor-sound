\name{point_source_level}
\alias{point_source_level}
\title{Point source level in decibels.}
\description{Point source level in decibels.}
\usage{point_source_level(sound_power_level, directivity_factor, distance)}
\arguments{
\item{sound_power_level}{Number or numeric vector in SI units; see the README of the package.}
\item{directivity_factor}{Number or numeric vector in SI units; see the README of the package.}
\item{distance}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{point_source_level(1, 1, 1)}
}
