# Every series that has a named function: the one place that holds their codes.
# To correct a code or add a series, edit this table and nothing else.
#
# helper and option say which call gives the series: boe_exchange_rate("EUR") looks
# for helper boe_exchange_rate and option EUR. start_date is the first date in the
# Bank's database, which tests/testthat/test-live.R checks.
boe_series <- utils::read.table(sep = "|", quote = "", header = TRUE, strip.white = TRUE,
  colClasses = c(rep("character", 5), "Date", rep("character", 3)), text = "
code     | title                                                                 | category            | frequency | unit             | start_date | seasonal_adjustment | helper                 | option
LPMB4TS  | Consumer credit outstanding excl student loans (other)                | consumer_credit     | monthly   | millions_gbp     | 1993-03-31 | SA                  | boe_consumer_credit    | other
LPMBI2O  | Consumer credit outstanding excl student loans (total)                | consumer_credit     | monthly   | millions_gbp     | 1993-04-30 | SA                  | boe_consumer_credit    | total
LPMVZRI  | Consumer credit outstanding incl student loans (total, annual update) | consumer_credit     | monthly   | millions_gbp     | 1993-04-30 | SA                  | boe_consumer_credit    | total with student loans
LPMVZRJ  | Consumer credit outstanding (credit cards)                            | consumer_credit     | monthly   | millions_gbp     | 1993-03-31 | SA                  | boe_consumer_credit    | credit_card
LPMVZRK  | Consumer credit outstanding incl student loans (other, annual update) | consumer_credit     | monthly   | millions_gbp     | 1993-03-31 | SA                  | boe_consumer_credit    | other with student loans
XUDLADS  | GBP/AUD spot rate (Australian Dollar)                                 | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | AUD
XUDLB8KL | USD/BRL spot rate (Brazilian Real)                                    | exchange_rates      | daily     | currency_per_usd | 2011-08-01 | NA                  | boe_exchange_rate      | BRL
XUDLBK27 | USD/CZK spot rate (Czech Koruna)                                      | exchange_rates      | daily     | currency_per_usd | 2003-10-01 | NA                  | boe_exchange_rate      | CZK
XUDLBK35 | USD/HUF spot rate (Hungarian Forint)                                  | exchange_rates      | daily     | currency_per_usd | 2003-10-01 | NA                  | boe_exchange_rate      | HUF
XUDLBK47 | GBP/PLN spot rate (Polish Zloty)                                      | exchange_rates      | daily     | currency_per_gbp | 2003-10-01 | NA                  | boe_exchange_rate      | PLN
XUDLBK65 | USD/ILS spot rate (Israeli Shekel)                                    | exchange_rates      | daily     | currency_per_usd | 2005-04-01 | NA                  | boe_exchange_rate      | ILS
XUDLBK67 | Sterling effective exchange rate index                                | exchange_rates      | daily     | index            | 1990-01-02 | NA                  | boe_exchange_rate      | ERI
XUDLBK83 | GBP/MYR spot rate (Malaysian Ringgit)                                 | exchange_rates      | daily     | currency_per_gbp | 2005-04-27 | NA                  | boe_exchange_rate      | MYR
XUDLBK87 | GBP/THB spot rate (Thai Baht)                                         | exchange_rates      | daily     | currency_per_gbp | 2005-05-03 | NA                  | boe_exchange_rate      | THB
XUDLBK89 | GBP/CNY spot rate (Chinese Yuan)                                      | exchange_rates      | daily     | currency_per_gbp | 2005-04-27 | NA                  | boe_exchange_rate      | CNY
XUDLBK93 | GBP/KRW spot rate (South Korean Won)                                  | exchange_rates      | daily     | currency_per_gbp | 2005-04-27 | NA                  | boe_exchange_rate      | KRW
XUDLBK95 | GBP/TRY spot rate (Turkish Lira)                                      | exchange_rates      | daily     | currency_per_gbp | 2005-04-27 | NA                  | boe_exchange_rate      | TRY
XUDLBK97 | GBP/INR spot rate (Indian Rupee)                                      | exchange_rates      | daily     | currency_per_gbp | 2005-04-27 | NA                  | boe_exchange_rate      | INR
XUDLCDS  | GBP/CAD spot rate (Canadian Dollar)                                   | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | CAD
XUDLDKS  | GBP/DKK spot rate (Danish Krone)                                      | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | DKK
XUDLERS  | GBP/EUR spot rate (Euro)                                              | exchange_rates      | daily     | currency_per_gbp | 1999-01-04 | NA                  | boe_exchange_rate      | EUR
XUDLHDS  | GBP/HKD spot rate (Hong Kong Dollar)                                  | exchange_rates      | daily     | currency_per_gbp | 1977-01-04 | NA                  | boe_exchange_rate      | HKD
XUDLJYS  | GBP/JPY spot rate (Japanese Yen)                                      | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | JPY
XUDLNDS  | GBP/NZD spot rate (New Zealand Dollar)                                | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | NZD
XUDLNKS  | GBP/NOK spot rate (Norwegian Krone)                                   | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | NOK
XUDLSFS  | GBP/CHF spot rate (Swiss Franc)                                       | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | CHF
XUDLSGS  | GBP/SGD spot rate (Singapore Dollar)                                  | exchange_rates      | daily     | currency_per_gbp | 2000-01-04 | NA                  | boe_exchange_rate      | SGD
XUDLSKS  | GBP/SEK spot rate (Swedish Krona)                                     | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | SEK
XUDLSRS  | GBP/SAR spot rate (Saudi Riyal)                                       | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | SAR
XUDLTWS  | GBP/TWD spot rate (Taiwan Dollar)                                     | exchange_rates      | daily     | currency_per_gbp | 2000-01-04 | NA                  | boe_exchange_rate      | TWD
XUDLUSS  | GBP/USD spot rate (US Dollar)                                         | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | USD
XUDLZRS  | GBP/ZAR spot rate (South African Rand)                                | exchange_rates      | daily     | currency_per_gbp | 1975-01-02 | NA                  | boe_exchange_rate      | ZAR
IUAASOIA | SONIA (annual average)                                                | interest_rates      | annual    | percent          | 1997-12-31 | NA                  | boe_sonia              | annual
IUDBEDR  | Bank Rate (daily)                                                     | interest_rates      | daily     | percent          | 1975-01-02 | NA                  | boe_bank_rate          | daily
IUDLNPY  | 20-year nominal par yield (gilts)                                     | interest_rates      | daily     | percent          | 2000-01-04 | NA                  | boe_yield_curve        | nominal par_yield 20yr
IUDLNZC  | 20-year nominal zero-coupon yield (gilts)                             | interest_rates      | daily     | percent          | 1992-02-11 | NA                  | boe_yield_curve        | nominal zero_coupon 20yr
IUDLRZC  | 20-year real zero-coupon yield (gilts)                                | interest_rates      | daily     | percent          | 1996-06-03 | NA                  | boe_yield_curve        | real zero_coupon 20yr
IUDMNPY  | 10-year nominal par yield (gilts)                                     | interest_rates      | daily     | percent          | 1993-11-01 | NA                  | boe_yield_curve        | nominal par_yield 10yr
IUDMNZC  | 10-year nominal zero-coupon yield (gilts)                             | interest_rates      | daily     | percent          | 1982-01-04 | NA                  | boe_yield_curve        | nominal zero_coupon 10yr
IUDMRZC  | 10-year real zero-coupon yield (gilts)                                | interest_rates      | daily     | percent          | 1985-01-02 | NA                  | boe_yield_curve        | real zero_coupon 10yr
IUDSNPY  | 5-year nominal par yield (gilts)                                      | interest_rates      | daily     | percent          | 1993-12-01 | NA                  | boe_yield_curve        | nominal par_yield 5yr
IUDSNZC  | 5-year nominal zero-coupon yield (gilts)                              | interest_rates      | daily     | percent          | 1982-01-04 | NA                  | boe_yield_curve        | nominal zero_coupon 5yr
IUDSOIA  | SONIA (daily)                                                         | interest_rates      | daily     | percent          | 1997-01-02 | NA                  | boe_sonia              | daily
IUDSRZC  | 5-year real zero-coupon yield (gilts)                                 | interest_rates      | daily     | percent          | 1985-01-02 | NA                  | boe_yield_curve        | real zero_coupon 5yr
IUMABEDR | Bank Rate (monthly average)                                           | interest_rates      | monthly   | percent          | 1975-01-31 | NA                  | boe_bank_rate          | monthly
IUMASOIA | SONIA (monthly average)                                               | interest_rates      | monthly   | percent          | 1997-01-31 | NA                  | boe_sonia              | monthly
LPMAUYM  | M4 amounts outstanding (NSA)                                          | monetary_aggregates | monthly   | millions_gbp     | 1982-06-30 | NSA                 | boe_money_supply       | NSA
LPMAUYN  | M4 amounts outstanding (SA)                                           | monetary_aggregates | monthly   | millions_gbp     | 1982-06-30 | SA                  | boe_money_supply       | SA
IUMBV34  | Quoted 2-year fixed-rate mortgage (75% LTV)                           | mortgage_market     | monthly   | percent          | 1995-01-31 | NSA                 | boe_mortgage_rates     | 2yr_fixed
IUMBV37  | Quoted 3-year fixed-rate mortgage (75% LTV)                           | mortgage_market     | monthly   | percent          | 1995-01-31 | NSA                 | boe_mortgage_rates     | 3yr_fixed
IUMBV42  | Quoted 5-year fixed-rate mortgage (75% LTV)                           | mortgage_market     | monthly   | percent          | 1995-01-31 | NSA                 | boe_mortgage_rates     | 5yr_fixed
IUMTLMV  | Quoted revert-to rate mortgage (standard variable rate)               | mortgage_market     | monthly   | percent          | 1995-01-31 | NSA                 | boe_mortgage_rates     | svr
LPMVTVU  | Mortgage approvals for house purchase (NSA)                           | mortgage_market     | monthly   | count            | 1993-04-30 | NSA                 | boe_mortgage_approvals | NSA
LPMVTVX  | Mortgage approvals for house purchase (SA)                            | mortgage_market     | monthly   | count            | 1993-04-30 | SA                  | boe_mortgage_approvals | SA
")
