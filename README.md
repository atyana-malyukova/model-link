# model-link

Model directories drift between checkouts, cache dirs and containers. `model-link`
keeps one stable cache path and points it at whichever model directory you are
currently using.

## Usage

```sh
bin/model-link --config config/model-link.json --check
bin/model-link --config config/model-link.json --apply
```

Exit codes: 0 clean, 2 usage, 3 drift, 4 config or source error.
