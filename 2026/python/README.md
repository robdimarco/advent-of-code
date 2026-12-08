# Python solutions

## Setup

From the `python` directory:

```sh
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## Day 7

`day7.py` turns each line of the input into Z3 equations and solves them. Each coordinate is a complex number `x + y*i`.

| Line | Equation |
| --- | --- |
| `A is at X,Y` | `A = X + Y*i` |
| `A is ±X,±Y from B` | `A = B + X + Y*i` |
| `A is between B and C` | `A = (B + C) / 2` |

### From the command line

```sh
python3 day7.py                  # uses ../ruby/day7.txt
python3 day7.py path/to/input.txt
```

This prints the `SHOVEL` coordinate for the test data and then for the input file.

### As a library

```python
from day7 import run, TEST_DATA

run(TEST_DATA, "SHOVEL")  # (10185+13797j)
```

`run(data, target)` takes a list of lines and a label, and returns the label's coordinate as a Python `complex`.

- If the label never appears in the data, it raises `KeyError`.
- If the rules contradict each other, it raises `RuntimeError`.
- If the rules don't pin the label down, it returns one arbitrary valid value instead of raising an error.
