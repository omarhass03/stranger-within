# The Stranger Within: Can People Anticipate Their Own Preference Reversals?

Omar Hassan · Barcelona School of Economics · July 2026

Behavioral experiment (N = 76) and analysis pipeline for a solo-authored course
research project in Behavioural Decision Making II.

## Question

A preference reversal happens when someone chooses one gamble but puts a higher
price on another. Reversals are among the most durable violations of procedure
invariance in behavioral decision research, and a separate literature finds that
people are largely blind to their own biases. This study asks whether, decision
by decision, people can tell which of their own choices are about to reverse.
That is a question of metacognitive resolution: whether people rank their solid
choices above their shaky ones. Average over- or under-confidence (metacognitive
bias) is a separate question that this study does not test.

## Design

Online experiment built in Qualtrics, fully within-participant:

1. Choice: six pairs of gambles, each matching a P-bet (for example, a 95% chance
   of €4) against a $-bet (for example, a 40% chance of €10) with closely matched
   expected values.
2. Confidence: participants rated their confidence in three of the six choices
   (0–100). The rated triplet was counterbalanced across two conditions
   (A: pairs 1, 3, 5; B: pairs 2, 4, 6), so the unrated pairs serve as a
   within-participant reactivity control.
3. Pricing: after a filler task, participants stated a minimum selling price for
   each of the twelve gambles in randomized order.

A reversal is scored when a participant chooses one gamble but prices the other
strictly higher. Of 81 recorded responses, 76 were usable after removing
previews, incomplete responses and one consent decline (38 per condition). A
comprehension rule, pricing any gamble above its maximum possible payoff,
flagged 23 of 76 participants (30%) and leaves a comprehending sample of 53. The
rule was set after the prices had been inspected, so every hypothesis is
reported for both samples.

## Key results

- Reversals are frequent and directional (H0). 53% of the 456 choice-price
  pairings reversed. Of 242 reversals, 227 (94%) ran in the direction the
  compatibility account predicts and 15 in the reverse direction (exact binomial
  *p* < .0001); 58 of 64 reversing participants leaned the predicted way (sign
  test *p* < .0001). Random indifference would not produce this asymmetry.
- Metacognitive resolution is weak and depends on the specification (H1). In the
  full sample the Type-2 AUROC is 0.554, 95% CI [0.459, 0.647], with no reliable
  effect. In the comprehending sample it is 0.617, 95% CI [0.505, 0.719], but the
  participant-level sign test is not significant (16/25, *p* = .23), and a
  specification curve shows the interval excludes 0.5 only under exclusion rules
  that include the comprehension rule.
- No reactivity (H3). Reversal rates did not differ between rated and unrated
  pairs (54.4% vs. 51.8%, paired Wilcoxon *p* = .50), so asking for confidence
  did not change the behavior it measured.
- Sensitivity check. A mixed-effects logistic regression (reversal on
  standardized confidence, participant random intercept) gives OR = 0.57 per SD
  (*p* = .038), in the same direction as the participant-level tests. It is
  reported for completeness and is not treated as independent evidence.

In short, the standard reversal pattern replicates clearly, and participants
showed little ability to foresee their own reversals.

## Repository contents

| Path | Description |
|---|---|
| `paper/Hassan_2026_The_Stranger_Within.pdf` | Paper, revised November 2026 (corrects the description of the exclusion rule; results unchanged) |
| `paper/Hassan_2026_The_Stranger_Within.tex` | LaTeX source of the revised paper |
| `paper/submitted/` | The version submitted for the course in July 2026 |
| `analysis/01_reversal_analysis.R` | Full analysis pipeline: cleaning, H0/H1/H3 tests, specification curve, GLMM sensitivity check, figures |
| `data/stranger_within_deidentified.csv` | De-identified response data (see `data/README.md`) |
| `figures/` | Paper figures (PNG + combined PDF), regenerable from the pipeline |

## Reproducing the analysis

Requires R (developed on 4.3) with `readr`, `dplyr`, `tidyr`, `purrr`,
`ggplot2`, and `lme4`. From the repository root:

```sh
Rscript analysis/01_reversal_analysis.R
```

This prints every statistic reported in the paper and regenerates the figures.
Bootstrap confidence intervals are seeded (`set.seed(42)`) and reproduce exactly.

## Data

The dataset is a de-identified derivative of the Qualtrics export. IP addresses,
geolocation and recipient fields were never exported to it, and timestamps and
free-text filler responses were removed before publication. The remaining
columns are the randomly generated response ID, the completion metadata used by
the exclusion rules, and the experimental responses. See `data/README.md` for
the codebook.

## Contact

Omar Hassan · omrhass03@gmail.com ·
[linkedin.com/in/omar-hassan03](https://linkedin.com/in/omar-hassan03)
