# Mutation testing results (RQ4)

Produced by `python scripts/mutants.py run --labels weak`. Tests used: the generated tests labelled **weak**. A mutant is **caught** by a set of tests if at least one test that passed on the unmutated app fails on the mutant. Per-test rows: `mutation_results_weak.csv`.

## Mutants caught by each model and prompt

| Mutant | Description | Target cases | gemini-3.5-flash A | gemini-3.5-flash B |
|---|---|---|---|---|
| M01 | Login: the Email 'required' check is removed | TC01, TC03 | TC03 | – |
| M02 | Login: the password is shown in plain text | TC08 | – | – |
| M03 | Login: the user-record check is inverted | TC04, TC06 | – | – |
| M04 | Register: each block's room list is one room short | TC19, TC20 | – | – |
| M05 | Register: the 'select both block and room' check is removed | TC18 | – | – |
| M06 | Dashboard: staff can open Create Staff | TC31 | – | – |
| M07 | Dashboard: students can open All Issues | TC26 | – | – |
| M08 | Room Availability: full rooms are shown as Available | TC36 | TC36 | TC35, TC36 |
| M09 | Create Staff: the admin-only check lets any logged-in user in | TC51 | – | – |
| M10 | Create Staff: the email format check is removed | TC53 | – | – |
| **Caught** | | | **2/10** | **1/10** |

## Tests labelled weak per model and prompt

- gemini-3.5-flash A: 6 tests labelled weak, 6 pass on the unmutated app
- gemini-3.5-flash B: 7 tests labelled weak, 7 pass on the unmutated app
