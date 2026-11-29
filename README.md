
<!-- README.md is generated from README.Rmd. Please edit that file -->

# midnight <img src="man/figures/logo.png" align="right" height="138"/>

<!-- badges: start -->

[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![R-CMD-check](https://github.com/ryo-asashi/midnight/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/ryo-asashi/midnight/actions/workflows/R-CMD-check.yaml)
[![CRAN
status](https://www.r-pkg.org/badges/version/midnight)](https://CRAN.R-project.org/package=midnight)

<!-- badges: end -->

The ‘midnight’ package implements a ‘parsnip’ engine for the ‘midr’
package, allowing users to seamlessly fit, tune, and evaluate MID
(Maximum Interpretation Decomposition) models with ‘tidymodels’
workflows. Development and augmentation of the package are driven by
research from the Moonlight Seminar 2025, a collaborative study group of
actuaries from the Institute of Actuaries of Japan focused on advancing
the practical applications of interpretable models.

## Installation

You can install the development version of midnight from
[GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("ryo-asashi/midnight")
```

## Fit MID Models using ‘parsnip’

This is a basic example which shows you how to solve a common problem:

``` r
library(tidymodels)
library(midr)
library(midnight)
library(patchwork)
library(ISLR2)
midr_options(diverging = "kasane", qualitative = "ukiyoe")
```

``` r
# split dataset into training / validating subsets
set.seed(42)
holdout <- Bikeshare |>
  select(mnth, hr, workingday, weathersit, temp, hum, windspeed, bikers) |>
  mutate(workingday = as.factor(workingday)) |>
  initial_split(prop = .5)
train <- holdout |> training()
valid <- holdout |> testing()
```

### First-Order MID Model

``` r
# create a first-order mid surrogate model
mid_spec_1 <- mid_reg()
mid_spec_1
#> mid reg Model Specification (regression)
#> 
#> Computational engine: midr
# fit the model
mid_1 <- mid_spec_1 |> fit(bikers ~ ., train)
mid_1
#> parsnip model object
#> 
#> 
#> Call:
#> interpret(formula = bikers ~ ., data = data, model = NULL, weights = NULL,
#>  k = NULL, k2 = NULL, lambda = NULL, terms = terms)
#> 
#> Intercept: 146.06
#> 
#> Main Effects:
#> 7 main effect terms
#> 
#> Uninterpreted Variation Ratio: 0.30041
# evaluate the model
mid_1 |> augment(new_data = valid) |> rmse(truth = bikers, estimate = .pred)
#> # A tibble: 1 × 3
#>   .metric .estimator .estimate
#>   <chr>   <chr>          <dbl>
#> 1 rmse    standard        72.9
```

``` r
imp_1 <- mid_1 |> eval_importance(data = train)
wrap_plots(
  ggmid(imp_1), ggmid(mid_1, "hr"),
  ggmid(mid_1, "temp"), ggmid(mid_1, "mnth"),
  nrow = 2
)
```

<img src="man/figures/README-ggmid_1d_fit-1.png" width="100%" />

``` r
par_monograph(mar = c(1, 1, 0, 0))
mid_1 |> extract_fit_engine() |> 
  persp(terms = "temp + hr", theme = "kasane", theta = 50, phi = 20)
```

<img src="man/figures/README-persp_mid_1-1.png" width="100%" />

### Second-Order MID Model

``` r
# create a second-order mid surrogate model via "custom formula"
mid_spec_2 <- mid_reg(
  penalty = 0.000001,
  terms = bikers ~ .^2 # add interaction terms
) |>
  set_engine(
    engine = "midr",
    method = "llt" # for faster computation
  )
mid_spec_2
#> mid reg Model Specification (regression)
#> 
#> Main Arguments:
#>   penalty = 1e-06
#>   terms = bikers ~ .^2
#> 
#> Engine-Specific Arguments:
#>   method = llt
#> 
#> Computational engine: midr
# fit the model
mid_2 <- mid_spec_2 |> fit(bikers ~ ., train)
mid_2
#> parsnip model object
#> 
#> 
#> Call:
#> interpret(formula = bikers ~ .^2, data = data, model = NULL,
#>  weights = NULL, k = NULL, k2 = NULL, lambda = 1e-06, terms = terms,
#>  method = "llt")
#> 
#> Intercept: 146.06
#> 
#> Main Effects:
#> 7 main effect terms
#> 
#> Interactions:
#> 21 interaction terms
#> 
#> Uninterpreted Variation Ratio: 0.069436
# evaluate the model
mid_2 |> augment(new_data = valid) |> rmse(truth = bikers, estimate = .pred)
#> # A tibble: 1 × 3
#>   .metric .estimator .estimate
#>   <chr>   <chr>          <dbl>
#> 1 rmse    standard        44.3
```

``` r
imp_2 <- mid_2 |> eval_importance(data = train, by = "variable")
wrap_plots(
  ggmid(imp_2), ggmid(mid_2, "hr"),
  ggmid(mid_2, "temp"), ggmid(mid_2, "hr*workingday"),
  nrow = 2
)
```

<img src="man/figures/README-ggmid_2d_fit-1.png" width="100%" />

``` r
par_monograph(mar = c(1, 1, 0, 0))
mid_2 |> extract_fit_engine() |>
  persp(terms = "temp*hr", theme = "kasane", theta = 50, phi = 20)
```

<img src="man/figures/README-persp_mid_2-1.png" width="100%" />

## Tune MID Surrogate Models using ‘tune’

``` r
# create a second-order mid surrogate model via "custom formula"
# 
mid_spec_3 <- mid_reg(
  params_main = tune(),
  params_inter = tune(),
  penalty = tune(),
  terms = bikers ~ .^2
) |>
  set_engine(
    engine = "midr",
    method = "llt", # for faster computation
    verbosity = 0L, # for keeping console clean
    singular.ok = TRUE # for avoiding errors
  )
mid_spec_3
#> mid reg Model Specification (regression)
#> 
#> Main Arguments:
#>   penalty = tune()
#>   params_main = tune()
#>   params_inter = tune()
#>   terms = bikers ~ .^2
#> 
#> Engine-Specific Arguments:
#>   method = llt
#>   verbosity = 0
#>   singular.ok = TRUE
#> 
#> Computational engine: midr
# define a cross validation method
set.seed(42)
ctrl <- control_bayes(verbose = TRUE)
cv <- train |> vfold_cv(v = 2)
# execute the parameter tuning
tune_res <- mid_spec_3 |>
  tune_bayes(
    bikers ~ ., # pass original data on to interpret()
    resamples = cv,
    iter = 50,
    control = ctrl
  )
tune_best <- tune_res |> select_best(metric = "rmse")
tune_best
#> # A tibble: 1 × 4
#>   penalty params_main params_inter .config
#>     <dbl>       <int>        <int> <chr>  
#> 1   0.475          87            5 iter43
```

``` r
# create a second-order mid surrogate model via "custom formula"
mid_spec_4 <- mid_reg(
  params_main = tune_best$params_main,
  params_inter = tune_best$params_inter,
  penalty = tune_best$penalty,
  terms = bikers ~ .^2
)
mid_spec_4
#> mid reg Model Specification (regression)
#> 
#> Main Arguments:
#>   penalty = tune_best$penalty
#>   params_main = tune_best$params_main
#>   params_inter = tune_best$params_inter
#>   terms = bikers ~ .^2
#> 
#> Computational engine: midr
# fit the model
mid_tune <- mid_spec_4 |> fit(bikers ~ ., train)
mid_tune
#> parsnip model object
#> 
#> 
#> Call:
#> interpret(formula = bikers ~ .^2, data = data, model = NULL,
#>  weights = NULL, k = 87L, k2 = 5L, lambda = 0.475025541821051,
#>  terms = terms)
#> 
#> Intercept: 146.06
#> 
#> Main Effects:
#> 7 main effect terms
#> 
#> Interactions:
#> 21 interaction terms
#> 
#> Uninterpreted Variation Ratio: 0.079538
# evaluate the model
mid_tune |> augment(new_data = valid) |> rmse(truth = bikers, estimate = .pred)
#> # A tibble: 1 × 3
#>   .metric .estimator .estimate
#>   <chr>   <chr>          <dbl>
#> 1 rmse    standard        42.9
```

``` r
imp_tune <- mid_tune |> eval_importance(data = train, by = "variable")
wrap_plots(
  ggmid(imp_tune), ggmid(mid_tune, "hr"),
  ggmid(mid_tune, "temp"), ggmid(mid_tune, "hr*workingday"),
  nrow = 2
)
```

<img src="man/figures/README-ggmid_tune_fit-1.png" width="100%" />

``` r
par_monograph(mar = c(1, 1, 0, 0))
mid_tune |> extract_fit_engine() |>
  persp(terms = "temp*hr", theme = "kasane", theta = 50, phi = 20)
```

<img src="man/figures/README-persp_tuned_mid-1.png" width="100%" />

## Compare MID Models

``` r
# construct a midlist object
mids <- midlist(
  "1d" = extract_fit_engine(mid_1),
  "2d" = extract_fit_engine(mid_2),
  "tuned" = extract_fit_engine(mid_tune)
)
wrap_plots(
  ggmid(mids, "hr"),
  ggmid(mids, "temp", linewidth = 3/4),
  nrow = 2
)
```

<img src="man/figures/README-unnamed-chunk-2-1.png" width="100%" />
