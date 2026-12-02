# 1. Top Sellers  *(Easy)*

An online store exports its sales as a list of text records. Each record has the form

```
product_name|quantity
```

Implement the function `topSellers(records, k)` that returns the names of the `k` products with the
highest **total** quantity sold.

**Rules**
- Leading and trailing whitespace around the product name and the quantity must be ignored.
- Product names are **case-insensitive**: `"Mug"` and `"mug"` are the same product. Return names in lowercase.
- A record is **malformed**, and must be ignored completely, if any of these is true:
  - it does not contain exactly one `|`
  - the product name is empty after trimming
  - the quantity (after trimming) is not a non-negative integer written using digits only
- Products are ordered by total quantity, **highest first**. If two products have the same total, the one
  that appears **first in a valid record** comes first.
- If there are fewer than `k` distinct products, return all of them.

**Function Description**

Complete the function `topSellers` in the editor below.

`topSellers` has the following parameters:
- `string records[n]`: the sales records
- `int k`: the number of products to return

**Returns**
- `string[]`: up to `k` lowercase product names, ordered as described above

**Constraints**
- `0 ≤ n ≤ 2 × 10^5`
- `0 ≤ k ≤ 10^5`
- `1 ≤ length of records[i] ≤ 100`

---

**Sample Case 0**

```
records = ["pen|4", "book|10", "pen|7", "ink|2"]
k = 2
```
Output
```
["pen", "book"]
```
Explanation: totals are pen = 11, book = 10, ink = 2.

**Sample Case 1**

```
records = [" Mug | 3", "mug|1", "Cap|4", "lamp|x"]
k = 5
```
Output
```
["mug", "cap"]
```
Explanation: `"lamp|x"` is malformed. mug = 4 and cap = 4 are tied, and mug appeared first.
Only 2 products exist, so both are returned.
