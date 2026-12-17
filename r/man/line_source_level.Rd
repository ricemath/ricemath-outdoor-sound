\name{line_source_level}
\alias{line_source_level}
\title{Infinite line source level in decibels.}
\description{Infinite line source level in decibels.}
\usage{line_source_level(sound_power_level, distance)}
\arguments{
\item{sound_power_level}{Number or numeric vector in SI units; see the README of the package.}
\item{distance}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{line_source_level(1, 1)}
}
