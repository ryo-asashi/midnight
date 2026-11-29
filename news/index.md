# Changelog

## midnight 0.3.0

CRAN release: 2026-11-29

### Breaking changes & removals

- Removed `nightfall()` and `daybreak()`. Eigen-based linear algebra
  solvers are now automatically registered via
  [`options()`](https://rdrr.io/r/base/options.html) when **midnight**
  is loaded (preserving any existing user-defined solver options)
- Removed `persp.mid()`. A redesigned, more user-friendly implementation
  will be provided directly in **midr** (\>= 0.7.0).
- Removed the `ggmid.midimp` method override and custom color theme
  registrations to keep **midnight** focused on fast solvers and
  ecosystem integration.
- Moved **midr** from `Imports` to `Suggests`, allowing **midnight** to
  be installed and used independently with minimal dependencies.

### New features

- Added
  [`shapviz.mid()`](https://ryo-asashi.github.io/midnight/reference/shapviz.mid.md),
  an S3 method for
  [`shapviz::shapviz()`](https://modeloriented.github.io/shapviz/reference/shapviz.html)
  that is dynamically registered when **shapviz** is loaded to compute
  MID-derived Shapley values from fitted `"mid"` objects.
- Added dynamically registered S3 methods (`eval_importance()`,
  `eval_breakdown()`, `eval_conditional()`, and
  [`ggmid()`](https://ryo-asashi.github.io/midr/reference/ggmid.html))
  for **parsnip** `"model_fit"` objects when **midr** (\>= 0.7.0) is
  loaded.

### Minor improvements

- Moved
  [`fit_mid_reg()`](https://ryo-asashi.github.io/midnight/reference/fit_mid_reg.md)
  to its own internal documentation topic (`@keywords internal`) so that
  [`mid_reg()`](https://ryo-asashi.github.io/midnight/reference/mid_reg.md)
  is properly indexed as a user-facing function.
- Replaced `rlang` helper calls inside
  [`fit_mid_reg()`](https://ryo-asashi.github.io/midnight/reference/fit_mid_reg.md)
  with Base R equivalents.

## midnight 0.2.0.901

- Rewrote `persp.mid()` to make it more flexible.

## midnight 0.2.0.900

- Updated the getting started article for compatibility with `midr`
  0.6.1.

## midnight 0.2.0

CRAN release: 2026-04-09

### New Features

- Introduced `nightfall()` and `daybreak()` to seamlessly toggle the
  package’s extended features, including dynamic S3 method registration,
  custom color themes, and high-performance OLS solvers.
- Added
  [`fastLmMatrix()`](https://ryo-asashi.github.io/midnight/reference/fastLmMatrix.md),
  an optimized wrapper around
  [`RcppEigen::fastLm()`](https://rdrr.io/pkg/RcppEigen/man/fastLm.html)
  that efficiently handles multivariate (matrix) responses.

### Minor Improvements

- Renamed and updated the `ggmid.midimp` wrapper to ensure perfect
  alignment with `midr` (\>= 0.6.0).
- Streamlined the package structure by significantly reducing hard
  dependencies (`Imports`).

## midnight 0.1.0

### Modeling Interfaces (tidymodels)

- Introduced
  [`mid_reg()`](https://ryo-asashi.github.io/midnight/reference/mid_reg.md)
  as the primary `parsnip` engine for MID models (formerly
  `mid_surrogate()`).
- Added underlying engine utilities (`make_mid_mid()`) and optimized
  `fit_mid_mid()` to improve memory efficiency.

### Visualizations & Themes

- Extended the `ggmid.mid.importance` method to support modern
  distribution plots: `"violin"`, `"beeswarm"`, and `"sinaplot"`.
- Added `persp.mid()` for 3D perspective visualizations.
- Added custom aesthetic color themes: `"moon"` and `"moonlit"`.

### Documentation & Infrastructure

- Launched the official `pkgdown` website with custom favicons.
- Designed and added the package hex logo.
- Added comprehensive package-level documentation.
