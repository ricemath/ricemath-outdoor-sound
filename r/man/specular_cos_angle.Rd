\name{specular_cos_angle}
\alias{specular_cos_angle}
\title{Cosine of the specular reflection angle.}
\description{Cosine of the specular reflection angle.}
\usage{specular_cos_angle(source_height, receiver_height, distance)}
\arguments{
\item{source_height}{Number or numeric vector in SI units; see the README of the package.}
\item{receiver_height}{Number or numeric vector in SI units; see the README of the package.}
\item{distance}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{specular_cos_angle(1, 1, 1)}
}
