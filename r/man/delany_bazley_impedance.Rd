\name{delany_bazley_impedance}
\alias{delany_bazley_impedance}
\title{Delany and Bazley surface impedance as a complex number.}
\description{Delany and Bazley surface impedance as a complex number.}
\usage{delany_bazley_impedance(frequency, flow_resistivity)}
\arguments{
\item{frequency}{Number or numeric vector in SI units; see the README of the package.}
\item{flow_resistivity}{Number or numeric vector in SI units; see the README of the package.}
}
\value{A number (a complex number). A rejected input signals an error of class \code{ricemath_outdoorsound_error}.}
\examples{
\dontrun{delany_bazley_impedance(1, 1)}
}
