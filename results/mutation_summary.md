# Mutation testing results (RQ4)

Produced by `python scripts/mutants.py run`. Tests used: the generated tests labelled **correct**. A mutant is **caught** by a set of tests if at least one test that passed on the unmutated app fails on the mutant. Per-test rows: `mutation_results.csv`.

## Mutants caught by each model and prompt

| Mutant | Description | Target cases | gemini-3.5-flash A | gemini-3.5-flash B | gpt-oss-120b A | gpt-oss-120b B |
|---|---|---|---|---|---|---|
| M01 | Login: the Email 'required' check is removed | TC01, TC03 | – | TC01, TC03 | – | TC01 |
| M02 | Login: the password is shown in plain text | TC08 | TC08 | TC08 | – | – |
| M03 | Login: the user-record check is inverted | TC04, TC06 | TC06 | TC04, TC06 | – | TC06 |
| M04 | Register: each block's room list is one room short | TC19, TC20 | TC20 | TC19, TC20 | – | – |
| M05 | Register: the 'select both block and room' check is removed | TC18 | TC18 | TC18 | TC18 | – |
| M06 | Dashboard: staff can open Create Staff | TC31 | – | TC31 | – | – |
| M07 | Dashboard: students can open All Issues | TC26 | – | TC26 | – | TC26 |
| M08 | Room Availability: full rooms are shown as Available | TC36 | – | – | – | – |
| M09 | Create Staff: the admin-only check lets any logged-in user in | TC51 | TC51 | TC51 | – | – |
| M10 | Create Staff: the email format check is removed | TC53 | TC53 | TC53 | – | – |
| **Caught** | | | **6/10** | **9/10** | **1/10** | **3/10** |

## Correct tests per model and prompt

- gemini-3.5-flash A: 23 tests labelled correct, 23 pass on the unmutated app
- gemini-3.5-flash B: 45 tests labelled correct, 45 pass on the unmutated app
- gpt-oss-120b A: 11 tests labelled correct, 11 pass on the unmutated app
- gpt-oss-120b B: 12 tests labelled correct, 12 pass on the unmutated app
