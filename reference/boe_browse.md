# Browse the BoE series catalogue

Returns the catalogue with optional category or frequency filters.
Equivalent to `boe_search(query = NULL, category, frequency)` but framed
as a browse / inspect action rather than a keyword search.

## Usage

``` r
boe_browse(category = NULL, frequency = NULL)
```

## Arguments

- category:

  Character. Optional filter on the `category` column, one or more of
  `"interest_rates"`, `"exchange_rates"`, `"mortgage_market"`,
  `"consumer_credit"`, `"monetary_aggregates"`.

- frequency:

  Character. Optional filter on the `frequency` column, one or more of
  `"daily"`, `"monthly"`, `"annual"`.

## Value

A data frame with the same columns as
[boe_series](https://charlescoverdale.github.io/boe/reference/boe_series.md).

## See also

[`boe_search()`](https://charlescoverdale.github.io/boe/reference/boe_search.md),
[boe_series](https://charlescoverdale.github.io/boe/reference/boe_series.md)

Other discovery:
[`boe_search()`](https://charlescoverdale.github.io/boe/reference/boe_search.md)

## Examples

``` r
# The whole catalogue
nrow(boe_browse())
#> [1] 54

# All exchange rate series
boe_browse(category = "exchange_rates")
#>        code                                  title       category frequency
#> 1   XUDLADS  GBP/AUD spot rate (Australian Dollar) exchange_rates     daily
#> 2  XUDLB8KL     USD/BRL spot rate (Brazilian Real) exchange_rates     daily
#> 3  XUDLBK27       USD/CZK spot rate (Czech Koruna) exchange_rates     daily
#> 4  XUDLBK35   USD/HUF spot rate (Hungarian Forint) exchange_rates     daily
#> 5  XUDLBK47       GBP/PLN spot rate (Polish Zloty) exchange_rates     daily
#> 6  XUDLBK65     USD/ILS spot rate (Israeli Shekel) exchange_rates     daily
#> 7  XUDLBK67 Sterling effective exchange rate index exchange_rates     daily
#> 8  XUDLBK83  GBP/MYR spot rate (Malaysian Ringgit) exchange_rates     daily
#> 9  XUDLBK87          GBP/THB spot rate (Thai Baht) exchange_rates     daily
#> 10 XUDLBK89       GBP/CNY spot rate (Chinese Yuan) exchange_rates     daily
#> 11 XUDLBK93   GBP/KRW spot rate (South Korean Won) exchange_rates     daily
#> 12 XUDLBK95       GBP/TRY spot rate (Turkish Lira) exchange_rates     daily
#> 13 XUDLBK97       GBP/INR spot rate (Indian Rupee) exchange_rates     daily
#> 14  XUDLCDS    GBP/CAD spot rate (Canadian Dollar) exchange_rates     daily
#> 15  XUDLDKS       GBP/DKK spot rate (Danish Krone) exchange_rates     daily
#> 16  XUDLERS               GBP/EUR spot rate (Euro) exchange_rates     daily
#> 17  XUDLHDS   GBP/HKD spot rate (Hong Kong Dollar) exchange_rates     daily
#> 18  XUDLJYS       GBP/JPY spot rate (Japanese Yen) exchange_rates     daily
#> 19  XUDLNDS GBP/NZD spot rate (New Zealand Dollar) exchange_rates     daily
#> 20  XUDLNKS    GBP/NOK spot rate (Norwegian Krone) exchange_rates     daily
#> 21  XUDLSFS        GBP/CHF spot rate (Swiss Franc) exchange_rates     daily
#> 22  XUDLSGS   GBP/SGD spot rate (Singapore Dollar) exchange_rates     daily
#> 23  XUDLSKS      GBP/SEK spot rate (Swedish Krona) exchange_rates     daily
#> 24  XUDLSRS        GBP/SAR spot rate (Saudi Riyal) exchange_rates     daily
#> 25  XUDLTWS      GBP/TWD spot rate (Taiwan Dollar) exchange_rates     daily
#> 26  XUDLUSS          GBP/USD spot rate (US Dollar) exchange_rates     daily
#> 27  XUDLZRS GBP/ZAR spot rate (South African Rand) exchange_rates     daily
#>                unit start_date seasonal_adjustment            helper
#> 1  currency_per_gbp 1975-01-02                <NA> boe_exchange_rate
#> 2  currency_per_usd 2011-08-01                <NA> boe_exchange_rate
#> 3  currency_per_usd 2003-10-01                <NA> boe_exchange_rate
#> 4  currency_per_usd 2003-10-01                <NA> boe_exchange_rate
#> 5  currency_per_gbp 2003-10-01                <NA> boe_exchange_rate
#> 6  currency_per_usd 2005-04-01                <NA> boe_exchange_rate
#> 7             index 1990-01-02                <NA> boe_exchange_rate
#> 8  currency_per_gbp 2005-04-27                <NA> boe_exchange_rate
#> 9  currency_per_gbp 2005-05-03                <NA> boe_exchange_rate
#> 10 currency_per_gbp 2005-04-27                <NA> boe_exchange_rate
#> 11 currency_per_gbp 2005-04-27                <NA> boe_exchange_rate
#> 12 currency_per_gbp 2005-04-27                <NA> boe_exchange_rate
#> 13 currency_per_gbp 2005-04-27                <NA> boe_exchange_rate
#> 14 currency_per_gbp 1975-01-02                <NA> boe_exchange_rate
#> 15 currency_per_gbp 1975-01-02                <NA> boe_exchange_rate
#> 16 currency_per_gbp 1999-01-04                <NA> boe_exchange_rate
#> 17 currency_per_gbp 1977-01-04                <NA> boe_exchange_rate
#> 18 currency_per_gbp 1975-01-02                <NA> boe_exchange_rate
#> 19 currency_per_gbp 1975-01-02                <NA> boe_exchange_rate
#> 20 currency_per_gbp 1975-01-02                <NA> boe_exchange_rate
#> 21 currency_per_gbp 1975-01-02                <NA> boe_exchange_rate
#> 22 currency_per_gbp 2000-01-04                <NA> boe_exchange_rate
#> 23 currency_per_gbp 1975-01-02                <NA> boe_exchange_rate
#> 24 currency_per_gbp 1975-01-02                <NA> boe_exchange_rate
#> 25 currency_per_gbp 2000-01-04                <NA> boe_exchange_rate
#> 26 currency_per_gbp 1975-01-02                <NA> boe_exchange_rate
#> 27 currency_per_gbp 1975-01-02                <NA> boe_exchange_rate

# All monthly series
boe_browse(frequency = "monthly")
#>        code
#> 1   LPMB4TS
#> 2   LPMBI2O
#> 3   LPMVZRI
#> 4   LPMVZRJ
#> 5   LPMVZRK
#> 6  IUMABEDR
#> 7  IUMASOIA
#> 8   LPMAUYM
#> 9   LPMAUYN
#> 10  IUMBV34
#> 11  IUMBV37
#> 12  IUMBV42
#> 13  IUMTLMV
#> 14  LPMVTVU
#> 15  LPMVTVX
#>                                                                    title
#> 1                 Consumer credit outstanding excl student loans (other)
#> 2                 Consumer credit outstanding excl student loans (total)
#> 3  Consumer credit outstanding incl student loans (total, annual update)
#> 4                             Consumer credit outstanding (credit cards)
#> 5  Consumer credit outstanding incl student loans (other, annual update)
#> 6                                            Bank Rate (monthly average)
#> 7                                                SONIA (monthly average)
#> 8                                           M4 amounts outstanding (NSA)
#> 9                                            M4 amounts outstanding (SA)
#> 10                           Quoted 2-year fixed-rate mortgage (75% LTV)
#> 11                           Quoted 3-year fixed-rate mortgage (75% LTV)
#> 12                           Quoted 5-year fixed-rate mortgage (75% LTV)
#> 13               Quoted revert-to rate mortgage (standard variable rate)
#> 14                           Mortgage approvals for house purchase (NSA)
#> 15                            Mortgage approvals for house purchase (SA)
#>               category frequency         unit start_date seasonal_adjustment
#> 1      consumer_credit   monthly millions_gbp 1993-03-31                  SA
#> 2      consumer_credit   monthly millions_gbp 1993-04-30                  SA
#> 3      consumer_credit   monthly millions_gbp 1993-04-30                  SA
#> 4      consumer_credit   monthly millions_gbp 1993-03-31                  SA
#> 5      consumer_credit   monthly millions_gbp 1993-03-31                  SA
#> 6       interest_rates   monthly      percent 1975-01-31                <NA>
#> 7       interest_rates   monthly      percent 1997-01-31                <NA>
#> 8  monetary_aggregates   monthly millions_gbp 1982-06-30                 NSA
#> 9  monetary_aggregates   monthly millions_gbp 1982-06-30                  SA
#> 10     mortgage_market   monthly      percent 1995-01-31                <NA>
#> 11     mortgage_market   monthly      percent 1995-01-31                <NA>
#> 12     mortgage_market   monthly      percent 1995-01-31                <NA>
#> 13     mortgage_market   monthly      percent 1995-01-31                <NA>
#> 14     mortgage_market   monthly        count 1993-04-30                 NSA
#> 15     mortgage_market   monthly        count 1993-04-30                  SA
#>                    helper
#> 1     boe_consumer_credit
#> 2     boe_consumer_credit
#> 3     boe_consumer_credit
#> 4     boe_consumer_credit
#> 5     boe_consumer_credit
#> 6           boe_bank_rate
#> 7               boe_sonia
#> 8        boe_money_supply
#> 9        boe_money_supply
#> 10     boe_mortgage_rates
#> 11     boe_mortgage_rates
#> 12     boe_mortgage_rates
#> 13     boe_mortgage_rates
#> 14 boe_mortgage_approvals
#> 15 boe_mortgage_approvals
```
