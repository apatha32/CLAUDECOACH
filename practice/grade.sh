#!/usr/bin/env bash
# Usage:
#   ./grade.sh check  problems/001_slug   # visible tests only
#   ./grade.sh submit problems/001_slug   # hidden tests, HackerRank-style score
#   ./grade.sh check  sql/001_slug        # run query.sql, print result
#   ./grade.sh submit sql/001_slug        # run query.sql, diff against expected.csv
set -uo pipefail
cd "$(dirname "$0")"

mode="${1:-}"; dir="${2:-}"
if [[ -z "$mode" || -z "$dir" || ! -d "$dir" ]]; then
  echo "usage: ./grade.sh check|submit <problems/NNN_slug | sql/NNN_slug>"; exit 2
fi
dir="${dir%/}"
PY="${PYTHON:-python3}"

score() {  # parse "N passed, M failed" from pytest summary
  local out="$1" p f e
  p=$(grep -oE '[0-9]+ passed' <<<"$out" | grep -oE '[0-9]+' | tail -1); p=${p:-0}
  f=$(grep -oE '[0-9]+ failed' <<<"$out" | grep -oE '[0-9]+' | tail -1); f=${f:-0}
  e=$(grep -oE '[0-9]+ errors?' <<<"$out" | grep -oE '[0-9]+' | tail -1); e=${e:-0}
  echo "$p/$((p+f+e)) test cases passed"
}

if [[ "$dir" == problems/* ]]; then
  if ! err=$("$PY" -m py_compile "$dir/solution.py" 2>&1); then
    echo "Compilation error in solution.py:"; echo "$err" | tail -4; exit 1
  fi
  case "$mode" in
    check)
      (cd "$dir" && "$PY" -m pytest -q -p no:cacheprovider --tb=short tests_visible.py) ;;
    submit)
      tmp=$(mktemp -d -t gradepy); trap 'rm -rf "$tmp"' EXIT
      cp "$dir/.hidden_tests.py" "$tmp/test_hidden.py"   # pytest can't import dot-named modules
      out=$(cd "$tmp" && PYTHONPATH="$OLDPWD/$dir" "$PY" -m pytest -q -p no:cacheprovider --tb=no -rf test_hidden.py 2>&1)
      grep -E '^(FAILED|ERROR)' <<<"$out" | sed -E 's/ - .*//'
      score "$out" ;;
    *) echo "unknown mode: $mode"; exit 2 ;;
  esac
elif [[ "$dir" == sql/* ]]; then
  db=$(mktemp -t gradesql); trap 'rm -f "$db"' EXIT
  sqlite3 "$db" < "$dir/schema.sql" || { echo "schema.sql failed to load"; exit 1; }
  if ! grep -qE '[^[:space:]]' "$dir/query.sql"; then echo "query.sql is empty"; exit 1; fi
  result=$(sqlite3 -csv -header "$db" < "$dir/query.sql" 2>&1 | tr -d '\r')
  case "$mode" in
    check) echo "$result" ;;
    submit)
      if diff -q <(echo "$result") <(tr -d '\r' < "$dir/expected.csv") >/dev/null; then
        echo "1/1 test cases passed"
      else
        echo "--- your output ---"; echo "$result"
        echo "0/1 test cases passed"
      fi ;;
    *) echo "unknown mode: $mode"; exit 2 ;;
  esac
else
  echo "path must start with problems/ or sql/"; exit 2
fi
