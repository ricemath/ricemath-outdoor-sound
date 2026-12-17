\name{a_weighted_level}
\alias{a_weighted_level}
\title{A-weighted level from band levels and corrections in decibels.}
\description{A-weighted level from band levels and corrections in decibels.}
\usage{a_weighted_level(band_levels, a_corrections)}
\arguments{
\item{band_levels}{Number or numeric vector in SI units; see the README of the package.}
\item{a_corrections}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{a_weighted_level(1, 1)}
}
