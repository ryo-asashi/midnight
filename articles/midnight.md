# Introduction to midnight: Core Modeling and Fast Solvers

The **midnight** package is designed to provide robust modeling
capabilities and highly optimized solvers, working seamlessly alongside
the **midr** package. The core philosophy of **midnight** revolves
around its two main functionalities:

1.  [`mid_reg()`](https://ryo-asashi.github.io/midnight/reference/mid_reg.md):
    A seamless **tidymodels** (**parsnip**) interface for intuitive
    model specification.

2.  [`fastLmMatrix()`](https://ryo-asashi.github.io/midnight/reference/fastLmMatrix.md):
    High-performance multivariate least squares solvers designed for
    speed and efficiency.

In addition to these core computational features, the package offers
advanced visualization tools and integrated color themes.

## The Tidymodels Interface

**midnight** fully integrates with the **tidymodels** ecosystem. The
[`mid_reg()`](https://ryo-asashi.github.io/midnight/reference/mid_reg.md)
function allows you to specify models using the familiar **parsnip**
syntax, enabling pipeline-based workflows for model fitting and
hyperparameter tuning.

``` r

library(midr)
library(midnight)
library(parsnip)
library(ggplot2)
library(patchwork)

# fitting a model with interaction using mid_reg()
mid <- mid_reg(
  params_main = 50, # k
  penalty = 5 # lambda
) |>
  fit(Ozone ~ (Wind + Temp) ^ 2, na.omit(airquality))

mid
#> parsnip model object
#> 
#> 
#> Call:
#> interpret(formula = Ozone ~ (Wind + Temp)^2, data = data, model = NULL,
#>  weights = NULL, k = 50, k2 = NULL, lambda = 5, terms = terms)
#> 
#> Intercept: 42.099
#> 
#> Main Effects:
#> 2 main effect terms
#> 
#> Interactions:
#> 1 interaction term
#> 
#> Uninterpreted Variation Ratio: 0.23503
```

## High-Performance Least Square Solvers

For situations requiring fitting a surrogate model for multivariate
responses, **midnight** provides highly optimized OLS solvers. You can
compare standard **RcppEigen** implementations with the matrix-based
solvers provided by **midnight**.

``` r

# standard RcppEigen solver
fit1 <- RcppEigen::fastLm(
  Ozone ~ Wind + Temp, na.omit(airquality)
)
print(as.matrix(fit1$coefficients))
#>                   [,1]
#> (Intercept) -67.321953
#> Wind         -3.294839
#> Temp          1.827554
fit2 <- RcppEigen::fastLm(
  Solar.R ~ Wind + Temp, na.omit(airquality)
)
print(as.matrix(fit2$coefficients))
#>                    [,1]
#> (Intercept) -49.8135134
#> Wind          0.6478038
#> Temp          2.9331301
# fastLmMatrix
fit3 <- fastLmMatrix(
  cbind(Ozone, Solar.R) ~ Wind + Temp, na.omit(airquality)
)
print(fit3$coefficients)
#>                  Ozone     Solar.R
#> (Intercept) -67.321953 -49.8135134
#> Wind         -3.294839   0.6478038
#> Temp          1.827554   2.9331301
```

Furthermore, you can use the Least Squares Solvers used in
[`mid_reg()`](https://ryo-asashi.github.io/midnight/reference/mid_reg.md)
(and
[`interpret()`](https://ryo-asashi.github.io/midr/reference/interpret.html))
to leverage this speed boost across your entire modeling pipeline by
using `nightfall()`.

``` r

mids <- mid_reg(
  params_main = 50, # k
  penalty = 5 # lambda
) |> set_engine(
  "midr",
  method = "qr" # one of "qr", "unpivoted.qr", "ldlt", "llt", or "svd"  
) |>
  fit(cbind(Ozone, Temp) ~ (Wind + Solar.R) ^ 2, airquality)
#> custom solver 'qr' is used

mids
#> parsnip model object
#> 
#> 
#> Call:
#> interpret(formula = cbind(Ozone, Temp) ~ (Wind + Solar.R)^2,
#>  data = data, model = NULL, weights = NULL, k = 50, k2 = NULL,
#>  lambda = 5, terms = terms, method = "qr")
#> 
#> Intercept: 42.099, 77.793
#> 
#> Main Effects:
#> 2 main effect terms
#> 
#> Interactions:
#> 1 interaction term
#> 
#> Uninterpreted Variation Ratio: 0.33087, 0.52745
```
