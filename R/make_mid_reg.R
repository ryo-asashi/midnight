# R/make_mid_reg.R

make_mid_reg <- function() {
  if ("mid_reg" %in% parsnip::get_model_env()$models) {
    return()
  }
  # set new model
  parsnip::set_new_model(
    model = "mid_reg"
  )
  # set model mode
  parsnip::set_model_mode(
    model = "mid_reg",
    mode = "regression"
  )
  # set model engine
  parsnip::set_model_engine(
    model = "mid_reg",
    mode = "regression",
    eng = "midr"
  )
  # set dependency
  parsnip::set_dependency(
    model = "mid_reg",
    eng = "midr",
    pkg = "midr"
  )
  # set model arg: k --> params_main
  parsnip::set_model_arg(
    model = "mid_reg",
    eng = "midr",
    parsnip = "params_main",
    original = "params_main",
    func = list(pkg = "dials",
                fun = "num_knots",
                range = c(5L, 100L)),
    has_submodel = FALSE
  )
  # set model arg: k2 --> params_inter
  parsnip::set_model_arg(
    model = "mid_reg",
    eng = "midr",
    parsnip = "params_inter",
    original = "params_inter",
    func = list(pkg = "dials",
                fun = "num_knots",
                range = c(1L, 5L)),
    has_submodel = FALSE
  )
  # set model arg: lambda --> penalty
  parsnip::set_model_arg(
    model = "mid_reg",
    eng = "midr",
    parsnip = "penalty",
    original = "penalty",
    func = list(pkg = "dials",
                fun = "penalty",
                range = c(-3, 2)),
    has_submodel = FALSE
  )
  # set model arg: terms --> terms
  parsnip::set_model_arg(
    model = "mid_reg",
    eng = "midr",
    parsnip = "terms",
    original = "terms",
    func = list(fun = "none"),
    has_submodel = FALSE
  )
  # set model arg: model --> model
  parsnip::set_model_arg(
    model = "mid_reg",
    eng = "midr",
    parsnip = "model",
    original = "model",
    func = list(fun = "none"),
    has_submodel = FALSE
  )
  # set fit
  parsnip::set_fit(
    model = "mid_reg",
    eng = "midr",
    mode = "regression",
    value = list(
      interface = "formula",
      protect = c("formula", "data", "weights"),
      func = c(pkg = "midnight",
               fun = "fit_mid_reg"),
      defaults = list()
    )
  )
  # set encoding
  parsnip::set_encoding(
    model = "mid_reg",
    eng = "midr",
    mode = "regression",
    options = list(
      predictor_indicators = "none",
      compute_intercept = FALSE,
      remove_intercept = FALSE,
      allow_sparse_x = FALSE
    )
  )
  # set pred
  parsnip::set_pred(
    model = "mid_reg",
    eng = "midr",
    mode = "regression",
    type = "numeric",
    value = list(
      pre = NULL,
      post = NULL,
      func = c(fun = "predict"),
      args = list(
        object = str2lang("object$fit"),
        newdata = str2lang("new_data"),
        type = "response"
      )
    )
  )
  invisible(NULL)
}


#' MID Regression
#'
#' @description
#' \code{mid_reg()} defines a model that can predict numeric values from predictors using a set of functions each with up to two predictors.
#' This function fits a regression model based on the Maximum Interpretation Decomposition.
#'
#' @details
#' This function is the main specification for the \strong{parsnip} model.
#'
#' @param mode a single character string for the type of model. Currently, only "regression" is supported.
#' @param engine a single character string specifying the computational engine to use. The default is "midr".
#' @param model an optional fitted model object (black-box model) to be interpreted. Default is \code{NULL}.
#' @param params_main an integer specifying the maximum number of sample points (knots) to model main effects. Corresponds to the argument \code{k[1]} in \code{midr::interpret()}.
#' @param params_inter an integer specifying the maximum number of sample points (knots) to model interaction effects. Corresponds to the argument \code{k[2]} or \code{k2} in \code{midr::interpret()}.
#' @param penalty a non-negative number representing the total amount of regularization. Corresponds to the argument \code{lambda} in \code{midr::interpret()}.
#' @param terms a character vector or formula of term labels to be included in the fitting process.
#'
#' @returns a "model_spec" object with class "mid_reg".
#'
#' @seealso \code{\link[midr]{interpret}}
#'
#' @export
mid_reg <- function(
    mode = "regression",
    engine = "midr",
    model = NULL,
    params_main = NULL,
    params_inter = NULL,
    penalty = NULL,
    terms = NULL
) {
  if (!requireNamespace("parsnip", quietly = TRUE)) {
    stop("the 'parsnip' package is required to use mid_reg(); ",
         "please install it with install.packages('parsnip')", call. = FALSE)
  }
  args <- list(
    penalty = rlang::enquo(penalty),
    params_main = rlang::enquo(params_main),
    params_inter = rlang::enquo(params_inter),
    model = rlang::enquo(model),
    terms = rlang::enquo(terms)
  )
  parsnip::new_model_spec(
    "mid_reg",
    args = args,
    eng_args = NULL,
    mode = mode,
    user_specified_mode = !missing(mode),
    method = NULL,
    engine = engine,
    user_specified_engine = !missing(engine)
  )
}


#' Internal Fitting Function for MID Regression
#'
#' @description
#' \code{fit_mid_reg()} is an internal helper function called by \strong{parsnip} to fit a \code{\link{mid_reg}()} model using \code{midr::interpret()}.
#'
#' @param formula an object of class \code{formula}: a symbolic description of the model to be fitted.
#' @param data a data frame containing the variables in the model.
#' @param weights an optional vector of case weights.
#' @inheritParams mid_reg
#' @param ... other arguments to be passed on to \code{midr::interpret()}.
#'
#' @returns
#' A fitted \code{"mid"} object returned by \code{midr::interpret()}.
#'
#' @keywords internal
#' @export
#'
fit_mid_reg <- function(
    formula,
    data,
    weights = NULL,
    model = NULL,
    params_main = NULL,
    params_inter = NULL,
    penalty = NULL,
    terms = NULL,
    ...
) {
  if (!requireNamespace("midr", quietly = TRUE)) {
    stop("the 'midr' package is required to fit a mid_reg model; ",
         "please install it with install.packages('midr')", call. = FALSE)
  }
  mf <- stats::model.frame(
    formula = formula,
    data = data,
    na.action = "na.pass"
  )
  y <- if (is.null(model)) {
    stats::model.response(mf, "any")
  } else {
    NULL
  }
  .formula <- NULL
  if (is.null(terms)) {
    .formula <- formula
    terms <- attr(stats::terms(mf), "term.labels")
  } else if (inherits(terms, "formula")) {
    .formula <- stats::formula(terms)
    .data <- data[NULL, ]
    if ("..y" %in% colnames(.data))
      .data[["..y"]] <- NULL
    terms <- attr(stats::terms(terms, data = .data), "term.labels")
  }
  terms <- gsub("`", "", terms) # recipe() adds "`" to non-standard terms
  obj <- midr::interpret(
    object = model,
    x = mf,
    y = y,
    weights = weights,
    k = params_main %||% NA,
    k2 = params_inter %||% NA,
    lambda = penalty %||% 0,
    terms = terms,
    ...
  )
  call_args <- list(
    quote(interpret),
    formula = .formula %||% stats::formula(obj),
    data = quote(data),
    model = if (!is.null(model)) quote(model) else NULL,
    weights = if (!is.null(weights)) quote(weights) else NULL,
    k = params_main,
    k2 = params_inter,
    lambda = penalty,
    terms = quote(terms)
  )
  obj$call <- as.call(c(call_args, list(...)))
  obj
}


#' @exportS3Method stats::update
#'
update.mid_reg <- function(
    object,
    parameters = NULL,
    model = NULL,
    params_main = NULL,
    params_inter = NULL,
    penalty = NULL,
    terms = NULL,
    fresh = FALSE,
    ...
) {
  if (!requireNamespace("parsnip", quietly = TRUE)) {
    stop("the 'parsnip' package is required to update a mid_reg model", call. = FALSE)
  }
  args <- list(
    penalty = rlang::enquo(penalty),
    params_main = rlang::enquo(params_main),
    params_inter = rlang::enquo(params_inter),
    model = rlang::enquo(model),
    terms = rlang::enquo(terms)
  )
  parsnip::update_spec(
    object = object,
    parameters = parameters,
    args_enquo_list = args,
    fresh = fresh,
    cls = "mid_reg",
    ...
  )
}
