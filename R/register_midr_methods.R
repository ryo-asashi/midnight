# R/register_midr_methods.R


#' @method eval_importance model_fit
#'
eval_importance.model_fit <- function(object, ...) {
  try_function("midr", "eval_importance")(extract_fit(object), ...)
}


#' @method eval_breakdown model_fit
#'
eval_breakdown.model_fit <- function(object, ...) {
  try_function("midr", "eval_breakdown")(extract_fit(object), ...)
}


#' @method eval_conditional model_fit
#'
eval_conditional.model_fit <- function(object, ...) {
  try_function("midr", "eval_conditional")(extract_fit(object), ...)
}


#' @method ggmid model_fit
#'
ggmid.model_fit <- function(object, ...) {
  try_function("midr", "ggmid")(extract_fit(object), ...)
}


register_midr_methods <- function() {
  if (utils::packageVersion("midr") < "0.7.0") {
    return(invisible(NULL))
  }
  ns <- asNamespace("midr")
  methods <- list(
    eval_importance  = eval_importance.model_fit,
    eval_breakdown   = eval_breakdown.model_fit,
    eval_conditional = eval_conditional.model_fit,
    ggmid            = ggmid.model_fit
  )
  for (gen in names(methods)) {
    if (exists(gen, envir = ns, inherits = FALSE)) {
      registerS3method(gen, "model_fit", methods[[gen]], envir = ns)
    }
  }
  invisible(NULL)
}
