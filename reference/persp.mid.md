# Perspective Plot of MID Effects

Visualizes the combined effect of two variables from a "mid" object
using a 3D perspective plot.

## Usage

``` r
# S3 method for class 'mid'
persp(object, xvar, yvar = NULL, ..., xval = NULL, yval = NULL)
```

## Arguments

- object:

  a "mid" object, typically the result of
  [`midr::interpret()`](https://ryo-asashi.github.io/midr/reference/interpret.html).

- xvar:

  a character string with the name of the variable for the x-axis.
  Alternatively, a single string in the format `xvar:yvar` can be
  provided, in which case `yvar` can be omitted.

- yvar:

  a character string with the name of the variable for the y-axis.

- ...:

  additional arguments passed on to `graphics:::persp.default()`. Used
  to customize the plot's appearance, such as view angles (`theta`,
  `phi`) or color (`col`).

- xval:

  a numeric or character vector specifying the sequence of values for
  the x-axis.

- yval:

  a numeric or character vector specifying the sequence of values for
  the y-axis.

## Value

`persp.mid()` invisibly returns the viewing transformation matrix, see
[`persp`](https://rdrr.io/r/graphics/persp.html) for details. This
function is primarily called for its side effect of creating a plot.

## Details

This is an S3 method for the
[`persp()`](https://rdrr.io/r/graphics/persp.html) generic that
calculates the sum of the main effects of `xvar` and `yvar` and their
interaction effect (`xvar:yvar`). The resulting sum is plotted as the
height on the z-axis.

## See also

[`persp`](https://rdrr.io/r/graphics/persp.html)

## Examples

``` r
mid <- midr::interpret(mpg ~ wt * hp + factor(am), data = mtcars, lambda = .5)
#> 'model' not passed: response variable in 'data' is used

# Create a basic perspective plot
persp(mid, xvar = "wt", yvar = "hp")
#> Error in persp.mid(mid, xvar = "wt", yvar = "hp"): argument "pair" is missing, with no default

# Customize the plot by passing arguments to graphics:::persp.default()
persp(mid, "wt", "hp", theta = 210, phi = 20, col = "lightblue", shade = .5)
#> Error in persp.mid(mid, "wt", "hp", theta = 210, phi = 20, col = "lightblue",     shade = 0.5): 'pair' string must contain one of the operators: '*', '+', or ':'
persp(mid, "factor(am):wt", theta = 210, shade = .2)
#> Warning: no matching terms found for 'factor(am):wt': the plot will be flat

#> Error in persp.default(theta = 210, shade = 0.2, x = c(0.501, 1.499, 1.501, 2.499), y = c(1.513, 1.59281632653061, 1.67263265306122, 1.75244897959184, 1.83226530612245, 1.91208163265306, 1.99189795918367, 2.07171428571429, 2.1515306122449, 2.23134693877551, 2.31116326530612, 2.39097959183673, 2.47079591836735, 2.55061224489796, 2.63042857142857, 2.71024489795918, 2.7900612244898, 2.86987755102041, 2.94969387755102, 3.02951020408163, 3.10932653061225, 3.18914285714286, 3.26895918367347, 3.34877551020408, 3.42859183673469, 3.50840816326531, 3.58822448979592, 3.66804081632653, 3.74785714285714, 3.82767346938776, 3.90748979591837, 3.98730612244898, 4.06712244897959, 4.1469387755102, 4.22675510204082, 4.30657142857143, 4.38638775510204, 4.46620408163265, 4.54602040816327, 4.62583673469388, 4.70565306122449, 4.7854693877551, 4.86528571428572, 4.94510204081633, 5.02491836734694, 5.10473469387755, 5.18455102040816, 5.26436734693878, 5.34418367346939, 5.424), z = structure(c(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0), dim = c(4L, 50L)), xlab = "factor(am)", ylab = "wt",     zlab = "mid"): invalid 'z' limits
```
