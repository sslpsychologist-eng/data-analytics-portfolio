# Python for business & data analytics

**Technology:** Python 3, Pandas, Jupyter. **Origin:** IT Academy, Sprint 7 (revised coursework).

Six small case studies demonstrate modular programming, validation, dictionary-based mapping and data analysis. The notebook and function names are in Catalan.

| Case | Techniques |
|---|---|
| Recruitment | Input validation, weighted score, sorting |
| Marketing | Dictionary mapping, risk segmentation, group comparison |
| Patient prioritization | String cleaning, validation, scoring |
| Insurance | Data enrichment, pricing rules, ranking |
| Password generation | Parameter validation, secure random selection |
| Football results | TSV ingestion, aggregation, missing-value handling |

## Run
```bash
python -m pip install -r requirements.txt
jupyter notebook business_analytics.ipynb
```
Keep `historic_partits.txt` alongside the notebook and use Run All. Recruitment uses simulated input, so it does not pause for prompts. The notebook includes executed outputs and assertions.

## Verified results
The supplied file contains 500 matches and 20 teams. Girona FC leads with 96 points; Figueres scored the most goals (161); Vilafranca conceded the most (172). The total goals scored equal the total conceded, and wins equal losses.

## Scope
Names in the case-study examples have been replaced with demo identifiers. The recruitment, marketing, clinical and insurance scores are illustrative rules, not validated real-world decision systems. No generated password is displayed or saved. The sports file is the original course input supplied for the exercise; confirm redistribution permission before making it public.
