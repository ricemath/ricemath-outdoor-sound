\name{receiver_level}
\alias{receiver_level}
\title{Receiver level from a power level and a list of attenuations in decibels.}
\description{Receiver level from a power level and a list of attenuations in decibels.}
\usage{receiver_level(sound_power_level, directivity_correction, attenuations)}
\arguments{
\item{sound_power_level}{Number or numeric vector in SI units; see the README of the package.}
\item{directivity_correction}{Number or numeric vector in SI units; see the README of the package.}
\item{attenuations}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{receiver_level(1, 1, 1)}
}
