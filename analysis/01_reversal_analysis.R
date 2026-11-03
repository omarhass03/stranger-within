# The Stranger Within: Can People Anticipate Their Own Preference Reversals?
# Main analysis pipeline for the paper (Hassan, July 2026).
#
# Input:  data/stranger_within_deidentified.csv  (de-identified Qualtrics export)
# Output: console results for H0 (directional reversals), H1 (metacognitive
#         resolution), H3 (reactivity), a specification curve, and a GLMM
#         sensitivity check; figures/ 1_asymmetry.png, 2_resolution.png,
#         3_specification_curve.png, paper_figures.pdf
#
# Run from the repository root:  Rscript analysis/01_reversal_analysis.R
#
# Confirmatory tests are conducted at the participant level to avoid
# pseudo-replication; the Type-2 AUROC uses a participant-clustered bootstrap;
# the mixed-effects model is reported as a sensitivity check only (see the
# paper's "Analytic approach" section).

# 1. Setup ---------------------------------------------------------------

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(tidyr)
  library(purrr)
  library(ggplot2)
  library(lme4)
})

data_file <- "data/stranger_within_deidentified.csv"
fig_dir <- "figures"

accent <- "#0E6E63"
ink <- "#1F2933"
warm <- "#C46A1B"

set.seed(42)

# Qualtrics stores numbers as text, sometimes with comma decimals
to_number <- function(x) {
  suppressWarnings(as.numeric(gsub(",", ".", trimws(as.character(x)))))
}

rule_line <- function() cat("\n", strrep("=", 74), "\n", sep = "")

section <- function(title) {
  rule_line()
  cat("  ", toupper(title), "\n", sep = "")
  rule_line()
}

fmt_p <- function(p) ifelse(p < 1e-4, "< 0.0001", sprintf("%.4f", p))

if (!dir.exists(fig_dir)) dir.create(fig_dir)

theme_set(theme_minimal(base_size = 14))
theme_paper <- theme(
  plot.title = element_text(face = "bold", colour = ink),
  plot.subtitle = element_text(colour = "grey35"),
  plot.caption = element_text(colour = "grey55"),
  panel.grid.minor = element_blank()
)

# 2. Load and clean ------------------------------------------------------

raw <- suppressWarnings(read_csv(data_file, show_col_types = FALSE, progress = FALSE))
raw <- raw[raw$Finished %in% c("True", "False"), ]  # drop 2 Qualtrics meta rows

clean <- raw %>%
  filter(
    !grepl("Preview|Test", Status),
    Finished == "True",
    grepl("^Yes", Q32)  # Q32 = consent
  )

# 3. Reshape to person x pair and score reversals ------------------------

conf_cols <- c("CONF_1_1", "CONF_2_1", "CONF_3_1", "CONF_4_1", "CONF_5_1", "CONF_6_1")
p_bet_prize <- c(4, 6, 8, 3, 5, 7)
d_bet_prize <- c(10, 16, 24, 10, 16, 20)

trials <- map_dfr(1:6, function(pair_idx) {
  tibble(
    id = clean$ResponseId,
    split = clean$Split,
    familiar = clean$Q33,
    duration = to_number(clean$`Duration (in seconds)`),
    pair = pair_idx,
    choice = clean[[paste0("CHOICE_", pair_idx)]],
    price_p = to_number(clean[[paste0("PRICE_", pair_idx, "P")]]),
    price_d = to_number(clean[[paste0("PRICE_", pair_idx, "D")]]),
    conf = to_number(clean[[conf_cols[pair_idx]]]),
    p_prize = p_bet_prize[pair_idx],
    d_prize = d_bet_prize[pair_idx]
  )
}) %>%
  mutate(
    chose_p = choice == "Bet A",
    over_max = (price_p > p_prize) | (price_d > d_prize),  # priced above best outcome
    reversal = case_when(
      is.na(price_p) | is.na(price_d) ~ NA_real_,
      price_p == price_d ~ 0,
      chose_p & price_d > price_p ~ 1,
      !chose_p & price_p > price_d ~ 1,
      TRUE ~ 0
    ),
    outcome = case_when(
      reversal == 1 & chose_p ~ "Predicted",
      reversal == 1 & !chose_p ~ "Unpredicted",
      reversal == 0 ~ "Consistent",
      TRUE ~ NA_character_
    ),
    rated = !is.na(conf)
  ) %>%
  filter(!is.na(reversal))

# Comprehension exclusion, set after inspecting the prices; every result is
# reported with and without it. A participant is dropped if they ever priced a
# gamble above its maximum possible payoff (a comprehension failure).
excluded_ids <- trials %>%
  group_by(id) %>%
  summarise(failed = any(over_max), .groups = "drop") %>%
  filter(failed) %>%
  pull(id)

comprehending <- trials %>% filter(!id %in% excluded_ids)

n_participants <- function(d) n_distinct(d$id)

# 4. Type-2 AUROC with participant-clustered bootstrap -------------------

# P(confidence on a consistent choice > confidence on a reversed choice)
type2_auroc <- function(conf, rev) {
  c0 <- conf[rev == 0]
  c1 <- conf[rev == 1]
  if (length(c0) < 1 || length(c1) < 1) return(NA_real_)
  mean(outer(c0, c1, function(a, b) (a > b) + 0.5 * (a == b)))
}

# Resamples participants, not trials, so the CI respects clustering
boot_auroc_ci <- function(rated_trials, n_boot = 2000) {
  by_id <- split(rated_trials[, c("conf", "reversal")], rated_trials$id)
  ids <- names(by_id)
  draws <- vapply(seq_len(n_boot), function(i) {
    resampled <- do.call(rbind, by_id[sample(ids, length(ids), replace = TRUE)])
    type2_auroc(resampled$conf, resampled$reversal)
  }, numeric(1))
  draws <- draws[is.finite(draws)]
  c(
    auc = type2_auroc(rated_trials$conf, rated_trials$reversal),
    lo = unname(quantile(draws, 0.025)),
    hi = unname(quantile(draws, 0.975))
  )
}

# 5. Descriptives ---------------------------------------------------------

section("Sample & data quality")
cat(sprintf(
  "Usable participants: %d   (Split A = %d, B = %d)\n",
  n_participants(trials), sum(clean$Split == "A"), sum(clean$Split == "B")
))
cat(sprintf(
  "Excluded for pricing a gamble above its max payoff: %d (%.0f%%)\n",
  length(excluded_ids), 100 * length(excluded_ids) / n_participants(trials)
))
cat(sprintf("Comprehending sample: %d participants\n", n_participants(comprehending)))
cat("Prior familiarity (Q33): ")
print(table(clean$Q33))

# 6. H0: reversals occur and are directional ------------------------------

section("H0 · Preference reversals occur and are directional")

report_directionality <- function(d, label) {
  rev_rate <- mean(d$reversal)
  n_pred <- sum(d$outcome == "Predicted")
  n_unpred <- sum(d$outcome == "Unpredicted")
  direction_test <- binom.test(n_pred, n_pred + n_unpred, 0.5)
  cat(sprintf(
    "[%s]  reversal rate = %.1f%%  |  predicted = %d, unpredicted = %d (%.0f%% predicted)\n",
    label, 100 * rev_rate, n_pred, n_unpred, 100 * n_pred / (n_pred + n_unpred)
  ))
  cat(sprintf(
    "        exact binomial (H0: 50/50 direction): p %s\n",
    fmt_p(direction_test$p.value)
  ))
  # participant-level sign test: is predicted > unpredicted within people?
  per_person <- d %>%
    group_by(id) %>%
    summarise(
      n_pred = sum(outcome == "Predicted"),
      n_unpred = sum(outcome == "Unpredicted"),
      .groups = "drop"
    ) %>%
    mutate(sign = sign(n_pred - n_unpred)) %>%
    filter(sign != 0)
  sign_test <- binom.test(sum(per_person$sign > 0), nrow(per_person), 0.5)
  cat(sprintf(
    "        participant-level sign test: %d/%d people show predicted>unpredicted, p %s\n",
    sum(per_person$sign > 0), nrow(per_person), fmt_p(sign_test$p.value)
  ))
}

report_directionality(trials, "full n=76")
report_directionality(comprehending, sprintf("comprehending n=%d", n_participants(comprehending)))

# 7. H1: metacognitive resolution ------------------------------------------

section("H1 · Do people sense which of their own choices will reverse?")

report_resolution <- function(d, label) {
  rated_trials <- d %>% filter(rated)
  conf_consistent <- mean(rated_trials$conf[rated_trials$reversal == 0])
  conf_reversed <- mean(rated_trials$conf[rated_trials$reversal == 1])
  auroc_ci <- boot_auroc_ci(rated_trials, n_boot = 2000)
  cat(sprintf(
    "[%s]  mean confidence: consistent = %.1f, reversed = %.1f  (diff = %+.1f)\n",
    label, conf_consistent, conf_reversed, conf_consistent - conf_reversed
  ))
  cat(sprintf(
    "        Type-2 AUROC = %.3f  [95%% CI %.3f, %.3f]  (0.5 = no insight)\n",
    auroc_ci["auc"], auroc_ci["lo"], auroc_ci["hi"]
  ))
  # simplest confirmation: sign test among participants with both outcomes
  per_person <- rated_trials %>%
    group_by(id) %>%
    summarise(
      n_consistent = sum(reversal == 0),
      n_reversed = sum(reversal == 1),
      conf_gap = mean(conf[reversal == 0]) - mean(conf[reversal == 1]),
      .groups = "drop"
    ) %>%
    filter(n_consistent > 0, n_reversed > 0, !is.na(conf_gap), conf_gap != 0)
  sign_test <- binom.test(sum(per_person$conf_gap > 0), nrow(per_person), 0.5)
  cat(sprintf(
    "        participant sign test: %d/%d people less sure on reversed, p %s\n",
    sum(per_person$conf_gap > 0), nrow(per_person), fmt_p(sign_test$p.value)
  ))
}

report_resolution(trials, "full n=76")
report_resolution(comprehending, sprintf("comprehending n=%d", n_participants(comprehending)))

# 8. H3: reactivity control -----------------------------------------------

section("H3 · Did asking for confidence change reversal behaviour?")

report_reactivity <- function(d, label) {
  per_person <- d %>%
    group_by(id) %>%
    summarise(
      rated_rate = mean(reversal[rated]),
      unrated_rate = mean(reversal[!rated]),
      .groups = "drop"
    ) %>%
    filter(!is.na(rated_rate), !is.na(unrated_rate))
  wilcox <- suppressWarnings(
    wilcox.test(per_person$rated_rate, per_person$unrated_rate, paired = TRUE)
  )
  cat(sprintf(
    "[%s]  mean reversal rate: rated = %.1f%%, unrated = %.1f%%\n",
    label, 100 * mean(per_person$rated_rate), 100 * mean(per_person$unrated_rate)
  ))
  cat(sprintf(
    "        Wilcoxon signed-rank (paired, per participant): p %s  (want n.s.)\n",
    fmt_p(wilcox$p.value)
  ))
}

report_reactivity(trials, "full n=76")
report_reactivity(comprehending, sprintf("comprehending n=%d", n_participants(comprehending)))

# 9. Specification curve: H1 across exclusion rules ------------------------

section("Specification curve · resolution effect across reasonable exclusion rules")

exclusion_flags <- trials %>%
  group_by(id) %>%
  summarise(
    over = any(over_max),
    cap = mean(c(price_p, price_d) == 30, na.rm = TRUE) >= 0.5,
    flat = {
      cf <- conf[rated]
      length(cf) > 0 && length(unique(cf)) == 1
    },
    fast = first(duration) < 60,
    .groups = "drop"
  )

specs <- list(
  "Full sample (no exclusions)"          = rep(TRUE, nrow(exclusion_flags)),
  "Excl. priced > max payoff (primary)"  = !exclusion_flags$over,
  "Excl. >=50% prices at the cap"        = !exclusion_flags$cap,
  "Excl. flat confidence"                = !exclusion_flags$flat,
  "Excl. completed < 60 s"               = !exclusion_flags$fast,
  "Excl. over-max OR fast"               = !(exclusion_flags$over | exclusion_flags$fast),
  "Excl. over-max OR flat"               = !(exclusion_flags$over | exclusion_flags$flat),
  "Excl. over-max OR cap OR fast"        = !(exclusion_flags$over | exclusion_flags$cap | exclusion_flags$fast)
)

spec_results <- imap_dfr(specs, function(keep, spec_name) {
  ids <- exclusion_flags$id[keep]
  rated_trials <- trials %>% filter(id %in% ids, rated)
  ci <- boot_auroc_ci(rated_trials, n_boot = 800)
  tibble(
    spec = spec_name, n = length(ids),
    auc = ci["auc"], lo = ci["lo"], hi = ci["hi"],
    sig = ci["lo"] > 0.5
  )
})

print(
  as.data.frame(spec_results %>% mutate(across(c(auc, lo, hi), ~ round(.x, 3)))),
  row.names = FALSE
)

# 10. GLMM sensitivity check ------------------------------------------------

section("Robustness · mixed-effects logistic (reported only as a sensitivity check)")

model_data <- comprehending %>%
  filter(rated) %>%
  mutate(conf_z = as.numeric(scale(conf)))
glmm <- suppressMessages(glmer(
  reversal ~ conf_z + (1 | id),
  data = model_data, family = binomial,
  control = glmerControl(optimizer = "bobyqa")
))
conf_coef <- summary(glmm)$coef["conf_z", ]
re_variance <- as.data.frame(VarCorr(glmm))$vcov[1]
cat(sprintf(
  "GLMM (comprehending): confidence OR/SD = %.2f, p %s;  participant RE variance = %.2f\n",
  exp(conf_coef[1]), fmt_p(conf_coef[4]), re_variance
))
cat("  Sensitivity check only: the conservative participant-level tests above\n")
cat("  are primary; the model's p-value is not treated as independent evidence.\n")

# 11. Figures ----------------------------------------------------------------

# Figure 1: directional asymmetry (headline result)
outcome_counts <- trials %>%
  count(outcome) %>%
  mutate(outcome = factor(outcome, c("Consistent", "Predicted", "Unpredicted")))
fig_asymmetry <- ggplot(outcome_counts, aes(outcome, n, fill = outcome)) +
  geom_col(width = 0.65) +
  geom_text(aes(label = n), vjust = -0.4, fontface = "bold") +
  scale_fill_manual(
    values = c(Consistent = "grey75", Predicted = accent, Unpredicted = warm),
    guide = "none"
  ) +
  labs(
    title = "Preference reversals are overwhelmingly directional",
    subtitle = "94% of reversals run the predicted way (choose safe, price risky higher) — not random noise",
    x = NULL, y = "Decisions",
    caption = sprintf("n = %d participants, %d decisions", n_participants(trials), nrow(trials))
  ) +
  theme_paper

# Figure 2: confidence by outcome (comprehending sample)
conf_by_outcome <- comprehending %>%
  filter(rated) %>%
  mutate(flip = ifelse(reversal == 1, "Reversed", "Consistent"))
fig_resolution <- ggplot(conf_by_outcome, aes(flip, conf, fill = flip)) +
  geom_boxplot(width = 0.5, outlier.shape = NA, alpha = 0.85) +
  geom_jitter(width = 0.08, height = 0, alpha = 0.4, colour = ink) +
  scale_fill_manual(values = c(Consistent = accent, Reversed = warm), guide = "none") +
  ylim(0, 100) +
  labs(
    title = "People are less sure on the choices that flip",
    subtitle = sprintf(
      "Confidence by outcome, comprehending sample (n = %d)",
      n_participants(comprehending)
    ),
    x = NULL, y = "Confidence (0–100)"
  ) +
  theme_paper

# Figure 3: specification curve
fig_spec_curve <- spec_results %>%
  mutate(spec = factor(spec, rev(spec))) %>%
  ggplot(aes(auc, spec, colour = sig)) +
  geom_vline(xintercept = 0.5, linetype = 2, colour = "grey55") +
  geom_errorbarh(aes(xmin = lo, xmax = hi), height = 0.25) +
  geom_point(size = 3) +
  scale_colour_manual(
    values = c(`TRUE` = accent, `FALSE` = "grey60"),
    name = "95% CI excludes 0.5"
  ) +
  labs(
    title = "Resolution effect across exclusion rules",
    subtitle = "Type-2 AUROC (participant-clustered bootstrap CI); 0.5 = no metacognitive insight",
    x = "Type-2 AUROC", y = NULL
  ) +
  theme_paper +
  theme(legend.position = "bottom")

figures <- list(
  "1_asymmetry" = fig_asymmetry,
  "2_resolution" = fig_resolution,
  "3_specification_curve" = fig_spec_curve
)
for (name in names(figures)) {
  suppressMessages(ggsave(
    file.path(fig_dir, paste0(name, ".png")),
    figures[[name]], width = 8, height = 5, dpi = 150
  ))
}
pdf(file.path(fig_dir, "paper_figures.pdf"), width = 8, height = 5)
for (fig in figures) print(fig)
invisible(dev.off())

section("Done — figures written to figures/")
