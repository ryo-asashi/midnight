# R/utility.R

try_function <- function(ns, name) {
  tryCatch(getExportedValue(ns, name), error = function(e) function(...) NULL)
}


extract_fit <- function(object) {
  fit <- try_function("parsnip", "extract_fit_engine")(object) %||% object$fit
  if (is.null(fit) || inherits(fit, c("model_fit"))) {
    stop("failed to extract the underlying fitted model engine", call. = FALSE)
  }
  fit
}


model_data <- function(object, env = parent.frame(), na.action = NULL) {
  force(env)
  fcl <- stats::getCall(object)
  if (is.null(fcl)) return(NULL)
  dat <- tryCatch({
    if (!is.null(fcl$data)) {
      eval(fcl$data, envir = env)
    } else if (!is.null(fcl$formula)) {
      fml <- stats::formula(object)
      fml_env <- environment(fml) %||% env
      stats::get_all_vars(fml, data = fml_env)
    } else if (!is.null(fcl$x)) {
      x <- eval(fcl$x, envir = env)
      if (!is.null(ncol(x)) && is.null(colnames(x))) {
        colnames(x) <- paste0("x", seq_len(ncol(x)))
      }
      res <- as.data.frame(x)
      if (!is.null(fcl$y)) {
        res$y <- eval(fcl$y, envir = env)
      }
      res
    } else {
      NULL
    }
  }, error = function(e) NULL)
  if (!is.data.frame(dat) && !is.list(dat)) return(NULL)
  if (!is.null(fcl$weights)) {
    wts <- tryCatch(
      eval(fcl$weights, envir = dat, enclos = env),
      error = function(e) NULL
    )
    if (!is.null(wts)) dat[["(weights)"]] <- wts
  }
  if (!is.null(fcl$subset)) {
    idx <- tryCatch(
      eval(fcl$subset, envir = dat, enclos = env),
      error = function(e) NULL
    )
    if (!is.null(idx)) dat <- dat[idx, , drop = FALSE]
  }
  if (!is.null(na.action)) {
    dat <- do.call(na.action, list(dat))
  } else if (!is.null(naa <- stats::na.action(object))) {
    dat <- structure(dat[-naa, , drop = FALSE], na.action = naa)
  }
  dat
}

