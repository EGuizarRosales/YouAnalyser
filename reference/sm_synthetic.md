# Synthetic Swissmilk Milch & Umwelt Study Data (Synthetic)

Synthetic data generated from the 2024 wave of the Swissmilk study
"Milch & Umwelt" (137241 Schweizer Milchproduzenten SMP, Milch & Umwelt
2024). The study includes a segmentation of respondents into four
nutrition types based on 20 attitude items towards nutrition (`F50_0_1`
to `F50_0_20`). The data includes the original segment membership
(`cluster_benchmark`), the segmentation variables, profiling variables
and sociodemographics. It is the example data of the `seg_` functions
and of
[`vignette("seg")`](https://eguizarrosales.github.io/YouAnalyser/articles/seg.md).

## Usage

``` r
sm_synthetic
```

## Format

### `sm_synthetic`

A tibble (haven-labelled) with 1,401 rows and 75 columns:

- id:

  unique identifier for each respondent, starting from 1

- weight:

  survey weight

- cluster_benchmark:

  segment membership from the original 2024 analysis (1: Ausgewogener
  Omnivore, 2: Nachhaltig-Ökologischer Geniesser, 3: Pragmatiker, 4:
  Preisbewusster Carnivore)

- gender:

  gender (1: Männer, 2: Frauen)

- age:

  age in years

- age_group:

  age group (1: 16-34 Jahre, 2: 35-49 Jahre, 3: 50+ Jahre)

- region:

  language region (1: D-CH, 2: W-CH)

- education:

  education (1: tief, 2: mittel, 3: hoch)

- F50_0_1, ..., F50_0_20:

  Segmentation variables. Main question: Inwiefern treffen die folgenden
  Aussagen auf Sie zu? (1: Stimme überhaupt nicht zu - 10: Stimme voll
  und ganz zu); F50_0_1: "Ich bin ein richtiger Feinschmecker und achte
  auf das Geschmackserlebnis beim Essen.", ..., F50_0_20: "Ich
  interessiere mich für die nachhaltige Ernährung."

- F1_0_1, ..., F1_0_10:

  Consumption frequency of food groups. Main question: Wie oft essen Sie
  durchschnittlich die folgenden Nahrungsmittel? (1: mehrmals täglich -
  10: nie); F1_0_1: "Fleisch", ..., F1_0_10: "Fleischersatzprodukte"

- F50c_1, ..., F50c_4:

  Attitudes towards milk and dairy products (1: Stimme überhaupt nicht
  zu - 10: Stimme voll und ganz zu); F50c_1: "Milch und Milchprodukte
  sind gesund.", ..., F50c_4: "Milch und Milchprodukte verbinde ich mit
  Genuss."

- F4_1:

  Ich habe mein Einkaufsverhalten in den letzten 24 Monaten verändert,
  indem ich heute nachhaltiger einkaufe. (1: trifft überhaupt nicht zu -
  10: trifft voll und ganz zu)

- F40_0_x_1, ..., F40_0_x_99:

  Diets followed in the household (0: No, 1: Yes), for x = 1:
  vegetarian, 2: vegan, 3: flexitarian, 6: lactose intolerance, 7: other
  food intolerances/allergies, 8: weight loss diet; suffix 1: "Befolge
  ich selber", 2: "Befolgt jemand anderes aus dem Haushalt", 3: "Befolgt
  niemand aus dem Haushalt", 99: "weiss nicht/keine Angabe"

- F12_0_1, ..., F12_0_7, F12_0_9:

  Attitudes towards environment and climate (1: Stimme überhaupt nicht
  zu - 10: Stimme voll und ganz zu); F12_0_1: "Ich vertraue den Labels,
  welche auf den Lebensmitteln zu finden sind.", ..., F12_0_9: "Ich
  vertraue den Schweizer Lebensmitteln."

## Details

The data was generated with
[`synthpop::syn()`](https://rdrr.io/pkg/synthpop/man/syn.html) (CART
method, seed 123) from the respondents of the 2024 wave (see
`data-raw/sm_synthetic.R`). The segment membership (`cluster_benchmark`)
was synthesized first, so that all other variables depend on it as in
the original data. The data reproduces the distributions of and the
relationships between the variables, but contains no real respondents.

All "weiss nicht / keine Angabe" answers (code 99) were recoded to `NA`,
so the attitude items contain missing values. Prepare them for a cluster
analysis with
[`seg_prep_data()`](https://eguizarrosales.github.io/YouAnalyser/reference/seg_prep_data.md),
e.g. with `missing = "mice"`. The attitude items show only a weak
cluster structure, which is typical for real survey data; see
[sim_segments](https://eguizarrosales.github.io/YouAnalyser/reference/sim_segments.md)
for data with a clear cluster structure. The data is also available as
an SPSS file:
`system.file("extdata", "sm_synthetic.sav", package = "YouAnalyser")`.

## See also

Other datasets:
[`bkw_bin`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin.md),
[`bkw_bin_outcome`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_outcome.md),
[`bkw_bin_predictors`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_bin_predictors.md),
[`bkw_labels`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_labels.md),
[`bkw_missings`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_missings.md),
[`bkw_processed`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_processed.md),
[`bkw_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_synthetic.md),
[`bkw_unlabelled`](https://eguizarrosales.github.io/YouAnalyser/reference/bkw_unlabelled.md),
[`chm_synthetic`](https://eguizarrosales.github.io/YouAnalyser/reference/chm_synthetic.md),
[`deka_sample`](https://eguizarrosales.github.io/YouAnalyser/reference/deka_sample.md),
[`sim_segments`](https://eguizarrosales.github.io/YouAnalyser/reference/sim_segments.md),
[`yougov_colors`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_colors.md),
[`yougov_palette`](https://eguizarrosales.github.io/YouAnalyser/reference/yougov_palette.md)

## Examples

``` r
# Segment sizes of the original analysis
table(sjlabelled::as_label(sm_synthetic$cluster_benchmark))
#> 
#>             Ausgewogener Omnivore Nachhaltig-Ökologischer Geniesser 
#>                               410                               370 
#>                       Pragmatiker          Preisbewusster Carnivore 
#>                               365                               256 

# Missing values in the segmentation variables
colSums(is.na(dplyr::select(sm_synthetic, dplyr::starts_with("F50_0_"))))
#>  F50_0_1  F50_0_2  F50_0_3  F50_0_4  F50_0_5  F50_0_6  F50_0_7  F50_0_8 
#>       31       29       24       75       20       29       20       46 
#>  F50_0_9 F50_0_10 F50_0_11 F50_0_12 F50_0_13 F50_0_14 F50_0_15 F50_0_16 
#>       42       38       78       94       25       24       25       35 
#> F50_0_17 F50_0_18 F50_0_19 F50_0_20 
#>       42       28       47       46 
```
