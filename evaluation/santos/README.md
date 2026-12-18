# Santos et al. 2026 vignettes: COGNICA (Medai1 / Medai2) evaluation run

Run date: 9 December 2026. Risk-category question only ("What's my risk?", DP2 in Medai2).

## Files

| File | What it is |
|---|---|
| `santos_vignettes_results.csv` | One row per vignette (30): gold category, SCORE2 %, the Table 5 threshold category, and each system's category, correctness and raw output. |
| `santos_vignettes_inputs.json` | The exact form inputs entered for each vignette on each site, and the "Tell us more" answers given on Medai2. |
| `README.md` | This file: data sources, protocol, results and caveats. |

Live comparison sheet (same data, with formulas): https://claude.ai/artifact/EVFq9HE73R2YZLy6tNeD34

## Data source

- Santos et al. 2026, *European Heart Journal – Digital Health*, ESC 2021 CVD prevention risk-stratification benchmark (CLARITY Phase I). 30 outpatient vignettes.
- Gold standard: `RiskAnnotation_GoldStandard` (OSF study archive), column "Categoria Risco FINAL", set by a committee of cardiologists. Categories mapped: Baixo-Intermédio → Low-to-moderate, Alto → High, Muito Alto → Very high.
- SCORE2 %: the gold sheet's "SCORE2 Calculadora (%)" column (Santos's own calculator values, moderate-risk region). SCORE2 is not computed by COGNICA.
- 20 vignettes are apparently healthy (SCORE2 applies); 10 are overridden by CKD (2), diabetes (3), FH (1) or established ASCVD (4).

## Systems

- **Medai1:** hand-built DPS from the Master's (`clinical-query.html`, `clinical-decision-problems.json`), live site medai.cs.ucy.ac.cy.
- **Medai2 (live):** pipeline-generated DPS (`medai2.html`, `medai2-decision-problems.json`) as deployed on 9 Dec, before the SCORE2 fix.
- **Medai2 + SCORE2 fix (local):** same DPS with DP2's apparently-healthy rules replaced by the ESC 2021 Table 5 SCORE2 / SCORE2-OP thresholds (commits `269f55d` and `ebd2283` on branch `medai2-esc-dps`).

## Protocol

1. Each vignette was entered by hand into the site's Clinical Query Assistant form (age, sex, BMI, office BP, LDL-C, TG, condition / history / medication checkboxes, and a short notes line for eGFR / ACR / diabetes duration / imaging where relevant), and "What's my risk?" was run. Inputs are in `santos_vignettes_inputs.json`.
2. Encoding rules: smoking ticked only for current smokers; hypertension and dyslipidaemia from the gold sheet's HTA / Dislipidemia columns; obesity if BMI ≥30; CKD ticked only where CKD is the reason SCORE2 does not apply or eGFR/ACR meet the Table 4 moderate-CKD definition (case 3, eGFR 52 with no ACR, left unticked); diabetes duration <10 years ticked as short-standing / recently diagnosed. Entry was by Claude (AI assistant) under the author's direction: report this in the methods.
3. Medai2 "Tell us more" follow-up questions (cases 21, 22) were answered from the vignette using the ESC 2021 Table 4 definitions.
4. The SCORE2-fix run was done on the author's local server. The new DP2 rules were loaded into the running server (in-memory DP edit endpoint), and Santos's SCORE2 % was supplied through the same `score2_*` fact resolvers the new page uses, because the local page build did not yet have the SCORE2 field. Cases 21-30 use DP2 rules that did not change, so their Medai2 + fix result repeats the live Medai2 result.
5. Outputs: a single category counts as an answer. Ranges ("Low to High", "Low to Very High"), "Unsure" and errors count as no answer and are scored wrong.

## Results (accuracy against gold, n = 30)

| | SCORE2 cases (20) | Override cases (10) | All 30 |
|---|---|---|---|
| Medai1 | 0 | 6 | 6 (20%) |
| Medai2 (live) | 0 | 8 | 8 (27%) |
| Medai2 + SCORE2 fix | 20 | 8 | 28 (93%) |

Applying the Table 5 thresholds directly to Santos's SCORE2 % reproduces the gold category in 20 / 20 SCORE2 cases; risk modifiers never changed a category in this set.

## Findings for the error analysis

- **No SCORE2 input (both DPS, before the fix):** neither site accepted a SCORE2 %, so all 20 SCORE2 cases got only an age-based range. Cause: DP2 was built from Table 4 only; Table 5 (p. 3251) holds the SCORE2 thresholds.
- **Guideline inconsistency:** Table 4 (p. 3244) gives apparently healthy people under 50 as "low- to high-risk", but Table 5 and section 3.2.3.6 classify SCORE2 ≥7.5% under 50 as very high risk (gold for cases 12, 13). The fixed DP2 follows Table 5.
- **Medai1 tie-breaks go the wrong way:** CKD with eGFR 42 and ACR 100 (case 22) → High instead of Very high; type 2 DM without severe TOD (cases 23, 24) → Very high instead of High.
- **Medai1 case 26 (FH):** COGNICA API 504 timeout twice; not an answer. Needs a retry.
- **Medai2 case 21 (moderate CKD, eGFR 42, ACR <30):** "Unsure" even after answering "Tell us more" (gold High). DP2 rule gap still open.
- **Medai2 case 25 (T2DM, eGFR 57, ACR 103):** High instead of Very high; `severe_tod` defaulted to false without asking, and eGFR / ACR in the notes were not used. Still open.

## Caveats

- Small synthetic set (30 vignettes); risk category only, no treatment labels.
- Vignettes encoded into form inputs by hand (by Claude); see the encoding rules and notes column.
- SCORE2 computed outside COGNICA (Santos's calculator values).
- The SCORE2-fix result was first obtained on the local server with the rules loaded in memory. It was confirmed on the deployed site on 18 Dec (20/20, see below).
- Smoking status unknown in cases 5, 10, 20 (affects SCORE2 only, which was taken from Santos).

## Rerun 10 Dec 2026: unknown inputs as open assumptions

**What changed in Medai2:** commits `a144ac3`, `f4b5cde`, `0565a30`, `0686ba8` and `208bac7` on `medai2-esc-dps`. These change how the page sends facts to COGNICA. The DPS rules themselves are unchanged.
- Facts nobody entered are no longer sent as false. COGNICA ignores `factStatus` and reads `factHold:false` as "not", so before, an unknown `severe_tod` quietly counted as "no". Unknown facts are now left out, and COGNICA treats them as open assumptions.
- When an answer rests on an open assumption, the page shows "Unsure — depends on: X" and asks for X under Tell us more. The priority tie-break now applies only to real conflicts where both sides come from given facts.

**How it was run:** the deployed page plus the committed changes, applied in the browser on 10 Dec. DP2 was the committed SCORE2 version. The form inputs were the same as before. Tell us more was answered only for the facts the page asked for, using the vignette and the ESC 2021 Table 4 definitions.

| | First pass | After Tell us more |
|---|---|---|
| Medai2 (10 Dec rerun) | 27/30 (90%) | 30/30 (100%) |

- The 3 first-pass "Unsure" results were cases 21, 22 and 25. In each, the page asked for the right missing fact: moderate vs severe CKD for 21 and 22, severe TOD for 25.
- Case 21 had been "Unsure" even after follow-up, and case 25 had been wrong (High). Both are now correct.
- Case 22 had been right before only because the priority tie-break happened to pick Very high. It is now right because of the follow-up answer.
- Columns `medai2_rerun_*` in `santos_vignettes_results.csv` hold the raw outputs and the answers given.

## Deployed-site check 18 Dec 2026: SCORE2 cases 1-20

**What was run:** the deployed Medai2 page (medai.cs.ucy.ac.cy/medai2.html, branch `medai2-esc-dps` at `e111ea2`, which adds the on-page SCORE2 calculator), "What's my risk?" only, first pass with no Tell us more answers. The form inputs were the same as before (`santos_vignettes_inputs.json`), and Santos's SCORE2 % was typed into the new SCORE2 field. Total cholesterol and HDL-C were left blank (the vignettes give only non-HDL-C), so the page's own calculator did not run and the typed value was used as entered.

**How:** a headless browser (Playwright) filled the form and clicked the risk card, one fresh browser context per case. The cloud session's network proxy returned 502 for the browser's own `/api/predict` calls, so each of those calls was passed on unchanged with curl to the same deployed endpoint, and its reply handed back to the page.

| | SCORE2 cases (20) |
|---|---|
| Medai2 deployed, 18 Dec | 20 / 20 (100%) |

- Same categories as the local SCORE2-fix run in all 20 cases, including the threshold cases 8 (5.1%), 14, 16, 17 (10.0%) and 19 (5.5%).
- Columns `medai2_deployed_18dec_*` in `santos_vignettes_results.csv` hold the category, correctness and the page's explanation. Cases 21-30 were not rerun (their DP2 rules did not change).
