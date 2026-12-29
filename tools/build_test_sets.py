#!/usr/bin/env python3
"""Rebuild the Santos and Ucdal test sets for medai2.html from the evaluation inputs.

Reads   evaluation/santos/santos_vignettes_inputs.json (+ santos_vignettes_results.csv for the gold category)
        evaluation/ucdal/ucdal_inputs.json (+ ucdal_provisional_key.csv for the provisional answers)
Writes  Backend/src/main/resources/static/test-sets/santos.json and ucdal.json

The Test set (test.json) and the list of sets (index.json) are edited by hand.
Run from the repository root:  python3 tools/build_test_sets.py
"""
import csv
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
EVAL = os.path.join(ROOT, 'evaluation')
OUT = os.path.join(ROOT, 'Backend', 'src', 'main', 'resources', 'static', 'test-sets')


def sex_letter(sex):
    return {'male': 'M', 'female': 'F'}.get(sex, '')


def drop_empty(d):
    return {k: v for k, v in d.items() if v not in (None, '', [])}


def write(name, data):
    path = os.path.join(OUT, name)
    with open(path, 'w', encoding='utf-8') as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write('\n')
    print('wrote', os.path.relpath(path, ROOT), '-', len(data['cases']), 'cases')


def build_santos():
    src = json.load(open(os.path.join(EVAL, 'santos', 'santos_vignettes_inputs.json'), encoding='utf-8'))
    rows = {r['vignette']: r for r in csv.DictReader(
        open(os.path.join(EVAL, 'santos', 'santos_vignettes_results.csv'), encoding='utf-8'))}
    cases = []
    for c in src['cases']:
        n = str(c['vignette'])
        row = rows.get(n, {})
        follow = row.get('medai2_rerun_tell_us_more_answers', '')
        cases.append(drop_empty({
            'id': n,
            'label': f"Santos vignette {n}",
            'short': f"{c['age']}{sex_letter(c['sex'])}" + (f", SCORE2 {c['score2_pct']}%" if c.get('score2_pct') is not None else ''),
            'age': c['age'], 'sex': c['sex'], 'bmi': c.get('bmi'),
            'sys': c.get('sbp'), 'dia': c.get('dbp'),
            'ldl': c.get('ldl_mmol_l'), 'tg': c.get('tg_mmol_l'),
            'score2': c.get('score2_pct'),
            'ticks': c.get('medai2_checkboxes', []),
            'notes': c.get('notes_field', ''),
            'expected': f"Risk category: {row['gold_category']} (cardiologists' gold standard)" if row.get('gold_category') else '',
            'followUp': follow,
        }))
    write('santos.json', {
        'id': 'santos',
        'name': 'Santos vignettes',
        'source': 'Santos et al. 2026, Eur Heart J Digit Health (CLARITY Phase I). Inputs as entered on 9 Dec 2026; '
                  'SCORE2 % is Santos\'s calculator value. See evaluation/santos/README.md.',
        'cases': cases,
    })


def build_ucdal():
    src = json.load(open(os.path.join(EVAL, 'ucdal', 'ucdal_inputs.json'), encoding='utf-8'))
    key = {}
    for r in csv.DictReader(open(os.path.join(EVAL, 'ucdal', 'ucdal_provisional_key.csv'), encoding='utf-8')):
        key.setdefault(r['case'], []).append(f"{r['type']}: {r['provisional_answer']}")
    cases = []
    for c in src:
        n = str(c['n'])
        cases.append(drop_empty({
            'id': n,
            'label': f"Ucdal case {n}",
            'short': f"{c['age']}{sex_letter(c['sex'])}" + (f", SCORE2 {c['score2']}%" if c.get('score2') is not None else ''),
            'age': c['age'], 'sex': c['sex'], 'bmi': c.get('bmi'),
            'sys': c.get('sbp'), 'dia': c.get('dbp'),
            'ldl': c.get('ldl'), 'tg': c.get('tg'),
            'score2': c.get('score2'),
            'ticks': c.get('m2', []),
            'notes': c.get('notes', ''),
            'expected': ('Provisional key (not yet clinician-reviewed): ' + '; '.join(key[n])) if n in key else '',
        }))
    write('ucdal.json', {
        'id': 'ucdal',
        'name': 'Ucdal vignettes',
        'source': 'Ucdal et al. 2025, Cureus 17(8):e91363 (CC BY 4.0). Inputs as entered on 9 Dec 2026; '
                  'SCORE2 % from evaluation/ucdal/score2.py. Answer key is provisional. See evaluation/ucdal/README.md.',
        'cases': cases,
    })


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    build_santos()
    build_ucdal()
