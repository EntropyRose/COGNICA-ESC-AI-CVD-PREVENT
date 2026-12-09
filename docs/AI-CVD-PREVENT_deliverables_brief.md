# Brief: AI-CVD-PREVENT (ESC 2021 DPS) - material for deliverables

Source: 2021 ESC Guidelines on cardiovascular disease prevention in clinical practice. DPS export 2026-12-01T12:52:26.549Z (status: draft): 33 DPs, 233 arguments.
Everything below is generated from the DPS export and the data the Medai2 site runs on; rule text is copied verbatim.

**Rule syntax:** `IF a AND NOT b THEN option` (supports), `THEN MAYBE option` (may be considered), `THEN NOT option` (not recommended). Facts written `DPn = x` in the DPS appear in rules as `x` and are filled from DPn's answer.

## Deliverable 1 - Risk Level DP: natural language + rules

### DP2 - CVD risk category

- **Question (natural language):** Which CVD risk category is this person in?
- **Type:** contradictory (exactly one option can be the answer)
- **Options:** `very_high_risk`, `high_risk`, `low_to_moderate_risk`, `low_to_very_high_risk` (the last only when no SCORE2 is entered)
- **Page category:** What's my risk? (Red)
- **Inputs (facts):** `established_ascvd`, `diabetes_type_1_2`, `type_2_dm`, `type_1_dm`, `age_over_40`, `age_under_50`, `ckd_renal_disease`, `moderate_ckd`, `severe_ckd`, `familial_hypercholesterolaemia`, `tod_present`, `severe_tod`, `well_controlled_short_standing_dm`, `additional_ascvd_risk_factors`, `age_under_70`, `score2_entered`, `score2_ge_2_5`, `score2_ge_5`, `score2_ge_7_5`, `score2_ge_10`, `score2_ge_15`, `score2_lt_2_5` ... `score2_lt_15` (from the SCORE2 / SCORE2-OP % field)

> **Rules come from ESC 2021 Tables 4 and 5, not the DPS arguments.** The DPS encoded only rec 3.2.3.4 ("established ASCVD and/or DM and/or moderate-to-severe renal disease and/or genetic/rarer lipid or BP disorders are to be considered at high or very high CVD risk", I/A) as arguments *against* `low_to_moderate_risk`, so it could never name a category. Table 4 ("Patient categories and associated CVD risk") gives the categories directly.
>
> **Design:** the higher category wins (each lower rule excludes the conditions of a higher one), so exactly one option fires. The DM rows apply to type 2 DM and to type 1 DM above 40 (table note); type 1 DM under 40 is not covered by Table 4, so no rule fires. "Moderate risk" maps to `low_to_moderate_risk`, the option downstream DPs use for "low/moderate risk" (e.g. rec 4.9.6, no antiplatelets).
>
> | Table 4 row (natural language) | Category | Rule |
> |---|---|---|
> | Established ASCVD: documented clinically (previous AMI, ACS, coronary or other arterial revascularisation, stroke/TIA, aortic aneurysm, PAD) or unequivocally on imaging (plaque on coronary angiography, carotid ultrasound or CTA) | Very high | `IF established_ascvd THEN very_high_risk` |
> | CKD without diabetes or ASCVD: severe CKD (eGFR <30; or eGFR 30-44 and ACR >30) | Very high | `IF severe_ckd AND NOT diabetes_type_1_2 THEN very_high_risk` |
> | DM with established ASCVD and/or severe TOD (eGFR <45 irrespective of albuminuria; eGFR 45-59 and microalbuminuria; proteinuria; microvascular disease in at least 3 sites) | Very high | `IF (type_2_dm OR (type_1_dm AND age_over_40)) AND severe_tod THEN very_high_risk` (ASCVD is covered by the first rule) |
> | CKD without diabetes or ASCVD: moderate CKD (eGFR 30-44 and ACR <30; or eGFR 45-59 and ACR 30-300; or eGFR >=60 and ACR >300) | High | `IF moderate_ckd AND NOT diabetes_type_1_2 AND NOT established_ascvd THEN high_risk` |
> | Familial hypercholesterolaemia (associated with markedly elevated cholesterol) | High | `IF familial_hypercholesterolaemia AND NOT established_ascvd AND NOT severe_ckd AND NOT severe_tod THEN high_risk` |
> | DM without ASCVD and/or severe TOD, not fulfilling the moderate-risk criteria | High | `IF (type_2_dm OR (type_1_dm AND age_over_40)) AND NOT established_ascvd AND NOT severe_tod AND (NOT well_controlled_short_standing_dm OR tod_present OR additional_ascvd_risk_factors) THEN high_risk` |
> | Well-controlled short-standing DM (e.g. <10 years), no evidence of TOD and no additional ASCVD risk factors | Moderate | `IF (type_2_dm OR (type_1_dm AND age_over_40)) AND well_controlled_short_standing_dm AND NOT tod_present AND NOT additional_ascvd_risk_factors AND NOT established_ascvd AND NOT familial_hypercholesterolaemia AND NOT ckd_renal_disease THEN low_to_moderate_risk` |
> | Apparently healthy (no established ASCVD, DM, CKD or FH), age <50, SCORE2 <2.5% (Table 5) | Low-to-moderate | `IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND age_under_50 AND score2_lt_2_5 THEN low_to_moderate_risk` |
> | Apparently healthy, age <50, SCORE2 2.5 to <7.5% (Table 5) | High | `IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND age_under_50 AND score2_ge_2_5 AND score2_lt_7_5 THEN high_risk` |
> | Apparently healthy, age <50, SCORE2 >=7.5% (Table 5) | Very high | `IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND age_under_50 AND score2_ge_7_5 THEN very_high_risk` |
> | Apparently healthy, age 50-69, SCORE2 <5% (Table 5) | Low-to-moderate | `IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_50 AND age_under_70 AND score2_lt_5 THEN low_to_moderate_risk` |
> | Apparently healthy, age 50-69, SCORE2 5 to <10% (Table 5) | High | `IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_50 AND age_under_70 AND score2_ge_5 AND score2_lt_10 THEN high_risk` |
> | Apparently healthy, age 50-69, SCORE2 >=10% (Table 5) | Very high | `IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_50 AND age_under_70 AND score2_ge_10 THEN very_high_risk` |
> | Apparently healthy, age >=70, SCORE2-OP <7.5% (Table 5) | Low-to-moderate | `IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_70 AND score2_lt_7_5 THEN low_to_moderate_risk` |
> | Apparently healthy, age >=70, SCORE2-OP 7.5 to <15% (Table 5) | High | `IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_70 AND score2_ge_7_5 AND score2_lt_15 THEN high_risk` |
> | Apparently healthy, age >=70, SCORE2-OP >=15% (Table 5) | Very high | `IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_70 AND score2_ge_15 THEN very_high_risk` |
> | Apparently healthy, no SCORE2 / SCORE2-OP entered (fallback; Table 4 range) | Low to very high | `IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT score2_entered THEN low_to_very_high_risk` |
>
> **SCORE2 thresholds (added Dec 2026):** the earlier version stopped at Table 4's ranges ("low- to high-risk" under 50, "low- to very high-risk" from 50), so apparently healthy people never got a single category. Table 5 (p. 3251) gives the age-specific SCORE2 / SCORE2-OP cut-offs, matching the class I and IIa recommendations in section 3.2.3 and the text of sections 3.2.3.5-3.2.3.6. The SCORE2 % itself is calculated outside COGNICA (official calculator or charts) and entered on the page; the rules compare it with the thresholds. The lower bands use positive `score2_lt_*` facts rather than `NOT score2_ge_*`, because COGNICA reads an unknown fact as false: with no SCORE2 entered, a NOT rule would fire alongside the fallback. Table 4 gives under-50s as "low- to high-risk", but Table 5 and section 3.2.3.6 classify SCORE2 >=7.5% under 50 as very high risk; the rules follow Table 5, and the no-SCORE2 fallback is "low to very high" at every age.
>
> **What changed from the earlier hand-written version of this DP** (if you compare): fact names made consistent and ASCII-only (`<50 years`, `50â€“69 years`, `â‰¥70 years` become `age_under_50` / `NOT age_under_50`; `ASCVD` vs `established_ASCVD`, `Diabetes` vs `type_1/2` unified); the 50-69 and >=70 rows merged (same answer); a typo (`diabetes_mellit0s`) and spaces in fact names removed; the broken high-risk DM rule (it used an option, "moderate risk", as a fact, and mixed AND/OR without brackets) rewritten as "not meeting the moderate criteria"; the duplicated moderate rule removed; the missing "DM with severe TOD = very high" rule added; and lower categories now exclude higher ones, so e.g. FH plus ASCVD gives only "very high".
>
> **Tested:** 14 patients covering every row (ASCVD, severe/moderate CKD, FH, FH plus MI, DM moderate/high/very high, apparently healthy <50 and 50+, type 1 DM under 40), each producing exactly one category.

**Process notes (guidance that is not a rule):**
- (3.2.3.1) Apparently healthy <70 without established ASCVD, DM, CKD, genetic/rarer lipid or BP disorders: estimate 10-year fatal and non-fatal CVD risk with SCORE2. The category thresholds are in Table 5 (rules above).
- (3.2.3.2) Same population aged >=70: estimate with SCORE2-OP. Thresholds in Table 5 (rules above).
- (3.4.8) Consider presence of migraine with aura in CVD risk assessment; no direction or size of effect on category stated.

**Exact rules sent to COGNICA** (after OR-expansion; this is what the site runs):

```
IF established_ascvd THEN very_high_risk
IF severe_ckd AND NOT diabetes_type_1_2 THEN very_high_risk
IF type_2_dm AND severe_tod THEN very_high_risk
IF type_1_dm AND age_over_40 AND severe_tod THEN very_high_risk
IF moderate_ckd AND NOT diabetes_type_1_2 AND NOT established_ascvd THEN high_risk
IF familial_hypercholesterolaemia AND NOT established_ascvd AND NOT severe_ckd AND NOT severe_tod THEN high_risk
IF type_2_dm AND NOT established_ascvd AND NOT severe_tod AND NOT well_controlled_short_standing_dm THEN high_risk
IF type_2_dm AND NOT established_ascvd AND NOT severe_tod AND tod_present THEN high_risk
IF type_2_dm AND NOT established_ascvd AND NOT severe_tod AND additional_ascvd_risk_factors THEN high_risk
IF type_1_dm AND age_over_40 AND NOT established_ascvd AND NOT severe_tod AND NOT well_controlled_short_standing_dm THEN high_risk
IF type_1_dm AND age_over_40 AND NOT established_ascvd AND NOT severe_tod AND tod_present THEN high_risk
IF type_1_dm AND age_over_40 AND NOT established_ascvd AND NOT severe_tod AND additional_ascvd_risk_factors THEN high_risk
IF type_2_dm AND well_controlled_short_standing_dm AND NOT tod_present AND NOT additional_ascvd_risk_factors AND NOT established_ascvd AND NOT familial_hypercholesterolaemia AND NOT ckd_renal_disease THEN low_to_moderate_risk
IF type_1_dm AND age_over_40 AND well_controlled_short_standing_dm AND NOT tod_present AND NOT additional_ascvd_risk_factors AND NOT established_ascvd AND NOT familial_hypercholesterolaemia AND NOT ckd_renal_disease THEN low_to_moderate_risk
IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND age_under_50 AND score2_lt_2_5 THEN low_to_moderate_risk
IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND age_under_50 AND score2_ge_2_5 AND score2_lt_7_5 THEN high_risk
IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND age_under_50 AND score2_ge_7_5 THEN very_high_risk
IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_50 AND age_under_70 AND score2_lt_5 THEN low_to_moderate_risk
IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_50 AND age_under_70 AND score2_ge_5 AND score2_lt_10 THEN high_risk
IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_50 AND age_under_70 AND score2_ge_10 THEN very_high_risk
IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_70 AND score2_lt_7_5 THEN low_to_moderate_risk
IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_70 AND score2_ge_7_5 AND score2_lt_15 THEN high_risk
IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT age_under_70 AND score2_ge_15 THEN very_high_risk
IF NOT established_ascvd AND NOT diabetes_type_1_2 AND NOT ckd_renal_disease AND NOT familial_hypercholesterolaemia AND NOT score2_entered THEN low_to_very_high_risk
```

## Deliverable 2 - Hypertension DPs: natural language + rules

Four DPs make up the hypertension pathway: classify (DP16) -> decide to treat (DP18) -> choose regimen (DP19) -> set target (DP31). The hypertension work-up (DP17) is under Deliverable 3.

### DP16 - BP classification and hypertension diagnosis

- **Question (natural language):** What is this patient's BP category?
- **Type:** contradictory (exactly one option can be the answer)
- **Options:** `optimal_BP`, `normal_BP`, `high_normal_BP`, `grade_1_hypertension`, `grade_2_hypertension`, `grade_3_hypertension`
- **Page category:** What's my risk? (Red)

> **DP16 has no arguments in the DPS** (rec 4.7.1 names the categories but its text has no thresholds). Its rules were added from **ESC 2021 Table 12** (office BP categories):
>
> | Category | SBP (mmHg) | | DBP (mmHg) |
> |---|---|---|---|
> | Optimal | <120 | and | <80 |
> | Normal | 120-129 | and/or | 80-84 |
> | High-normal | 130-139 | and/or | 85-89 |
> | Grade 1 hypertension | 140-159 | and/or | 90-99 |
> | Grade 2 hypertension | 160-179 | and/or | 100-109 |
> | Grade 3 hypertension | >=180 | and/or | >=110 |
> | Isolated systolic hypertension | >=140 | and | <90 (graded by SBP) |
>
> Footnote a: the category is set by the **higher** of SBP and DBP. So each rule rules out the next threshold up. Inputs are yes/no facts "reading >= threshold" (`SBP_ge_120` ... `DBP_ge_110`), filled from the BP fields.
>
> | Natural language (Table 12 row) | Rule |
> |---|---|
> | Grade 3: SBP >=180 and/or DBP >=110 | `IF (SBP_ge_180 OR DBP_ge_110) THEN grade_3_hypertension` |
> | Grade 2: SBP 160-179 and/or DBP 100-109 | `IF (SBP_ge_160 OR DBP_ge_100) AND NOT SBP_ge_180 AND NOT DBP_ge_110 THEN grade_2_hypertension` |
> | Grade 1: SBP 140-159 and/or DBP 90-99 | `IF (SBP_ge_140 OR DBP_ge_90) AND NOT SBP_ge_160 AND NOT DBP_ge_100 THEN grade_1_hypertension` |
> | High-normal: SBP 130-139 and/or DBP 85-89 | `IF (SBP_ge_130 OR DBP_ge_85) AND NOT SBP_ge_140 AND NOT DBP_ge_90 THEN high_normal_BP` |
> | Normal: SBP 120-129 and/or DBP 80-84 | `IF (SBP_ge_120 OR DBP_ge_80) AND NOT SBP_ge_130 AND NOT DBP_ge_85 THEN normal_BP` |
> | Optimal: SBP <120 and DBP <80 | `IF NOT SBP_ge_120 AND NOT DBP_ge_80 THEN optimal_BP` |
>
> Rec 4.7.1 (I/C): "It is recommended that BP should be classified as optimal, normal, high-normal, or grades 1-3 hypertension, according to office BP." Recs 4.7.2/4.7.3 (diagnosis on repeated office readings or ABPM/HBPM) are shown as a note on the result, not as rules.

**Process notes (guidance that is not a rule):**
- (4.7.1) Classify BP as optimal, normal, high-normal, or grade 1-3 hypertension according to office BP. Method and categories only; thresholds not in the given text.
- (4.7.2) Diagnose hypertension on repeated office BP over more than one visit, except when severe (e.g. grade 3, especially in high-risk patients). Truncated row ('... or'), continues in 4.7.3.
- (4.7.3) Also base diagnosis on out-of-office BP (ABPM and/or HBPM) when feasible.

**Exact rules sent to COGNICA** (after OR-expansion; this is what the site runs):

```
IF SBP_ge_180 THEN grade_3_hypertension
IF DBP_ge_110 THEN grade_3_hypertension
IF SBP_ge_160 AND NOT SBP_ge_180 AND NOT DBP_ge_110 THEN grade_2_hypertension
IF DBP_ge_100 AND NOT SBP_ge_180 AND NOT DBP_ge_110 THEN grade_2_hypertension
IF SBP_ge_140 AND NOT SBP_ge_160 AND NOT DBP_ge_100 THEN grade_1_hypertension
IF DBP_ge_90 AND NOT SBP_ge_160 AND NOT DBP_ge_100 THEN grade_1_hypertension
IF SBP_ge_130 AND NOT SBP_ge_140 AND NOT DBP_ge_90 THEN high_normal_BP
IF DBP_ge_85 AND NOT SBP_ge_140 AND NOT DBP_ge_90 THEN high_normal_BP
IF SBP_ge_120 AND NOT SBP_ge_130 AND NOT DBP_ge_85 THEN normal_BP
IF DBP_ge_80 AND NOT SBP_ge_130 AND NOT DBP_ge_85 THEN normal_BP
IF NOT SBP_ge_120 AND NOT DBP_ge_80 THEN optimal_BP
```

### DP18 - Initiation of hypertension treatment

- **Question (natural language):** Which hypertension treatment should be started: lifestyle and/or drug?
- **Type:** non-contradictory (several options can apply at once)
- **Options:** `lifestyle_interventions`, `antihypertensive_drug_treatment`
- **Page category:** What treatment is right for me? (Blue)
- **Inputs (facts):** `high_normal_BP` (from DP16), `grade_1_hypertension` (from DP16), `grade_2_hypertension` (from DP16), `grade_3_hypertension` (from DP16)

| # | Natural language (ESC 2021 recommendation) | Class / Level | Rule(s) |
|---|---|---|---|
| 4.7.6 | For patients with grade 2 hypertension or higher, drug treatment is recommended. | I / A | `IF grade_2_hypertension THEN antihypertensive_drug_treatment`<br>`IF grade_3_hypertension THEN antihypertensive_drug_treatment` |
| 4.7.11 | Lifestyle interventions are recommended for people with high-normal BP or higher. | I / A | `IF high_normal_BP THEN lifestyle_interventions`<br>`IF grade_1_hypertension THEN lifestyle_interventions`<br>`IF grade_2_hypertension THEN lifestyle_interventions`<br>`IF grade_3_hypertension THEN lifestyle_interventions` |

**Process notes (guidance that is not a rule):**
- (4.7.5) Grade 1: base treatment initiation on absolute CVD risk, estimated lifetime benefit, and presence of HMOD (table: 'Thresholds for initiation of drug treatment'). Names what to weigh, not which values lead to treatment.
- (4.7.11) Footnote c: lifestyle content in section 4.3 (DP6, DP7, DP8).

**Exact rules sent to COGNICA** (after OR-expansion; this is what the site runs):

```
IF grade_2_hypertension THEN antihypertensive_drug_treatment
IF grade_3_hypertension THEN antihypertensive_drug_treatment
IF high_normal_BP THEN lifestyle_interventions
IF grade_1_hypertension THEN lifestyle_interventions
IF grade_2_hypertension THEN lifestyle_interventions
IF grade_3_hypertension THEN lifestyle_interventions
```

### DP19 - Antihypertensive drug regimen

- **Question (natural language):** Which antihypertensive drug regimen should be used?
- **Type:** non-contradictory (several options can apply at once)
- **Options:** `monotherapy`, `two_drug_combination`, `three_drug_combination`, `add_spironolactone`, `add_alternative_fourth_drug`, `dual_RAS_blockade`
- **Page category:** What treatment is right for me? (Blue)
- **Inputs (facts):** `initiating_antihypertensive_drug_treatment`, `frail_older_patient`, `low_to_moderate_risk` (from DP2), `grade_1_hypertension` (from DP16), `on_two_drug_combination`, `on_three_drug_combination`, `BP_uncontrolled`, `spironolactone_intolerance`

> The "always" rule (rec 4.7.16, no dual RAS blockade) has no conditions, so the site shows it under General advice instead of sending it to COGNICA. `monotherapy` has no argument in the DPS (it is only implied by the exceptions in 4.7.12).

| # | Natural language (ESC 2021 recommendation) | Class / Level | Rule(s) |
|---|---|---|---|
| 4.7.12 | It is recommended to initiate antihypertensive treatment with a two-drug combination in most patients, preferably as a single-pill combination. Exceptions are frail older patients and those with low-risk, grade 1 hypertension (particularly if SBP <150 mmHg). | I / B | `IF initiating_antihypertensive_drug_treatment AND NOT frail_older_patient AND NOT low_to_moderate_risk THEN two_drug_combination`<br>`IF initiating_antihypertensive_drug_treatment AND NOT frail_older_patient AND NOT grade_1_hypertension THEN two_drug_combination` |
| 4.7.14 | It is recommended, if BP remains uncontrolled with a two-drug combination, that treatment be increased to a three-drug combination, usually a RAS blocker with a CCB and a diuretic, preferably as a single-pill combination. | I / A | `IF on_two_drug_combination AND BP_uncontrolled THEN three_drug_combination` |
| 4.7.15 | It is recommended, if BP is not controlled by a three-drug combination, that treatment should be increased by the addition of spironolactone, or if not tolerated, other diuretics such as amiloride or higher doses of other diuretics, an alpha-blocker or beta-blocker, or clonidine. | I / B | `IF on_three_drug_combination AND BP_uncontrolled AND NOT spironolactone_intolerance THEN add_spironolactone`<br>`IF on_three_drug_combination AND BP_uncontrolled AND spironolactone_intolerance THEN add_alternative_fourth_drug` |
| 4.7.16 | The combination of two RAS blockers is not recommended. | III / A | `ALWAYS NOT dual_RAS_blockade   (no conditions: shown under General advice, not sent to COGNICA)` |

**Process notes (guidance that is not a rule):**
- (4.7.12) Preferably as a single-pill combination; low-risk grade 1 exception applies 'particularly if SBP <150 mmHg'.
- (4.7.13) Preferred combinations: RAS blocker (ACE inhibitor or ARB) with CCB or diuretic; other combinations of the five major classes may be used.
- (4.7.14) Three-drug combination usually RAS blocker + CCB + diuretic, preferably single pill.
- (4.7.15) Alternatives to spironolactone: other diuretics (e.g. amiloride, higher doses of other diuretics), alpha-blocker, beta-blocker, or clonidine.

**Exact rules sent to COGNICA** (after OR-expansion; this is what the site runs):

```
IF initiating_antihypertensive_drug_treatment AND NOT frail_older_patient AND NOT low_to_moderate_risk THEN two_drug_combination
IF initiating_antihypertensive_drug_treatment AND NOT frail_older_patient AND NOT grade_1_hypertension THEN two_drug_combination
IF on_two_drug_combination AND BP_uncontrolled THEN three_drug_combination
IF on_three_drug_combination AND BP_uncontrolled AND NOT spironolactone_intolerance THEN add_spironolactone
IF on_three_drug_combination AND BP_uncontrolled AND spironolactone_intolerance THEN add_alternative_fourth_drug
```

### DP31 - BP target

- **Question (natural language):** Which office BP target applies to this treated patient?
- **Type:** non-contradictory (several options can apply at once)
- **Options:** `initial_BP_target`, `SBP_target_age_18_69`, `SBP_target_age_70_plus`, `DBP_target`
- **Page category:** What treatment is right for me? (Blue)
- **Inputs (facts):** `antihypertensive_drug_treatment` (from DP18), `adult`, `age_under_70`

> On the site, "on antihypertensive treatment" (the DP18 output) is also filled from the "BP medication" box, since DP18 is answered later in the flow.

| # | Natural language (ESC 2021 recommendation) | Class / Level | Rule(s) |
|---|---|---|---|
| 4.7.7 | It is recommended that the first objective of treatment is to lower BP to <140/90 mmHg in all patients, and that subsequent BP targets are tailored to age and specific comorbidities. | I / A | `IF antihypertensive_drug_treatment THEN initial_BP_target` |
| 4.7.8 | In treated patients aged 18–69 years, it is recommended that SBP should ultimately be lowered to a target range of 120 - 130 mmHg in most patients. | I / A | `IF antihypertensive_drug_treatment AND adult AND age_under_70 THEN SBP_target_age_18_69` |
| 4.7.9 | In treated patients aged ≥70 years, it is recommended that SBP should generally be targeted to <140 and down to 130 mmHg if tolerated. | I / A | `IF antihypertensive_drug_treatment AND NOT age_under_70 THEN SBP_target_age_70_plus` |
| 4.7.10 | In all treated patients, DBP is recommended to be lowered to <80 mmHg. | I / A | `IF antihypertensive_drug_treatment THEN DBP_target` |

**Process notes (guidance that is not a rule):**
- (4.7.7) Initial target <140/90 mmHg is the first objective; subsequent targets tailored to age and specific comorbidities.
- (4.7.8) SBP 120-130 mmHg, ultimate target, 'in most patients'.
- (4.7.9) SBP <140 mmHg, down to 130 mmHg if tolerated.
- (4.7.10) DBP <80 mmHg.

**Exact rules sent to COGNICA** (after OR-expansion; this is what the site runs):

```
IF antihypertensive_drug_treatment THEN initial_BP_target
IF antihypertensive_drug_treatment AND adult AND age_under_70 THEN SBP_target_age_18_69
IF antihypertensive_drug_treatment AND NOT age_under_70 THEN SBP_target_age_70_plus
IF antihypertensive_drug_treatment THEN DBP_target
```

## Deliverable 3 - Two DPs from the tests card: natural language + rules

Suggested: **DP17 HMOD assessment** (cleanest example: one recommendation -> four tests, depends on DP16) and **DP1 CVD risk assessment and screening** (shows age/sex logic and a "not recommended" rule). The other two on the card are DP4 Risk modifiers and DP5 CVD assessment in specific clinical conditions.

### DP17 - HMOD assessment

- **Question (natural language):** Which tests should be done to evaluate HMOD in this hypertensive patient?
- **Type:** non-contradictory (several options can apply at once)
- **Options:** `renal_function_electrolytes_and_ACR`, `ECG`, `echocardiography`, `fundoscopy_or_retinal_imaging`
- **Page category:** Which tests or checks do I need? (Violet)
- **Inputs (facts):** `grade_1_hypertension` (from DP16), `grade_2_hypertension` (from DP16), `grade_3_hypertension` (from DP16), `ecg_abnormalities`, `signs_or_symptoms_of_lv_dysfunction`, `diabetes_type_1_2`

| # | Natural language (ESC 2021 recommendation) | Class / Level | Rule(s) |
|---|---|---|---|
| 4.7.4 | To evaluate for the presence of HMOD, measurement of serum creatinine, eGFR, electrolytes, and ACR is recommended for all patients. A 12-lead ECG is recommended for all patients, and echocardiography is recommended for those with ECG abnormalities or signs/symptoms of LV dysfunction. Fundoscopy or retinal imaging is recommended for patients with grades 2 or 3 hypertension and all hypertensive patients with DM. | I / B | `IF grade_1_hypertension THEN renal_function_electrolytes_and_ACR`<br>`IF grade_2_hypertension THEN renal_function_electrolytes_and_ACR`<br>`IF grade_3_hypertension THEN renal_function_electrolytes_and_ACR`<br>`IF grade_1_hypertension THEN ECG`<br>`IF grade_2_hypertension THEN ECG`<br>`IF grade_3_hypertension THEN ECG`<br>`IF grade_1_hypertension AND ecg_abnormalities THEN echocardiography`<br>`IF grade_2_hypertension AND ecg_abnormalities THEN echocardiography`<br>`IF grade_3_hypertension AND ecg_abnormalities THEN echocardiography`<br>`IF grade_1_hypertension AND signs_or_symptoms_of_lv_dysfunction THEN echocardiography`<br>`IF grade_2_hypertension AND signs_or_symptoms_of_lv_dysfunction THEN echocardiography`<br>`IF grade_3_hypertension AND signs_or_symptoms_of_lv_dysfunction THEN echocardiography`<br>`IF grade_2_hypertension THEN fundoscopy_or_retinal_imaging`<br>`IF grade_3_hypertension THEN fundoscopy_or_retinal_imaging`<br>`IF grade_1_hypertension AND diabetes_type_1_2 THEN fundoscopy_or_retinal_imaging`<br>`IF grade_2_hypertension AND diabetes_type_1_2 THEN fundoscopy_or_retinal_imaging`<br>`IF grade_3_hypertension AND diabetes_type_1_2 THEN fundoscopy_or_retinal_imaging` |

**Exact rules sent to COGNICA** (after OR-expansion; this is what the site runs):

```
IF grade_1_hypertension THEN renal_function_electrolytes_and_ACR
IF grade_2_hypertension THEN renal_function_electrolytes_and_ACR
IF grade_3_hypertension THEN renal_function_electrolytes_and_ACR
IF grade_1_hypertension THEN ECG
IF grade_2_hypertension THEN ECG
IF grade_3_hypertension THEN ECG
IF grade_1_hypertension AND ecg_abnormalities THEN echocardiography
IF grade_2_hypertension AND ecg_abnormalities THEN echocardiography
IF grade_3_hypertension AND ecg_abnormalities THEN echocardiography
IF grade_1_hypertension AND signs_or_symptoms_of_lv_dysfunction THEN echocardiography
IF grade_2_hypertension AND signs_or_symptoms_of_lv_dysfunction THEN echocardiography
IF grade_3_hypertension AND signs_or_symptoms_of_lv_dysfunction THEN echocardiography
IF grade_2_hypertension THEN fundoscopy_or_retinal_imaging
IF grade_3_hypertension THEN fundoscopy_or_retinal_imaging
IF grade_1_hypertension AND diabetes_type_1_2 THEN fundoscopy_or_retinal_imaging
IF grade_2_hypertension AND diabetes_type_1_2 THEN fundoscopy_or_retinal_imaging
IF grade_3_hypertension AND diabetes_type_1_2 THEN fundoscopy_or_retinal_imaging
```

### DP1 - CVD risk assessment and screening

- **Question (natural language):** Which CVD risk assessment or screening should this individual get?
- **Type:** non-contradictory (several options can apply at once)
- **Options:** `systematic_CVD_risk_assessment`, `opportunistic_CVD_risk_assessment`, `opportunistic_BP_screening`
- **Page category:** Which tests or checks do I need? (Violet)
- **Inputs (facts):** `has_major_CV_risk_factor`, `male`, `female`, `age_over_40`, `age_under_40`, `age_over_50`, `age_under_50`, `postmenopausal`, `adult`, `at_risk_of_hypertension`, `overweight_obesity`, `family_history_of_hypertension`

| # | Natural language (ESC 2021 recommendation) | Class / Level | Rule(s) |
|---|---|---|---|
| 3.1.1 | Systematic global CVD risk assessment is recommended in individuals with any major vascular risk factor (i.e. family history of premature CVD, FH, CVD risk factors such as smoking, arterial hypertension, DM, raised lipid level, obesity, or comorbidities increasing CVD risk). | I / C | `IF has_major_CV_risk_factor THEN systematic_CVD_risk_assessment` |
| 3.1.2 | Systematic or opportunistic CV risk assessment in the general population in men >40 years of age and in women >50 years of age or postmenopausal with no known ASCVD risk factors may be considered. | IIb / C | `IF male AND age_over_40 AND NOT has_major_CV_risk_factor THEN MAYBE systematic_CVD_risk_assessment`<br>`IF male AND age_over_40 AND NOT has_major_CV_risk_factor THEN MAYBE opportunistic_CVD_risk_assessment`<br>`IF female AND age_over_50 AND NOT has_major_CV_risk_factor THEN MAYBE systematic_CVD_risk_assessment`<br>`IF female AND age_over_50 AND NOT has_major_CV_risk_factor THEN MAYBE opportunistic_CVD_risk_assessment`<br>`IF female AND postmenopausal AND NOT has_major_CV_risk_factor THEN MAYBE systematic_CVD_risk_assessment`<br>`IF female AND postmenopausal AND NOT has_major_CV_risk_factor THEN MAYBE opportunistic_CVD_risk_assessment` |
| 3.1.5 | Systematic CVD risk assessment in men <40 years of age and women <50 years of age with no known CV risk factors is not recommended. | III / C | `IF male AND age_under_40 AND NOT has_major_CV_risk_factor THEN NOT systematic_CVD_risk_assessment`<br>`IF female AND age_under_50 AND NOT has_major_CV_risk_factor THEN NOT systematic_CVD_risk_assessment` |
| 3.1.4 | Opportunistic screening of BP in adults at risk for the development of hypertension, such as those who are overweight or with a known family history of hypertension, should be considered. | IIa / B | `IF adult AND at_risk_of_hypertension THEN opportunistic_BP_screening`<br>`IF adult AND overweight_obesity THEN opportunistic_BP_screening`<br>`IF adult AND family_history_of_hypertension THEN opportunistic_BP_screening` |

**Process notes (guidance that is not a rule):**
- (3.1.3) After opportunistic CVD risk assessment, repeat screening after 5 years, or sooner if risk was close to treatment thresholds (IMP2 near_threshold). Timing only.

**Exact rules sent to COGNICA** (after OR-expansion; this is what the site runs):

```
IF has_major_CV_risk_factor THEN systematic_CVD_risk_assessment
IF male AND age_over_40 AND NOT has_major_CV_risk_factor THEN MAYBE systematic_CVD_risk_assessment
IF male AND age_over_40 AND NOT has_major_CV_risk_factor THEN MAYBE opportunistic_CVD_risk_assessment
IF female AND age_over_50 AND NOT has_major_CV_risk_factor THEN MAYBE systematic_CVD_risk_assessment
IF female AND age_over_50 AND NOT has_major_CV_risk_factor THEN MAYBE opportunistic_CVD_risk_assessment
IF female AND postmenopausal AND NOT has_major_CV_risk_factor THEN MAYBE systematic_CVD_risk_assessment
IF female AND postmenopausal AND NOT has_major_CV_risk_factor THEN MAYBE opportunistic_CVD_risk_assessment
IF male AND age_under_40 AND NOT has_major_CV_risk_factor THEN NOT systematic_CVD_risk_assessment
IF female AND age_under_50 AND NOT has_major_CV_risk_factor THEN NOT systematic_CVD_risk_assessment
IF adult AND at_risk_of_hypertension THEN opportunistic_BP_screening
IF adult AND overweight_obesity THEN opportunistic_BP_screening
IF adult AND family_history_of_hypertension THEN opportunistic_BP_screening
```

## Deliverable 4 - Full DPS map, colour-coded by category

### Colour key

| Category (card on the page) | Colour | Hex |
|---|---|---|
| What's my risk? | Red | `#e74c3c` |
| Which tests or checks do I need? | Violet | `#8b5cf6` |
| What treatment is right for me? | Blue | `#667eea` |
| Additional Recommendations | Green | `#22c55e` |
| General advice (applies to everyone) | Amber | `#d97706` |

### Nodes

| DP | Name | Type | Category | Colour |
|---|---|---|---|---|
| DP1 | CVD risk assessment and screening | non-contradictory | Which tests or checks do I need? | Violet `#8b5cf6` |
| DP2 | CVD risk category | contradictory | What's my risk? | Red `#e74c3c` |
| DP3 | Treatment of ASCVD risk factors in apparently healthy people | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP4 | Risk modifiers | non-contradictory | Which tests or checks do I need? | Violet `#8b5cf6` |
| DP5 | CVD assessment in specific clinical conditions | non-contradictory | Which tests or checks do I need? | Violet `#8b5cf6` |
| DP6 | Physical activity | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP7 | Nutrition and alcohol | non-contradictory | General advice (applies to everyone) | Amber `#d97706` |
| DP8 | Body weight management | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP9 | Mental healthcare and psychosocial interventions | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP10 | Smoking intervention | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP11 | Pharmacological LDL-C lowering (<70 years) | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP12 | Hypertriglyceridaemia drug treatment | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP13 | Statins in older people (>=70) | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP14 | Lipid lowering in diabetes | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP15 | Lipid management in CKD stage 3-5 | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP16 | BP classification and hypertension diagnosis | contradictory | What's my risk? | Red `#e74c3c` |
| DP17 | HMOD assessment | non-contradictory | Which tests or checks do I need? | Violet `#8b5cf6` |
| DP18 | Initiation of hypertension treatment | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP19 | Antihypertensive drug regimen | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP20 | Lifestyle in diabetes | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP21 | HbA1c target | contradictory | What treatment is right for me? | Blue `#667eea` |
| DP22 | Glucose-lowering and cardiorenal drugs in DM | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP23 | Antithrombotic therapy | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP24 | Cardiac rehabilitation | non-contradictory | Additional Recommendations | Green `#22c55e` |
| DP25 | Prevention in coronary artery disease | non-contradictory | Additional Recommendations | Green `#22c55e` |
| DP26 | Management of symptomatic HFrEF | non-contradictory | Additional Recommendations | Green `#22c55e` |
| DP27 | Secondary prevention in cerebrovascular disease | non-contradictory | Additional Recommendations | Green `#22c55e` |
| DP28 | Best medical therapy in LEAD | non-contradictory | Additional Recommendations | Green `#22c55e` |
| DP29 | Best medical therapy in CKD | non-contradictory | Additional Recommendations | Green `#22c55e` |
| DP30 | Risk factor management in atrial fibrillation | non-contradictory | Additional Recommendations | Green `#22c55e` |
| DP31 | BP target | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP32 | Anti-inflammatory preventive therapy | non-contradictory | What treatment is right for me? | Blue `#667eea` |
| DP33 | LDL-C goal | non-contradictory | What treatment is right for me? | Blue `#667eea` |

Note: DP7 (Nutrition and alcohol) has only unconditional rules, so on the site it lives entirely under General advice.

### Edges (one DP's answer used as an input by another)

Only links that an encoded rule actually uses. Source -> target, with the source outputs involved.

| From | To | Outputs used |
|---|---|---|
| DP2 CVD risk category | DP3 Treatment of ASCVD risk factors in apparently healthy people | `very_high_risk`, `high_risk` |
| DP2 CVD risk category | DP4 Risk modifiers | `high_risk`, `very_high_risk` |
| DP16 BP classification and hypertension diagnosis | DP5 CVD assessment in specific clinical conditions | `grade_1_hypertension`, `grade_2_hypertension`, `grade_3_hypertension` |
| DP2 CVD risk category | DP8 Body weight management | `high_risk` |
| DP33 LDL-C goal | DP11 Pharmacological LDL-C lowering (<70 years) | `LDL_C_goal_very_high_risk`, `LDL_C_goal_high_risk` |
| DP2 CVD risk category | DP11 Pharmacological LDL-C lowering (<70 years) | `very_high_risk` |
| DP2 CVD risk category | DP12 Hypertriglyceridaemia drug treatment | `high_risk`, `very_high_risk` |
| DP2 CVD risk category | DP13 Statins in older people (>=70) | `high_risk`, `very_high_risk` |
| DP16 BP classification and hypertension diagnosis | DP17 HMOD assessment | `grade_1_hypertension`, `grade_2_hypertension`, `grade_3_hypertension` |
| DP16 BP classification and hypertension diagnosis | DP18 Initiation of hypertension treatment | `grade_2_hypertension`, `grade_3_hypertension`, `high_normal_BP`, `grade_1_hypertension` |
| DP2 CVD risk category | DP19 Antihypertensive drug regimen | `low_to_moderate_risk` |
| DP16 BP classification and hypertension diagnosis | DP19 Antihypertensive drug regimen | `grade_1_hypertension` |
| DP2 CVD risk category | DP23 Antithrombotic therapy | `high_risk`, `very_high_risk`, `low_to_moderate_risk` |
| DP16 BP classification and hypertension diagnosis | DP25 Prevention in coronary artery disease | `grade_1_hypertension`, `grade_2_hypertension`, `grade_3_hypertension` |
| DP16 BP classification and hypertension diagnosis | DP28 Best medical therapy in LEAD | `grade_1_hypertension`, `grade_2_hypertension`, `grade_3_hypertension` |
| DP16 BP classification and hypertension diagnosis | DP29 Best medical therapy in CKD | `grade_1_hypertension`, `grade_2_hypertension`, `grade_3_hypertension` |
| DP16 BP classification and hypertension diagnosis | DP30 Risk factor management in atrial fibrillation | `grade_1_hypertension`, `grade_2_hypertension`, `grade_3_hypertension` |
| DP18 Initiation of hypertension treatment | DP31 BP target | `antihypertensive_drug_treatment` |
| DP2 CVD risk category | DP33 LDL-C goal | `very_high_risk`, `high_risk` |

Links listed in the DPS but with **no rule behind them** (draw dashed, or leave out): DP2->DP18, DP16->DP11, DP16->DP23, DP33->DP12, DP33->DP14.

Hub DPs: DP2 (risk category) and DP16 (BP category) feed most of the rest; DP33 (LDL-C goal) feeds DP11; DP18 (start BP drugs) feeds DP31.

### Ready-to-render diagram (Mermaid)

Paste into any Mermaid renderer (mermaid.live, GitHub, Notion, Obsidian, draw.io > Arrange > Insert > Mermaid).

```mermaid
flowchart LR
  subgraph risk["What's my risk?"]
    DP2["DP2: CVD risk category"]:::risk
    DP16["DP16: BP classification and hypertension diagnosis"]:::risk
  end
  subgraph checks["Which tests or checks do I need?"]
    DP1["DP1: CVD risk assessment and screening"]:::checks
    DP4["DP4: Risk modifiers"]:::checks
    DP5["DP5: CVD assessment in specific clinical conditions"]:::checks
    DP17["DP17: HMOD assessment"]:::checks
  end
  subgraph treatment["What treatment is right for me?"]
    DP3["DP3: Treatment of ASCVD risk factors in apparently healthy people"]:::treatment
    DP6["DP6: Physical activity"]:::treatment
    DP8["DP8: Body weight management"]:::treatment
    DP9["DP9: Mental healthcare and psychosocial interventions"]:::treatment
    DP10["DP10: Smoking intervention"]:::treatment
    DP11["DP11: Pharmacological LDL-C lowering (<70 years)"]:::treatment
    DP12["DP12: Hypertriglyceridaemia drug treatment"]:::treatment
    DP13["DP13: Statins in older people (>=70)"]:::treatment
    DP14["DP14: Lipid lowering in diabetes"]:::treatment
    DP15["DP15: Lipid management in CKD stage 3-5"]:::treatment
    DP18["DP18: Initiation of hypertension treatment"]:::treatment
    DP19["DP19: Antihypertensive drug regimen"]:::treatment
    DP20["DP20: Lifestyle in diabetes"]:::treatment
    DP21["DP21: HbA1c target"]:::treatment
    DP22["DP22: Glucose-lowering and cardiorenal drugs in DM"]:::treatment
    DP23["DP23: Antithrombotic therapy"]:::treatment
    DP31["DP31: BP target"]:::treatment
    DP32["DP32: Anti-inflammatory preventive therapy"]:::treatment
    DP33["DP33: LDL-C goal"]:::treatment
  end
  subgraph additional["Additional Recommendations"]
    DP24["DP24: Cardiac rehabilitation"]:::additional
    DP25["DP25: Prevention in coronary artery disease"]:::additional
    DP26["DP26: Management of symptomatic HFrEF"]:::additional
    DP27["DP27: Secondary prevention in cerebrovascular disease"]:::additional
    DP28["DP28: Best medical therapy in LEAD"]:::additional
    DP29["DP29: Best medical therapy in CKD"]:::additional
    DP30["DP30: Risk factor management in atrial fibrillation"]:::additional
  end
  subgraph general["General advice (applies to everyone)"]
    DP7["DP7: Nutrition and alcohol"]:::general
  end
  DP2 --> DP3
  DP2 --> DP4
  DP16 --> DP5
  DP2 --> DP8
  DP33 --> DP11
  DP2 --> DP11
  DP2 --> DP12
  DP2 --> DP13
  DP16 --> DP17
  DP16 --> DP18
  DP2 --> DP19
  DP16 --> DP19
  DP2 --> DP23
  DP16 --> DP25
  DP16 --> DP28
  DP16 --> DP29
  DP16 --> DP30
  DP18 --> DP31
  DP2 --> DP33
  DP2 -.-> DP18
  DP16 -.-> DP11
  DP16 -.-> DP23
  DP33 -.-> DP12
  DP33 -.-> DP14
  classDef risk fill:#e74c3c22,stroke:#e74c3c,stroke-width:2px,color:#111
  classDef checks fill:#8b5cf622,stroke:#8b5cf6,stroke-width:2px,color:#111
  classDef treatment fill:#667eea22,stroke:#667eea,stroke-width:2px,color:#111
  classDef additional fill:#22c55e22,stroke:#22c55e,stroke-width:2px,color:#111
  classDef general fill:#d9770622,stroke:#d97706,stroke-width:2px,color:#111
```

## Where this comes from

- DPS export: `2021_ESC_Guidelines_on_cardiovascular_di_2026-12-01_dps.json`
- Rules the site runs: `Backend/src/main/resources/data/medai2-decision-problems.json` (built by `tools/convert-dps.ps1`)
- Categories and colours: `Backend/src/main/resources/static/medai2.html` (`DP_CATEGORY_MAP`, `.cat-*` styles)
