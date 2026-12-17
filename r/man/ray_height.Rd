\name{ray_height}
\alias{ray_height}
\title{Ray height in metres.}
\description{Ray height in metres.}
\usage{ray_height(sound_speed, gradient, launch_angle, distance)}
\arguments{
\item{sound_speed}{Number or numeric vector in SI units; see the README of the package.}
\item{gradient}{Number or numeric vector in SI units; see the README of the package.}
\item{launch_angle}{Number or numeric vector in SI units; see the README of the package.}
\item{distance}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{ray_height(1, 1, 1, 1)}
}
