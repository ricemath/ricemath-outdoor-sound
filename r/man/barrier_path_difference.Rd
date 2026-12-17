\name{barrier_path_difference}
\alias{barrier_path_difference}
\title{Signed path difference over a thin barrier edge.}
\description{Signed path difference over a thin barrier edge.}
\usage{barrier_path_difference(source, edge, receiver)}
\arguments{
\item{source}{Number or numeric vector in SI units; see the README of the package.}
\item{edge}{Number or numeric vector in SI units; see the README of the package.}
\item{receiver}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number. A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{barrier_path_difference(1, 1, 1)}
}
