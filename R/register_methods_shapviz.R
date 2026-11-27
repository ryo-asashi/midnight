# R/register_methods_shapviz.R

#' Calculate MID-Derived Shapley Values
#'
#' @description
#' \code{shapviz.mid()} is an S3 method for the \code{shapviz::shapviz()} generic, which calculates MID-derived Shapley values from a fitted MID model.
#' This method is dynamically registered when the \strong{shapviz} package is loaded.
#'
#' @details
#' The function calculates MID-derived Shapley values by attributing the contribution of each component function to its respective variables as follows:
#' first, each main effect is fully attributed to its corresponding variable; and
#' then, each second-order interaction effect is split equally between the two variables involved.
#'
#' @param object a "mid" object.
#' @param data a data frame containing the observations for which to calculate MID-derived Shapley values.
#'
#' @returns
#' An object of class "shapviz".
#'
#' @method shapviz mid
#'
shapviz.mid <- function(object, data = NULL) {
  if (is.null(data)) {
    data <- model_data(object, env = parent.frame())
  }
  preds <- stats::predict(
    object, newdata = data, type = "terms", na.action = "na.pass"
  )
  vlist <- get_variables(colnames(preds), raw = FALSE, by.term = TRUE)
  xvars <- unique(unlist(vlist, use.names = FALSE))
  shaps <- matrix(0, nrow = nrow(preds), ncol = length(xvars))
  colnames(shaps) <- xvars
  for (term in names(vlist)) {
    vars <- vlist[[term]]
    if (length(vars) == 1L) {
      shaps[, vars] <- shaps[, vars] + preds[, term]
    } else {
      shaps[, vars[1L]] <- shaps[, vars[1L]] + preds[, term] / 2
      shaps[, vars[2L]] <- shaps[, vars[2L]] + preds[, term] / 2
    }
  }
  if (is.null(data)) {
    message("'data' not passed")
    X <- as.data.frame(matrix(nrow = nrow(shaps), ncol = length(xvars)))
    colnames(X) <- xvars
  } else {
    if (!is.data.frame(data) && !is.environment(data)) {
      data <- as.data.frame(data)
    }
    X <- stats::model.frame(
      formula = as_terms(xvars, intercept = FALSE),
      data = data,
      na.action = stats::na.pass
    )
  }
  try_function("shapviz", "shapviz")(shaps, X = X, baseline = object$intercept)
}


#' @rdname shapviz.mid
#' @method shapviz mids
#'
shapviz.mids <- function(object, data = NULL) {
  if (is.null(data) && inherits(object, "midrib")) {
    data <- model_data(object, env = parent.frame())
  }
  lapply(X = as.list(object), FUN = shapviz.mid, data = data)
}


register_methods_shapviz <- function() {
  ns <- asNamespace("shapviz")
  if (exists("shapviz", envir = ns, inherits = FALSE)) {
    registerS3method("shapviz", "mid", shapviz.mid, envir = ns)
    registerS3method("shapviz", "mids", shapviz.mids, envir = ns)
  }
  invisible(NULL)
}
