# R/zzz.R

.onLoad <- function(libname, pkgname) {

  # midr: register S3methods and solver options
  if (isNamespaceLoaded("midr")) register_midr_methods()
  setHook(packageEvent("midr", "onLoad"), function(...) register_midr_methods())
  set_solver_options()

  # parsnip: register model spec
  if (isNamespaceLoaded("parsnip")) make_mid_reg()
  setHook(packageEvent("parsnip", "onLoad"), function(...) make_mid_reg())

  # shapviz: register S3methods
  if (isNamespaceLoaded("shapviz")) register_shapviz_methods()
  setHook(packageEvent("shapviz", "onLoad"), function(...) register_shapviz_methods())

  invisible(NULL)
}


set_solver_options <- function() {
  solvers <- list(
    midr.solver.qr = fastLmMatrixQR,
    midr.solver.unpivoted.qr = fastLmMatrixUnpivotedQR,
    midr.solver.llt = fastLmMatrixLLT,
    midr.solver.ldlt = fastLmMatrixLDLT,
    midr.solver.svd = fastLmMatrixSVD
  )
  to_set <- vapply(
    names(solvers),
    function(nm) is.null(getOption(nm)),
    logical(1L)
  )
  if (any(to_set)) {
    options(solvers[to_set])
  }
}
