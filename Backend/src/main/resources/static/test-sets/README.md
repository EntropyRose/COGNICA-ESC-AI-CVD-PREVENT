# Medai2 test sets

The patient switcher on `medai2.html` (Patient Information → Patient) has a **Set** picker. It shows one set
at a time; ◀ ▶ step through that set, and Ctrl+Shift+1–9 load its 1st–9th case. The chosen set is remembered
in the browser. The first set in `index.json` is the default.

| File | Set | Cases |
|---|---|---|
| `test.json` | Test cases (keep in step with "ESC AI CVD PREVENT (ESC DPS): Test Cases") | 9 |
| `santos.json` | Santos et al. 2026 vignettes | 30 |
| `ucdal.json` | Ucdal et al. 2025 vignettes (the 19 cases that were run) | 19 |

`santos.json` and `ucdal.json` are generated from `evaluation/santos` and `evaluation/ucdal` with
`python3 tools/build_test_sets.py` (run from the repository root). Edit the evaluation inputs and rerun it,
rather than editing those two files by hand.

## Adding a set

1. Put a new file in this folder, for example `nice.json`:

   ```json
   {
     "id": "nice",
     "name": "NICE vignettes",
     "source": "Where the cases come from (shown under the reference answer).",
     "cases": [
       { "id": "1", "label": "NICE case 1", "short": "64M",
         "age": 64, "sex": "male", "sys": 140, "dia": 85,
         "ticks": ["cond-hypertension"], "notes": "free text for the notes box",
         "expected": "optional reference answer", "followUp": "optional Tell us more answers" }
     ]
   }
   ```

2. Add one line to `index.json`, in the place you want it in the picker:

   ```json
   { "id": "nice", "name": "NICE vignettes", "file": "nice.json" }
   ```

3. Push, then update the VM as usual (`git pull`, `sudo systemctl restart cognica`).

## Case fields

All are optional except `id` and `label`.

| Field | Form field |
|---|---|
| `age`, `sex` (`male` / `female`) | Demographics |
| `sys`, `dia` | Office BP (mmHg) |
| `bmi` | BMI |
| `ldl`, `tg`, `totalChol`, `hdl` | Lipids (mmol/L) |
| `score2` | SCORE2 / SCORE2-OP % (left out = calculated by the page when it can) |
| `ticks` | ids of the checkboxes to tick, e.g. `cond-smoking`, `hist-mi`, `x-med-statin` |
| `notes` | Additional information box |
| `generalAdvice: true` | Shows the general advice card, no patient |
| `expected`, `followUp` | Shown under "Reference answer for this case" only; not sent to COGNICA |

A tick id with no matching checkbox is skipped, and the load message names it.
