\name{finite_line_source_level}
\alias{finite_line_source_level}
\title{Finite line source level in decibels.}
\description{Finite line source level in decibels.}
\usage{finite_line_source_level(sound_power_level, distance, start, end)}
\arguments{
\item{sound_power_level}{Number or numeric vector in SI units; see the README of the package.}
\item{distance}{Number or numeric vector in SI units; see the README of the package.}
\item{start}{Number or numeric vector in SI units; see the README of the package.}
\item{end}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{finite_line_source_level(1, 1, 1, 1)}
}
