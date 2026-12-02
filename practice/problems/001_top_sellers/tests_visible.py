from solution import topSellers


def test_sample_0():
    assert topSellers(["pen|4", "book|10", "pen|7", "ink|2"], 2) == ["pen", "book"]


def test_sample_1():
    assert topSellers([" Mug | 3", "mug|1", "Cap|4", "lamp|x"], 5) == ["mug", "cap"]
