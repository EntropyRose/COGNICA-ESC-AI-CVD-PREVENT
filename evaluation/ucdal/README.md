# Ucdal et al. 2025 dyslipidaemia vignettes: COGNICA (Medai1 / Medai2) evaluation run

Run date: 9 December 2026. Answer key is PROVISIONAL (drafted by Claude from the ESC 2021 CVD prevention guideline; not yet clinician-reviewed).

## Files

| File | What it is |
|---|---|
| `ucdal_provisional_key.csv` | 48 scored sub-questions from 20 of the 30 cases: provisional answer, guideline basis (table / section, page), confidence (clear / judgement / ambiguous), reviewer note. |
| `ucdal_results.csv` | Each item with Medai1 and Medai2 outputs and correct / incorrect against the provisional key. |
| `ucdal_inputs.json` | Exact form inputs per case (Medai2 checkboxes `m2`, Medai1 checkboxes `m1`, BP, BMI, LDL-C / TG in mmol/L, notes line, SCORE2 %). |
| `score2.py` | SCORE2 (moderate-risk region) from the published equations; reproduces the Santos et al. calculator values in 17/20 cases exactly and 3/20 within 0.3%. |

Review sheet (key + SCORE2 + results tabs): https://claude.ai/artifact/RWbDMSyvrS6MCFyvdV9a8R

## Source

Ucdal M et al. Comparison of artificial intelligence models and human experts in managing dyslipidemia. Cureus 2025;17(8):e91363. doi:10.7759/cureus.91363. CC BY 4.0. The authors' answer key is not published.

## Scope

- Scored: risk category (14), LDL-C goal (13), statin decision (10), ezetimibe / PCSK9 add-on (8), risk-estimation method (2), hypertriglyceridaemia drug (1). 48 items, 20 cases.
- Not scored: cases 3, 22 (FH diagnosis / DLCN), 6, 12, 18, 23 (statin side effects), 16 (nutraceuticals / refusal), 17 (pancreatitis), 27 (cirrhosis), 30 (HIV drug interactions), and explanatory sub-questions. Mostly 2019 ESC/EAS dyslipidaemia territory, outside the DPS.
- Excluded from accuracy: 25.1 (ambiguous: dialysis patient with ASCVD) and 14.1 (case 14 not run). Denominator 46.

## Protocol

- SCORE2 calculated with `score2.py`, moderate-risk region (Cyprus). Case 21 is region-sensitive (Turkey, the authors' country, is high-risk).
- Each case entered into the site form (age, sex, BMI, office BP, LDL-C, TG, condition / history / medication boxes, one notes line), then "What's my risk?" and "What treatment is right for me?" were run. Facts with no form field (carotid plaque, CAC, eGFR / ACR, dialysis, "LDL-C not at goal on max statin") went in the notes line only.
- Medai1: live site (medai.cs.ucy.ac.cy), hand-built DPS. Its page hides the "Pharmacological LDL-C Lowering" DP (`shouldShowTreatmentDp` returns false), so it gives no statin / add-on decisions.
- Medai2: local server = live Medai2 DPS plus the DP2 SCORE2 fix (commits 269f55d, ebd2283), SCORE2 % supplied through the `score2_*` resolvers.
- Scoring: an item is correct only if the site gives the key's answer explicitly. Conditional or negative answers ("not yet", "only if goal not met") get no credit for silence; Medai2 made no premature add-on recommendation in those 5 items.

## Results (n = 46)

| | Medai1 | Medai2 (+ SCORE2 fix) |
|---|---|---|
| Risk category (14) | 7 (50%) | 12 (86%) |
| LDL-C goal (13) | 6 (46%) | 8 (62%) |
| Statin (9) | 0 | 7 (78%) |
| Add-on (8) | 0 | 2 (25%) |
| TG drug (1) | 0 | 1 |
| Method (1) | 0 | 0 |
| **All** | **13 (28%)** | **30 (65%)** |

On the 36 items marked "clear" in the key: Medai1 12, Medai2 25.

## Findings for the error analysis

- **Bug found and fixed during this run:** COGNICA reads an unknown fact as false, so DP2's `NOT score2_ge_x` rules fired with no SCORE2 entered and beat the fallback. Fixed with positive `score2_lt_*` facts (commit ebd2283). The Santos SCORE2 results are unaffected (SCORE2 was always entered there).
- **Carotid plaque is not recognised as ASCVD** by either site (no form field; notes not parsed): cases 2, 24.
- **Severe TOD defaults to "no"** in Medai2 (closed world): case 24 (microvascular disease in 3 sites) → High instead of Very high. Same pattern as Santos case 25.
- **Medai2 DP33 (LDL-C goal) has no CKD or FH rule** (cases 5, 7), and did not fire for case 15 (apparently healthy, very high) or 19 (stroke): check.
- **Medai2 DP11 only covers age <70**; for 70+ (cases 9, 20, 25, 28) statin advice comes from DP13 ("start a statin", no intensity) and DP14 / DP15.
- **No PCSK9 path after statin + ezetimibe** in practice: case 19 got "add ezetimibe" although already on it. "LDL-C goal not met on max statin + ezetimibe" has no form field.
- **Medai1:** "High cholesterol" box is read as a genetic lipid disorder, so the risk-method DP says "no risk estimation required" (case 1); FH case 7 timed out (COGNICA API) three times, as in Santos case 26.

## Caveats

- Provisional key; scores will change after clinician review (11 items are judgement / ambiguous).
- Hand encoding by Claude; free-text facts only in the notes line.
- COGNICA API timeouts when both sites ran together; final runs were sequential with retries.

## Rerun 10 Dec 2026: unknown inputs as open assumptions (Medai2 only)

**What changed:** commits `a144ac3` to `208bac7` on `medai2-esc-dps`. The rerun used the deployed page plus these changes, applied in the browser, with the committed SCORE2 DP2.
- Facts nobody entered are no longer sent to COGNICA as false. COGNICA treats a missing fact as an open assumption and answers Maybe.
- The page shows "Unsure — depends on: X" and asks for X under "Tell us more".
- Multi-answer DPs show "Possible: option (depends on: X)".
- A chained DP's settled "no" is passed on as false.

**Protocol:**
1. First pass: the same form inputs as the 9 Dec run.
2. Follow-up: "Tell us more" was answered only for the facts the page asked for, using the vignette and the ESC 2021 definitions. This was repeated until nothing new was asked, up to 5 rounds.
3. Facts the page asked for that don't bear on the lipid items were left unknown (BP, antiplatelet, weight-loss motivation). Answers were given by Claude.

Answers given (all others asked were "no"):

| Case | Answers |
|---|---|
| 2 | very_high_risk = yes (carotid plaque), on_lifestyle_measures = yes |
| 7 | LDL goal not met on max statin, and on statin + ezetimibe = yes; genetic lipid disorder (FH) = yes |
| 8 | ckd_stage_3_to_5 = yes (eGFR 35) |
| 9 | LDL goal not met on max tolerated statin = yes |
| 19 | LDL goal not met on max statin, and on statin + ezetimibe = yes |
| 24 | severe_tod = yes, very_high_risk = yes, ckd_stage_3_to_5 = yes (eGFR 58) |
| 25 | dialysis_dependent = yes |
| 29 | LDL goal not met on max tolerated statin = yes |

**Results (provisional key, n = 46):**

| | Medai1 | Medai2 + SCORE2 (9 Dec) | Rerun, first pass | Rerun, after Tell us more |
|---|---|---|---|---|
| Risk (14) | 7 | 12 | 12 | 13 |
| LDL goal (13) | 6 | 8 | 9 | 11 |
| Statin (9) | 0 | 7 | 1 | 8 |
| Add-on (8) | 0 | 2 | 1 | 3 |
| TG drug (1) | 0 | 1 | 1 | 1 |
| Method (1) | 0 | 0 | 0 | 0 |
| **All (46)** | **13 (28%)** | **30 (65%)** | **24 (52%)** | **36 (78%)** |

**Findings:**
- **Statin decisions fall on the first pass (7 → 1).** DP11's high-intensity statin rule needs `NOT statin_intolerant_at_any_dose`, and the form has no box for statin intolerance. Before, that fact quietly counted as "no"; now the page asks for it. A statin-intolerance checkbox (or "no known intolerance" by default) would bring most of these back on the first pass.
- **Gained after follow-up:**
  - 19.2: DP33 now fires;
  - 19.3: PCSK9 inhibitor once LDL is not at goal on statin + ezetimibe;
  - 24.1 to 24.3: Very high after severe TOD;
  - 2.2b and 2.3: from the risk answer.
- **Still open:**
  - carotid plaque is not read as ASCVD (2.2a);
  - DP33 has no CKD or FH rule (5.2a, 7.3);
  - DP11 covers under-70s only (9.5);
  - DP13 gives no statin intensity (20.3);
  - add-on items are conditional (11.5, 24.4, 26.4).
- Case 14 was still not run (its only item is the risk method).
