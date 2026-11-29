test_that("fastLmMatrix matches stats::lm.fit across all decomposition methods", {
  X <- stats::model.matrix(~ Petal.Length + Petal.Width, data = iris)
  Y <- as.matrix(iris[, c("Sepal.Length", "Sepal.Width")])
  ref <- stats::lm.fit(X, Y)

  for (m in 0L:4L) {
    fit <- fastLmMatrix(X, Y, method = m)
    expect_equal(fit$coefficients, ref$coefficients, tolerance = 1e-6, ignore_attr = TRUE)
    expect_equal(fit$fitted.values, ref$fitted.values, tolerance = 1e-6, ignore_attr = TRUE)
    expect_equal(fit$residuals, ref$residuals, tolerance = 1e-6, ignore_attr = TRUE)
    if (!is.null(fit$rank)) expect_equal(fit$rank, ref$rank)
  }
})

test_that("fastLmMatrix.formula works with multivariate responses", {
  fit <- fastLmMatrix(
    cbind(Sepal.Length, Sepal.Width) ~ Petal.Length + Petal.Width,
    data = iris
  )
  ref <- stats::lm(
    cbind(Sepal.Length, Sepal.Width) ~ Petal.Length + Petal.Width,
    data = iris
  )
  expect_equal(fit$coefficients, stats::coef(ref), tolerance = 1e-6, ignore_attr = TRUE)
  expect_equal(fit$fitted.values, stats::fitted(ref), tolerance = 1e-6, ignore_attr = TRUE)
})

test_that("fastLmMatrix handles rank-deficient design matrices with pivoted QR and SVD", {
  X <- stats::model.matrix(~ Petal.Length + Petal.Width, data = iris)
  X_rank_def <- cbind(X, dup = X[, 2L] * 2)
  Y <- as.matrix(iris[, c("Sepal.Length", "Sepal.Width")])

  fit_qr <- fastLmMatrix(X_rank_def, Y, method = 0L)
  fit_svd <- fastLmMatrix(X_rank_def, Y, method = 4L)

  expect_equal(fit_qr$rank, 3L)
  expect_equal(fit_svd$rank, 3L)
  expect_equal(X_rank_def %*% fit_svd$coefficients, fit_svd$fitted.values, tolerance = 1e-6, ignore_attr = TRUE)
})

test_that("fastLmMatrix errors on invalid method", {
  X <- stats::model.matrix(~ Petal.Length, data = iris)
  Y <- as.matrix(iris[, c("Sepal.Length", "Sepal.Width")])
  expect_error(fastLmMatrix(X, Y, method = 99L), "invalid 'method' found")
})
