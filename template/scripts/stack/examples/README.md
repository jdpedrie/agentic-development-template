# Stack script examples

Worked sets of the five scripts `scripts/stack/` needs
([the contract](../../../docs/development/README.md#the-stack-scripts)).
Copy one set over the stubs and adjust it:

```
cp scripts/stack/examples/go/*.sh scripts/stack/
```

| Set | Uses | State |
|---|---|---|
| `go/` | The Go toolchain pinned by `.go-version`; `gofmt`, `go vet` | Exercised end to end by the template's own test |
| `python/` | `uv`, `ruff`, `pytest`, `pytest-cov` | `test`, `lint` and `coverage` were run by hand against a small project when the template was written; the template's own test does not exercise them, and `build` and `test-impacted` were not run. Run each once and read its output before trusting it |

For another stack, write the five scripts to the contract. The two that take
thought are `coverage.sh`, which must print one number as its last line, and
`test-impacted.sh`, which must fall back to the full suite for any change it
cannot map to a set of tests.

Delete this directory once `scripts/stack/` is written.
