\name{ray_radius_of_curvature}
\alias{ray_radius_of_curvature}
\title{Ray radius of curvature in metres.}
\description{Ray radius of curvature in metres.}
\usage{ray_radius_of_curvature(sound_speed, gradient, launch_angle)}
\arguments{
\item{sound_speed}{Number or numeric vector in SI units; see the README of the package.}
\item{gradient}{Number or numeric vector in SI units; see the README of the package.}
\item{launch_angle}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{ray_radius_of_curvature(1, 1, 1)}
}
