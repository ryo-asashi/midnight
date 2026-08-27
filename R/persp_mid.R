#' Perspective Plot of MID Effects
#'
#' @description
#' Visualizes the combined effect of two variables from a "mid" object using a 3D perspective plot.
#'
#' @details
#' This is an S3 method for the \code{persp()} generic that plots a sum of effects for a "mid" object.
#' The plotted effects are inferred from the \code{pair} argument.
#'
#' @param x a "mid" object, typically the result of \code{midr::interpret()}.
#' @param pair a character string or a character vector of length two specifying the variables to be plotted. \code{pair = "x*y"} plots the sum of the main effects and their interaction, \code{pair = "x+y"} plots the sum of the two main effects, and \code{pair = "x:y"} plots only the interaction effect. A character vector of length two (e.g., \code{c("x", "y")}) is treated as \code{"x+y"}.
#' @param resolution an integer or vector of two integers specifying the resolution of the evaluation grid for the x and y axes. Defaults to \code{c(50L, 50L)}.
#' @param ... additional arguments passed on to \code{graphics::persp()}.
#'
#' @examples
#' mid <- midr::interpret(mpg ~ wt * hp + factor(am), data = mtcars, lambda = .5)
#'
#' # Plot the sum of the main effects and their interaction
#' persp(mid, pair = "wt*hp", theta = 210, phi = 20)
#'
#' # Plot only the interaction effect
#' persp(mid, pair = "wt:hp", theta = 210, phi = 20)
#'
#' # Plot the additive main effects with a higher resolution
#' persp(mid, pair = "wt+hp", resolution = 100L, theta = 210, phi = 20)
#' @returns
#' \code{persp.mid()} invisibly returns the viewing transformation matrix.
#'
#' @seealso \code{\link[graphics]{persp}}, \code{\link[midr]{plot.mid}}
#'
#' @exportS3Method graphics::persp
#'
persp.mid <- function(
    x, pair, ..., resolution = c(50L, 50L)
  ) {
  if (length(resolution) == 1L)
    resolution <- rep(resolution, 2L)
  if (is.character(pair) && length(pair) == 1L) {
    if (grepl("\\*", pair)) {
      op <- "*"
      tags <- trimws(strsplit(pair, "\\*")[[1L]])
    } else if (grepl("\\+", pair)) {
      op <- "+"
      tags <- trimws(strsplit(pair, "\\+")[[1L]])
    } else if (grepl(":", pair)) {
      op <- ":"
      tags <- trimws(strsplit(pair, ":")[[1L]])
    } else {
      stop("'pair' string must contain one of the operators: '*', '+', or ':'")
    }
  } else if (is.character(pair) && length(pair) == 2L) {
    op <- "+"
    tags <- trimws(pair)
  } else {
    stop("'pair' must be a single character string or a character vector of length two")
  }
  if (length(tags) != 2L) {
    stop("could not correctly parse exactly two variables from the 'pair' argument")
  }
  xvar <- tags[1L]
  yvar <- tags[2L]
  terms <- c(
    if (op != ":") c(xvar, yvar),
    if (op != "+") c(paste0(xvar, ":", yvar), paste0(yvar, ":", xvar))
  )
  terms <- intersect(terms, midr::mid.terms(x))
  if (length(terms) == 0L) {
    warning(sprintf("no matching terms found for '%s': the plot will be flat", paste(pair, collapse = "")))
  }
  xenc <- x$encoders$main.effects[[xvar]] %||% x$encoders$interactions[[xvar]]
  if (is.null(xenc)) {
    stop(sprintf("'%s' can't be found in the object's encoders", xvar))
  }
  if (xnum <- xenc$type %in% c("linear", "constant")) {
    xrng <- range(attr(xenc$frame, "reps"))
    xval <- seq(xrng[1L], xrng[2L], length.out = resolution[1L])
  } else if (xenc$type == "factor") {
    xolv <- xenc$envir$olvs %||% attr(xenc$frame, "levels")
    xval <- rep(xolv, each = 2L)
  } else {
    xval <- NA
  }
  xlen <- length(xval)
  yenc <- x$encoders$main.effects[[yvar]] %||% x$encoders$interactions[[yvar]]
  if (is.null(yenc)) {
    stop(sprintf("'%s' can't be found in the object's encoders", yvar))
  }
  if (ynum <- yenc$type %in% c("linear", "constant")) {
    yrng <- range(attr(yenc$frame, "reps"))
    yval <- seq(yrng[1L], yrng[2L], length.out = resolution[2L])
  } else if (yenc$type == "factor") {
    yolv <- yenc$envir$olvs %||% attr(yenc$frame, "levels")
    yval <- rep(yolv, each = 2L)
  } else {
    yval <- NA
  }
  ylen <- length(yval)
  newdata <- expand.grid(xval, yval)
  names(newdata) <- c(xvar, yvar)
  z <- numeric(length = nrow(newdata))
  for (term in terms) {
    z <- z + midr::mid.effect(object = x, term, x = newdata)
  }
  z <- matrix(z, nrow = xlen, ncol = ylen)
  mar <- 0.499
  args <- list(...)
  args[["x"]] <- if (xnum) xval else rep(seq_len(xlen %/% 2L), each = 2L) + c(-mar, mar)
  args[["y"]] <- if (ynum) yval else rep(seq_len(ylen %/% 2L), each = 2L) + c(-mar, mar)
  args[["z"]] <- z
  args[["xlab"]] <- args[["xlab"]] %||% xvar
  args[["ylab"]] <- args[["ylab"]] %||% yvar
  args[["zlab"]] <- args[["zlab"]] %||% "mid"
  do.call(graphics::persp, args)
}
