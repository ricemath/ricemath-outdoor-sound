\name{shadow_zone_distance}
\alias{shadow_zone_distance}
\title{Distance to the start of a shadow zone in metres.}
\description{Distance to the start of a shadow zone in metres.}
\usage{shadow_zone_distance(source_height, receiver_height, sound_speed, gradient)}
\arguments{
\item{source_height}{Number or numeric vector in SI units; see the README of the package.}
\item{receiver_height}{Number or numeric vector in SI units; see the README of the package.}
\item{sound_speed}{Number or numeric vector in SI units; see the README of the package.}
\item{gradient}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{shadow_zone_distance(1, 1, 1, 1)}
}
