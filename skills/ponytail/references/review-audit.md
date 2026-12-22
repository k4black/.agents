# Ponytail `review` and `audit` Reference

Scope: over-engineering and test bloat only. Correctness, security, and performance go to `code-review`. A `shortcut:` comment naming its limit is a decision, not a finding. One smoke test or assert self-check is the minimum, never bloat.

- `review` reads the current diff (or named scope) and the code it touches.
- `audit` reads the whole tree, ranks findings biggest cut first, and hunts for: dependencies the stdlib or platform ships, single-implementation interfaces, wrappers that only delegate, dead flags and config, permanently skipped tests with no linked ticket.

## Output format

One line per finding: `<file>:L<line>: <tag> <what to cut>. <replacement>.`

Code tags:
- `delete:` dead code, unused flexibility, speculative feature. Replacement: nothing.
- `stdlib:` / `native:` hand-rolled code the stdlib or platform ships. Name the function/feature.
- `yagni:` abstraction with one implementation, unused config, layer with one caller.
- `shrink:` same logic, fewer lines. Show the shorter form.

Test tags:
- `trivial:` asserts a getter, constant, unused default, framework behavior, or nothing.
- `overlap:` same path another test already covers. Name the survivor.
- `untangle:` setup out of proportion to the assertion (oversized fixture, mock returning mock, golden file instead of literal).
- `merge:` near-identical tests differing only in data. Show parameterized form, keep case ids.
- `tautological:` expected value computed the same way as the code. Replace with literal or delete.
- `logic:` `if`, `switch`, loop, or computation in a test body. Split or hard-code expected value.

Before proposing a test deletion: grep the test name and `git log -S` it for a bug/issue/incident reference. A test pinning a past bug stays.

During review, also check boundary values next to every limit (off-by-one, empty, max, timeout/cap thresholds).

## Examples

```
L12-38: stdlib: 27-line validator class. "@" in email, 1 line, real validation is the confirmation mail.
L4: native: moment.js imported for one format call. Intl.DateTimeFormat, 0 deps.
repo.py:L88: yagni: AbstractRepository with one implementation. Inline it until a second one exists.
test_x.py:L10-60: merge: five tests differ only in the input literal. One parametrize table, keep ids.
```

Nothing to cut: `Lean already. Ship.`
