# Internal Fitting Function for MID Regression

`fit_mid_reg()` is an internal helper function called by **parsnip** to
fit a
[`mid_reg()`](https://ryo-asashi.github.io/midnight/reference/mid_reg.md)
model using
[`midr::interpret()`](https://ryo-asashi.github.io/midr/reference/interpret.html).

## Usage

``` r
fit_mid_reg(
  formula,
  data,
  weights = NULL,
  model = NULL,
  params_main = NULL,
  params_inter = NULL,
  penalty = NULL,
  terms = NULL,
  ...
)
```

## Arguments

- formula:

  an object of class `formula`: a symbolic description of the model to
  be fitted.

- data:

  a data frame containing the variables in the model.

- weights:

  an optional vector of case weights.

- model:

  an optional fitted model object (black-box model) to be interpreted.
  Default is `NULL`.

- params_main:

  an integer specifying the maximum number of sample points (knots) to
  model main effects. Corresponds to the argument `k[1]` in
  [`midr::interpret()`](https://ryo-asashi.github.io/midr/reference/interpret.html).

- params_inter:

  an integer specifying the maximum number of sample points (knots) to
  model interaction effects. Corresponds to the argument `k[2]` or `k2`
  in
  [`midr::interpret()`](https://ryo-asashi.github.io/midr/reference/interpret.html).

- penalty:

  a non-negative number representing the total amount of regularization.
  Corresponds to the argument `lambda` in
  [`midr::interpret()`](https://ryo-asashi.github.io/midr/reference/interpret.html).

- terms:

  a character vector or formula of term labels to be included in the
  fitting process.

- ...:

  other arguments to be passed on to
  [`midr::interpret()`](https://ryo-asashi.github.io/midr/reference/interpret.html).

## Value

A fitted `"mid"` object returned by
[`midr::interpret()`](https://ryo-asashi.github.io/midr/reference/interpret.html).
