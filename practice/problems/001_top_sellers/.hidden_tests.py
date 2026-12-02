import pytest
from solution import topSellers

_big = [f"p{i % 50000}|{i % 7}" for i in range(200000)]

CASES = [
    ("empty_input",            [], 3, []),
    ("k_zero",                 ["a|1", "b|2"], 0, []),
    ("all_tied_first_seen",    ["c|5", "a|5", "b|5"], 3, ["c", "a", "b"]),
    ("tie_reached_later",      ["b|1", "a|2", "b|1"], 2, ["b", "a"]),
    ("zero_quantity_counts",   ["x|0"], 1, ["x"]),
    ("negative_ignored",       ["a|-3", "b|1"], 5, ["b"]),
    ("non_digit_quantities",   ["a|3.5", "b|", "c|abc", "d|+2", "e|2"], 5, ["e"]),
    ("two_pipes_ignored",      ["a|b|3", "c|1"], 5, ["c"]),
    ("empty_name_ignored",     ["  |4", "z|1"], 5, ["z"]),
    ("case_merge",             ["APPLE|1", "apple|1", "Apple|1", "kiwi|2"], 2, ["apple", "kiwi"]),
    ("first_valid_record_tie", ["b|x", "a|1", "b|1"], 2, ["a", "b"]),
    ("large_input",            _big, 3, None),
]


def _large_expected():
    totals = {}
    for i in range(200000):
        totals[f"p{i % 50000}"] = totals.get(f"p{i % 50000}", 0) + i % 7
    order = {name: idx for idx, name in enumerate(totals)}
    return sorted(totals, key=lambda n: (-totals[n], order[n]))[:3]


@pytest.mark.parametrize("name,records,k,expected", CASES, ids=[c[0] for c in CASES])
def test_hidden(name, records, k, expected):
    if expected is None:
        expected = _large_expected()
    assert topSellers(list(records), k) == expected
