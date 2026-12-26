# List available exchange rate currencies

Returns a data frame of currency codes and descriptions available from
the Bank of England exchange rate series.

## Usage

``` r
list_exchange_rates()
```

## Value

A data frame with columns:

- currency:

  Character. ISO currency code.

- description:

  Character. Currency name.

- boe_code:

  Character. BoE series code.

- quoted_per:

  Character. What the Bank's series is priced against: `"GBP"` or
  `"USD"`.
  [`boe_exchange_rate()`](https://charlescoverdale.github.io/boe/reference/boe_exchange_rate.md)
  turns the four dollar ones into rates per pound;
  [`boe_get()`](https://charlescoverdale.github.io/boe/reference/boe_get.md)
  returns them as published. `NA` for the effective exchange rate index.

## See also

Other exchange rates:
[`boe_exchange_rate()`](https://charlescoverdale.github.io/boe/reference/boe_exchange_rate.md)

## Examples

``` r
list_exchange_rates()
#>    currency                            description boe_code quoted_per
#> 1       USD                              US Dollar  XUDLUSS        GBP
#> 2       EUR                                   Euro  XUDLERS        GBP
#> 3       JPY                           Japanese Yen  XUDLJYS        GBP
#> 4       CHF                            Swiss Franc  XUDLSFS        GBP
#> 5       AUD                      Australian Dollar  XUDLADS        GBP
#> 6       CAD                        Canadian Dollar  XUDLCDS        GBP
#> 7       NZD                     New Zealand Dollar  XUDLNDS        GBP
#> 8       SEK                          Swedish Krona  XUDLSKS        GBP
#> 9       NOK                        Norwegian Krone  XUDLNKS        GBP
#> 10      DKK                           Danish Krone  XUDLDKS        GBP
#> 11      CNY                           Chinese Yuan XUDLBK89        GBP
#> 12      INR                           Indian Rupee XUDLBK97        GBP
#> 13      HKD                       Hong Kong Dollar  XUDLHDS        GBP
#> 14      SGD                       Singapore Dollar  XUDLSGS        GBP
#> 15      KRW                       South Korean Won XUDLBK93        GBP
#> 16      ZAR                     South African Rand  XUDLZRS        GBP
#> 17      TRY                           Turkish Lira XUDLBK95        GBP
#> 18      PLN                           Polish Zloty XUDLBK47        GBP
#> 19      CZK                           Czech Koruna XUDLBK27        USD
#> 20      HUF                       Hungarian Forint XUDLBK35        USD
#> 21      ILS                         Israeli Shekel XUDLBK65        USD
#> 22      SAR                            Saudi Riyal  XUDLSRS        GBP
#> 23      THB                              Thai Baht XUDLBK87        GBP
#> 24      TWD                          Taiwan Dollar  XUDLTWS        GBP
#> 25      BRL                         Brazilian Real XUDLB8KL        USD
#> 26      MYR                      Malaysian Ringgit XUDLBK83        GBP
#> 27      ERI Sterling Effective Exchange Rate Index XUDLBK67       <NA>
```
