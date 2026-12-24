\name{path_length_difference}
\alias{path_length_difference}
\title{Path length difference between direct and reflected path in metres.}
\description{Path length difference between direct and reflected path in metres.}
\usage{path_length_difference(source_height, receiver_height, distance)}
\arguments{
\item{source_height}{Number or numeric vector in SI units; see the README of the package.}
\item{receiver_height}{Number or numeric vector in SI units; see the README of the package.}
\item{distance}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{path_length_difference(1, 1, 1)}
}
