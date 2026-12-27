# Download consumer credit outstanding

Downloads monthly outstanding amounts of consumer credit (total, credit
cards, and other consumer credit). Seasonally adjusted. Credit cards and
other credit are available from March 1993, the total from April 1993.

## Usage

``` r
boe_consumer_credit(
  type = c("total", "credit_card", "other"),
  from = "1993-03-01",
  to = Sys.Date(),
  cache = TRUE,
  include_student_loans = FALSE
)
```

## Source

<https://www.bankofengland.co.uk/boeapps/database/>

## Arguments

- type:

  Character vector. One or more of `"total"`, `"credit_card"`,
  `"other"`. Defaults to all three.

- from:

  Date or character (YYYY-MM-DD). Start date. Defaults to
  `"1993-03-01"`.

- to:

  Date or character (YYYY-MM-DD). End date. Defaults to today.

- cache:

  Logical. Use cached data if available (default `TRUE`).

- include_student_loans:

  Logical. If `FALSE` (default), the monthly headline series excluding
  the Student Loans Company are used (`LPMBI2O`, `LPMVZRJ`, `LPMB4TS`).
  If `TRUE`, the annually updated series including student loans are
  used (`LPMVZRI`, `LPMVZRJ`, `LPMVZRK`); note their most recent months
  trail the headline measure. Credit cards are identical under both
  measures.

## Value

A data frame with columns:

- date:

  Date. End of month.

- type:

  Character. Credit type.

- amount_gbp_m:

  Numeric. Outstanding amount (millions of pounds).

## Details

By default the headline measure excluding the Student Loans Company is
returned. This is the measure updated every month in the Bank's Money
and Credit release. The alternative measure including student loans is
only updated once a year, when the Student Loans Company publishes its
data, so its recent months lag the headline measure by up to a year;
request it with `include_student_loans = TRUE`.

## See also

Other credit and housing:
[`boe_mortgage_approvals()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_approvals.md),
[`boe_mortgage_rates()`](https://charlescoverdale.github.io/boe/reference/boe_mortgage_rates.md)

## Examples

``` r
# \donttest{
op <- options(boe.cache_dir = tempdir())
try(boe_consumer_credit(from = "2015-01-01"))
#> ℹ Downloading from Bank of England
#> ✔ Downloading from Bank of England [792ms]
#> 
#> # BoE [boe_consumer_credit]: 3 series [LPMBI2O,LPMVZRJ,LPMB4TS] · 426 obs · 2015-01-01 to 2026-12-27 · freq=monthly
#>           date        type amount_gbp_m
#> 1   2015-01-31 credit_card        61304
#> 2   2015-02-28 credit_card        61418
#> 3   2015-03-31 credit_card        61520
#> 4   2015-04-30 credit_card        61778
#> 5   2015-05-31 credit_card        61795
#> 6   2015-06-30 credit_card        61939
#> 7   2015-07-31 credit_card        62596
#> 8   2015-08-31 credit_card        62537
#> 9   2015-09-30 credit_card        62695
#> 10  2015-10-31 credit_card        62823
#> 11  2015-11-30 credit_card        63118
#> 12  2015-12-31 credit_card        63436
#> 13  2016-01-31 credit_card        63744
#> 14  2016-02-29 credit_card        63794
#> 15  2016-03-31 credit_card        64343
#> 16  2016-04-30 credit_card        64325
#> 17  2016-05-31 credit_card        64771
#> 18  2016-06-30 credit_card        65075
#> 19  2016-07-31 credit_card        65394
#> 20  2016-08-31 credit_card        65726
#> 21  2016-09-30 credit_card        65645
#> 22  2016-10-31 credit_card        66276
#> 23  2016-11-30 credit_card        66576
#> 24  2016-12-31 credit_card        66769
#> 25  2017-01-31 credit_card        66990
#> 26  2017-02-28 credit_card        67297
#> 27  2017-03-31 credit_card        67659
#> 28  2017-04-30 credit_card        68015
#> 29  2017-05-31 credit_card        68133
#> 30  2017-06-30 credit_card        68375
#> 31  2017-07-31 credit_card        68713
#> 32  2017-08-31 credit_card        68933
#> 33  2017-09-30 credit_card        69333
#> 34  2017-10-31 credit_card        69591
#> 35  2017-11-30 credit_card        70016
#> 36  2017-12-31 credit_card        70310
#> 37  2018-01-31 credit_card        70371
#> 38  2018-02-28 credit_card        70801
#> 39  2018-03-31 credit_card        70797
#> 40  2018-04-30 credit_card        71240
#> 41  2018-05-31 credit_card        71592
#> 42  2018-06-30 credit_card        71990
#> 43  2018-07-31 credit_card        71948
#> 44  2018-08-31 credit_card        72130
#> 45  2018-09-30 credit_card        72236
#> 46  2018-10-31 credit_card        72216
#> 47  2018-11-30 credit_card        72366
#> 48  2018-12-31 credit_card        72291
#> 49  2019-01-31 credit_card        72507
#> 50  2019-02-28 credit_card        72755
#> 51  2019-03-31 credit_card        72806
#> 52  2019-04-30 credit_card        72781
#> 53  2019-05-31 credit_card        72888
#> 54  2019-06-30 credit_card        72811
#> 55  2019-07-31 credit_card        72370
#> 56  2019-08-31 credit_card        72358
#> 57  2019-09-30 credit_card        72286
#> 58  2019-10-31 credit_card        72301
#> 59  2019-11-30 credit_card        71961
#> 60  2019-12-31 credit_card        72228
#> 61  2020-01-31 credit_card        72393
#> 62  2020-02-29 credit_card        72017
#> 63  2020-03-31 credit_card        69461
#> 64  2020-04-30 credit_card        64300
#> 65  2020-05-31 credit_card        62304
#> 66  2020-06-30 credit_card        61670
#> 67  2020-07-31 credit_card        62295
#> 68  2020-08-31 credit_card        62347
#> 69  2020-09-30 credit_card        61297
#> 70  2020-10-31 credit_card        60412
#> 71  2020-11-30 credit_card        59159
#> 72  2020-12-31 credit_card        58180
#> 73  2021-01-31 credit_card        56785
#> 74  2021-02-28 credit_card        55812
#> 75  2021-03-31 credit_card        55781
#> 76  2021-04-30 credit_card        55778
#> 77  2021-05-31 credit_card        56376
#> 78  2021-06-30 credit_card        56361
#> 79  2021-07-31 credit_card        57008
#> 80  2021-08-31 credit_card        57299
#> 81  2021-09-30 credit_card        57768
#> 82  2021-10-31 credit_card        58323
#> 83  2021-11-30 credit_card        58844
#> 84  2021-12-31 credit_card        58533
#> 85  2022-01-31 credit_card        58648
#> 86  2022-02-28 credit_card        59396
#> 87  2022-03-31 credit_card        60037
#> 88  2022-04-30 credit_card        60625
#> 89  2022-05-31 credit_card        61137
#> 90  2022-06-30 credit_card        61302
#> 91  2022-07-31 credit_card        61744
#> 92  2022-08-31 credit_card        62169
#> 93  2022-09-30 credit_card        62206
#> 94  2022-10-31 credit_card        62603
#> 95  2022-11-30 credit_card        63346
#> 96  2022-12-31 credit_card        63171
#> 97  2023-01-31 credit_card        63869
#> 98  2023-02-28 credit_card        64509
#> 99  2023-03-31 credit_card        64939
#> 100 2023-04-30 credit_card        65549
#> 101 2023-05-31 credit_card        65959
#> 102 2023-06-30 credit_card        66296
#> 103 2023-07-31 credit_card        66669
#> 104 2023-08-31 credit_card        67114
#> 105 2023-09-30 credit_card        67595
#> 106 2023-10-31 credit_card        68014
#> 107 2023-11-30 credit_card        68823
#> 108 2023-12-31 credit_card        69002
#> 109 2024-01-31 credit_card        69416
#> 110 2024-02-29 credit_card        69696
#> 111 2024-03-31 credit_card        70227
#> 112 2024-04-30 credit_card        70148
#> 113 2024-05-31 credit_card        70641
#> 114 2024-06-30 credit_card        70821
#> 115 2024-07-31 credit_card        71081
#> 116 2024-08-31 credit_card        71326
#> 117 2024-09-30 credit_card        71537
#> 118 2024-10-31 credit_card        71995
#> 119 2024-11-30 credit_card        71666
#> 120 2024-12-31 credit_card        71965
#> 121 2025-01-31 credit_card        72590
#> 122 2025-02-28 credit_card        73203
#> 123 2025-03-31 credit_card        73450
#> 124 2025-04-30 credit_card        74346
#> 125 2025-05-31 credit_card        74513
#> 126 2025-06-30 credit_card        74981
#> 127 2025-07-31 credit_card        75549
#> 128 2025-08-31 credit_card        76007
#> 129 2025-09-30 credit_card        76532
#> 130 2025-10-31 credit_card        77069
#> 131 2025-11-30 credit_card        77730
#> 132 2025-12-31 credit_card        78253
#> 133 2026-01-31 credit_card        78888
#> 134 2026-02-28 credit_card        79403
#> 135 2026-03-31 credit_card        79808
#> 136 2026-04-30 credit_card        79626
#> 137 2026-05-31 credit_card        80030
#> 138 2026-06-30 credit_card        81671
#> 139 2026-07-31 credit_card        82319
#> 140 2026-08-31 credit_card        83301
#> 141 2026-09-30 credit_card        83614
#> 142 2026-10-31 credit_card        84112
#> 143 2015-01-31       other       110192
#> 144 2015-02-28       other       109748
#> 145 2015-03-31       other       111078
#> 146 2015-04-30       other       111327
#> 147 2015-05-31       other       111958
#> 148 2015-06-30       other       112562
#> 149 2015-07-31       other       113558
#> 150 2015-08-31       other       114280
#> 151 2015-09-30       other       113520
#> 152 2015-10-31       other       114444
#> 153 2015-11-30       other       115054
#> 154 2015-12-31       other       115406
#> 155 2016-01-31       other       116462
#> 156 2016-02-29       other       117584
#> 157 2016-03-31       other       118710
#> 158 2016-04-30       other       119431
#> 159 2016-05-31       other       120120
#> 160 2016-06-30       other       121184
#> 161 2016-07-31       other       121698
#> 162 2016-08-31       other       122602
#> 163 2016-09-30       other       123413
#> 164 2016-10-31       other       124156
#> 165 2016-11-30       other       125785
#> 166 2016-12-31       other       126432
#> 167 2017-01-31       other       127418
#> 168 2017-02-28       other       128710
#> 169 2017-03-31       other       130039
#> 170 2017-04-30       other       130543
#> 171 2017-05-31       other       131882
#> 172 2017-06-30       other       132550
#> 173 2017-07-31       other       133271
#> 174 2017-08-31       other       134255
#> 175 2017-09-30       other       135325
#> 176 2017-10-31       other       136427
#> 177 2017-11-30       other       137328
#> 178 2017-12-31       other       138398
#> 179 2018-01-31       other       138715
#> 180 2018-02-28       other       140075
#> 181 2018-03-31       other       140880
#> 182 2018-04-30       other       141687
#> 183 2018-05-31       other       142570
#> 184 2018-06-30       other       143265
#> 185 2018-07-31       other       143806
#> 186 2018-08-31       other       144512
#> 187 2018-09-30       other       145649
#> 188 2018-10-31       other       145745
#> 189 2018-11-30       other       146285
#> 190 2018-12-31       other       146775
#> 191 2019-01-31       other       147470
#> 192 2019-02-28       other       147189
#> 193 2019-03-31       other       147824
#> 194 2019-04-30       other       148284
#> 195 2019-05-31       other       148622
#> 196 2019-06-30       other       149238
#> 197 2019-07-31       other       149762
#> 198 2019-08-31       other       151776
#> 199 2019-09-30       other       152212
#> 200 2019-10-31       other       152733
#> 201 2019-11-30       other       153356
#> 202 2019-12-31       other       152082
#> 203 2020-01-31       other       152545
#> 204 2020-02-29       other       153193
#> 205 2020-03-31       other       151900
#> 206 2020-04-30       other       148320
#> 207 2020-05-31       other       145583
#> 208 2020-06-30       other       145028
#> 209 2020-07-31       other       145300
#> 210 2020-08-31       other       145223
#> 211 2020-09-30       other       145279
#> 212 2020-10-31       other       145221
#> 213 2020-11-30       other       144126
#> 214 2020-12-31       other       144006
#> 215 2021-01-31       other       143266
#> 216 2021-02-28       other       142787
#> 217 2021-03-31       other       142475
#> 218 2021-04-30       other       140954
#> 219 2021-05-31       other       141010
#> 220 2021-06-30       other       140972
#> 221 2021-07-31       other       141043
#> 222 2021-08-31       other       141246
#> 223 2021-09-30       other       140919
#> 224 2021-10-31       other       139050
#> 225 2021-11-30       other       139371
#> 226 2021-12-31       other       139929
#> 227 2022-01-31       other       139871
#> 228 2022-02-28       other       140096
#> 229 2022-03-31       other       140358
#> 230 2022-04-30       other       141101
#> 231 2022-05-31       other       141308
#> 232 2022-06-30       other       141882
#> 233 2022-07-31       other       142589
#> 234 2022-08-31       other       142737
#> 235 2022-09-30       other       143203
#> 236 2022-10-31       other       143429
#> 237 2022-11-30       other       143418
#> 238 2022-12-31       other       143683
#> 239 2023-01-31       other       145286
#> 240 2023-02-28       other       146000
#> 241 2023-03-31       other       146816
#> 242 2023-04-30       other       147724
#> 243 2023-05-31       other       147832
#> 244 2023-06-30       other       148960
#> 245 2023-07-31       other       149492
#> 246 2023-08-31       other       150233
#> 247 2023-09-30       other       150924
#> 248 2023-10-31       other       151680
#> 249 2023-11-30       other       152547
#> 250 2023-12-31       other       150463
#> 251 2024-01-31       other       151743
#> 252 2024-02-29       other       152454
#> 253 2024-03-31       other       153158
#> 254 2024-04-30       other       156861
#> 255 2024-05-31       other       157992
#> 256 2024-06-30       other       158855
#> 257 2024-07-31       other       159470
#> 258 2024-08-31       other       160047
#> 259 2024-09-30       other       160910
#> 260 2024-10-31       other       160647
#> 261 2024-11-30       other       160872
#> 262 2024-12-31       other       161614
#> 263 2025-01-31       other       162235
#> 264 2025-02-28       other       162645
#> 265 2025-03-31       other       162611
#> 266 2025-04-30       other       163157
#> 267 2025-05-31       other       163704
#> 268 2025-06-30       other       164449
#> 269 2025-07-31       other       165251
#> 270 2025-08-31       other       165982
#> 271 2025-09-30       other       166527
#> 272 2025-10-31       other       167486
#> 273 2025-11-30       other       168496
#> 274 2025-12-31       other       169570
#> 275 2026-01-31       other       170487
#> 276 2026-02-28       other       171195
#> 277 2026-03-31       other       172292
#> 278 2026-04-30       other       173873
#> 279 2026-05-31       other       175047
#> 280 2026-06-30       other       174833
#> 281 2026-07-31       other       175516
#> 282 2026-08-31       other       176475
#> 283 2026-09-30       other       177472
#> 284 2026-10-31       other       178475
#> 285 2015-01-31       total       171496
#> 286 2015-02-28       total       171166
#> 287 2015-03-31       total       172598
#> 288 2015-04-30       total       173105
#> 289 2015-05-31       total       173753
#> 290 2015-06-30       total       174501
#> 291 2015-07-31       total       176154
#> 292 2015-08-31       total       176817
#> 293 2015-09-30       total       176215
#> 294 2015-10-31       total       177267
#> 295 2015-11-30       total       178172
#> 296 2015-12-31       total       178841
#> 297 2016-01-31       total       180206
#> 298 2016-02-29       total       181378
#> 299 2016-03-31       total       183053
#> 300 2016-04-30       total       183756
#> 301 2016-05-31       total       184891
#> 302 2016-06-30       total       186259
#> 303 2016-07-31       total       187092
#> 304 2016-08-31       total       188327
#> 305 2016-09-30       total       189058
#> 306 2016-10-31       total       190431
#> 307 2016-11-30       total       192362
#> 308 2016-12-31       total       193201
#> 309 2017-01-31       total       194407
#> 310 2017-02-28       total       196007
#> 311 2017-03-31       total       197698
#> 312 2017-04-30       total       198559
#> 313 2017-05-31       total       200016
#> 314 2017-06-30       total       200925
#> 315 2017-07-31       total       201985
#> 316 2017-08-31       total       203188
#> 317 2017-09-30       total       204658
#> 318 2017-10-31       total       206018
#> 319 2017-11-30       total       207345
#> 320 2017-12-31       total       208707
#> 321 2018-01-31       total       209086
#> 322 2018-02-28       total       210876
#> 323 2018-03-31       total       211676
#> 324 2018-04-30       total       212927
#> 325 2018-05-31       total       214162
#> 326 2018-06-30       total       215256
#> 327 2018-07-31       total       215754
#> 328 2018-08-31       total       216642
#> 329 2018-09-30       total       217885
#> 330 2018-10-31       total       217960
#> 331 2018-11-30       total       218650
#> 332 2018-12-31       total       219066
#> 333 2019-01-31       total       219977
#> 334 2019-02-28       total       219944
#> 335 2019-03-31       total       220630
#> 336 2019-04-30       total       221065
#> 337 2019-05-31       total       221510
#> 338 2019-06-30       total       222049
#> 339 2019-07-31       total       222132
#> 340 2019-08-31       total       224134
#> 341 2019-09-30       total       224498
#> 342 2019-10-31       total       225034
#> 343 2019-11-30       total       225317
#> 344 2019-12-31       total       224310
#> 345 2020-01-31       total       224938
#> 346 2020-02-29       total       225211
#> 347 2020-03-31       total       221361
#> 348 2020-04-30       total       212619
#> 349 2020-05-31       total       207888
#> 350 2020-06-30       total       206698
#> 351 2020-07-31       total       207595
#> 352 2020-08-31       total       207569
#> 353 2020-09-30       total       206576
#> 354 2020-10-31       total       205633
#> 355 2020-11-30       total       203285
#> 356 2020-12-31       total       202187
#> 357 2021-01-31       total       200051
#> 358 2021-02-28       total       198600
#> 359 2021-03-31       total       198255
#> 360 2021-04-30       total       196732
#> 361 2021-05-31       total       197385
#> 362 2021-06-30       total       197332
#> 363 2021-07-31       total       198051
#> 364 2021-08-31       total       198545
#> 365 2021-09-30       total       198687
#> 366 2021-10-31       total       197373
#> 367 2021-11-30       total       198215
#> 368 2021-12-31       total       198462
#> 369 2022-01-31       total       198519
#> 370 2022-02-28       total       199492
#> 371 2022-03-31       total       200395
#> 372 2022-04-30       total       201725
#> 373 2022-05-31       total       202445
#> 374 2022-06-30       total       203184
#> 375 2022-07-31       total       204333
#> 376 2022-08-31       total       204905
#> 377 2022-09-30       total       205410
#> 378 2022-10-31       total       206033
#> 379 2022-11-30       total       206764
#> 380 2022-12-31       total       206854
#> 381 2023-01-31       total       209155
#> 382 2023-02-28       total       210508
#> 383 2023-03-31       total       211756
#> 384 2023-04-30       total       213273
#> 385 2023-05-31       total       213791
#> 386 2023-06-30       total       215256
#> 387 2023-07-31       total       216161
#> 388 2023-08-31       total       217347
#> 389 2023-09-30       total       218519
#> 390 2023-10-31       total       219694
#> 391 2023-11-30       total       221370
#> 392 2023-12-31       total       219465
#> 393 2024-01-31       total       221159
#> 394 2024-02-29       total       222150
#> 395 2024-03-31       total       223385
#> 396 2024-04-30       total       227009
#> 397 2024-05-31       total       228633
#> 398 2024-06-30       total       229675
#> 399 2024-07-31       total       230551
#> 400 2024-08-31       total       231372
#> 401 2024-09-30       total       232447
#> 402 2024-10-31       total       232642
#> 403 2024-11-30       total       232538
#> 404 2024-12-31       total       233579
#> 405 2025-01-31       total       234825
#> 406 2025-02-28       total       235848
#> 407 2025-03-31       total       236061
#> 408 2025-04-30       total       237503
#> 409 2025-05-31       total       238216
#> 410 2025-06-30       total       239430
#> 411 2025-07-31       total       240800
#> 412 2025-08-31       total       241989
#> 413 2025-09-30       total       243059
#> 414 2025-10-31       total       244555
#> 415 2025-11-30       total       246226
#> 416 2025-12-31       total       247824
#> 417 2026-01-31       total       249376
#> 418 2026-02-28       total       250598
#> 419 2026-03-31       total       252100
#> 420 2026-04-30       total       253499
#> 421 2026-05-31       total       255077
#> 422 2026-06-30       total       256504
#> 423 2026-07-31       total       257834
#> 424 2026-08-31       total       259776
#> 425 2026-09-30       total       261086
#> 426 2026-10-31       total       262587
options(op)
# }
```
