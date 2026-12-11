# model-link

Model directories drift between checkouts, cache dirs and containers. `model-link`
keeps one stable cache path and points it at whichever model directory you are
currently using, refusing to clobber anything that is not a symlink.

## Behaviour

- Reads `config/model-link.json`: a `cache_root` plus a `links` list.
- Default action is `--check`: prints drift, exits 3, changes nothing.
- `--apply` creates missing links and repoints stale ones.
- `--dry-run` prints the plan and touches nothing.
- A regular file or directory at the target path aborts with exit 4.
- Sources must exist before a link is written; missing sources exit 4.
- `~` in config values expands against `$HOME`.

## Usage

```sh
bin/model-link --config config/model-link.json --check
bin/model-link --config config/model-link.json --apply
```

Sample check output:

```text
drift /home/u/.cache/model-link/models -> /home/u/models (missing)
drift /home/u/.cache/model-link/nginx-logs -> /var/log/nginx (stale)
2 link(s) out of date
```

## Caveats

- Symlink mode only; bind mounts and copies are out of scope.
- Exit codes: 0 clean, 2 usage, 3 drift, 4 config or source error.
- No locking; do not run two `--apply` passes against the same cache root.

## Tests

```sh
bash tests/run-tests.sh
```
