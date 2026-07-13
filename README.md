# The Stranger Within: Can People Anticipate Their Own Preference Reversals?

**Omar Hassan** · Barcelona School of Economics · July 2026

Behavioral experiment (N = 76) and analysis pipeline for a solo-authored course
research project in Behavioural Decision Making II.

## Question

Preference reversals — choosing one gamble but assigning a higher price to a
different one — are among the most durable violations of procedure invariance in
behavioral decision research. A separate literature shows people are largely
blind to their own biases. This study asks the question that sits between the
two: **decision by decision, can people tell which of their own choices are
about to reverse?** That is a question of metacognitive *resolution* (ranking
one's solid choices above one's shaky ones), not metacognitive *bias* (average
over- or under-confidence).

## Design

Online experiment built in Qualtrics, fully within-participant:

1. **Choice** — six pairs of gambles, each matching a P-bet (e.g., 95% chance of
   €4) against a $-bet (e.g., 40% chance of €10) with closely matched expected
   values.
2. **Confidence** — participants rated confidence in three of the six choices
   (0–100), with the rated triplet counterbalanced across two conditions
   (A: pairs 1, 3, 5; B: pairs 2, 4, 6), so unrated pairs serve as a
   within-participant reactivity control.
3. **Pricing** — after a filler task, participants stated a minimum selling
   price for each of the twelve gambles in randomized order.

A reversal is scored when a participant chooses one gamble but prices the other
strictly higher. Of 81 recorded responses, 76 were usable (previews, incompletes,
and one consent decline removed; 38 per condition). A pre-specified comprehension
criterion — pricing any gamble above its maximum possible payoff — excluded 23 of
76 participants (30%), leaving a "comprehending" sample of 53. All hypotheses are
reported for both samples.

## Key results

- **Reversals are real and directional (H0).** 53% of the 456 choice–price
  pairings reversed. Of 242 reversals, 227 (94%) ran in the direction predicted
  by the compatibility account versus 15 in the reverse direction (exact binomial
  *p* < .0001); 58 of 64 reversing participants leaned the predicted way (sign
  test *p* < .0001). Random indifference cannot produce this asymmetry.
- **Metacognitive resolution is weak and specification-dependent (H1).** Full
  sample: Type-2 AUROC = 0.554, 95% CI [0.459, 0.647] — no reliable effect.
  Comprehending sample: AUROC = 0.617, 95% CI [0.505, 0.719], but the
  participant-level sign test stays non-significant (16/25, *p* = .23) and a
  specification curve shows the interval excludes 0.5 only under exclusion rules
  containing the comprehension criterion.
- **No reactivity (H3).** Reversal rates did not differ between rated and
  unrated pairs (54.4% vs. 51.8%, paired Wilcoxon *p* = .50), so eliciting
  confidence did not distort the behavior it measured.
- **Sensitivity check.** A mixed-effects logistic regression (reversal on
  standardized confidence, participant random intercept) gives OR = 0.57 per SD
  (*p* = .038), same direction as the participant-level tests; it is reported
  for completeness, not treated as independent evidence.

Overall: a canonical anomaly replicates with unusual clarity, while introspective
access to one's own constructed preferences appears limited.

## Repository contents

| Path | Description |
|---|---|
| `paper/Hassan_2026_The_Stranger_Within.pdf` | Final paper (July 2026) |
| `paper/Hassan_2026_The_Stranger_Within.tex` | LaTeX source |
| `analysis/01_reversal_analysis.R` | Full analysis pipeline: cleaning, H0/H1/H3 tests, specification curve, GLMM sensitivity check, figures |
| `data/stranger_within_deidentified.csv` | De-identified response data (see `data/README.md`) |
| `figures/` | Paper figures (PNG + combined PDF), regenerable from the pipeline |

## Reproducing the analysis

Requires R (developed on 4.3) with `readr`, `dplyr`, `tidyr`, `purrr`,
`ggplot2`, and `lme4`. From the repository root:

```sh
Rscript analysis/01_reversal_analysis.R
```

This prints all statistics reported in the paper and regenerates the figures.
Bootstrap confidence intervals are seeded (`set.seed(42)`) and reproduce exactly.

## Data

The dataset is a de-identified derivative of the Qualtrics export: IP addresses,
geolocation, and recipient fields were never exported to it, and timestamps and
free-text filler responses were removed for publication. Remaining columns are
the randomly generated response ID, completion metadata used by the exclusion
rules, and the experimental responses. See `data/README.md` for the codebook.

## Contact

Omar Hassan · omrhass03@gmail.com ·
[linkedin.com/in/omar-hassan03](https://linkedin.com/in/omar-hassan03)
