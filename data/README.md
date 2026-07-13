# Data codebook

`stranger_within_deidentified.csv` — one row per response, Qualtrics wide
format. The first two rows after the header are Qualtrics metadata (question
text and import IDs); the analysis script drops them on load.

| Column | Description |
|---|---|
| `Status` | Qualtrics response type (`IP Address` = normal response, `Survey Preview` = excluded preview) |
| `Duration (in seconds)` | Completion time, used only by the speed-based robustness exclusion |
| `Finished` | Whether the survey was completed |
| `ResponseId` | Random Qualtrics-generated response ID (clustering unit) |
| `Q32` | Consent item |
| `CHOICE_1`–`CHOICE_6` | Choice for each gamble pair (`Bet A` = P-bet, `Bet B` = $-bet) |
| `CONF_1_1`–`CONF_6_1` | Confidence in the choice, 0–100 (only 3 of 6 rated per participant) |
| `PRICE_1P`/`PRICE_1D`–`PRICE_6P`/`PRICE_6D` | Minimum selling price for the P-bet / $-bet of each pair |
| `Q33` | Prior familiarity with the preference-reversal phenomenon (Yes / Not Sure / No) |
| `Split` | Confidence-rating condition (A: pairs 1, 3, 5 rated; B: pairs 2, 4, 6) |

De-identification: the published file excludes start/end/recorded timestamps,
progress, distribution channel, browser language, and two free-text filler-task
items from the original export. No IP addresses, geolocation, contact fields, or
demographic data were ever collected into it. The original export is retained
privately by the author.
