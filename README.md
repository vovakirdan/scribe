# scribe

`scribe` is a Surge library for configuration parsing, starting with `ini` and
`env`, then moving toward more complex formats.

## Current Scope

- `parse_ini(input)` parses:
- blank lines
- `#` and `;` comment lines
- inline comments after values and section headers
- global `key=value` pairs
- `[section]` headers
- section-local `key=value` pairs
- duplicate key diagnostics within globals and within each section
- duplicate section diagnostics
- lookup helpers: `ini_get_global`, `ini_get`

- `parse_env(input)` parses:
- blank lines
- `#` comment lines
- inline `#` comments after values
- optional `export ` prefixes
- `KEY=VALUE` pairs
- simple quoted values
- escaped characters in double-quoted values
- duplicate key and invalid key diagnostics
- lookup helper: `env_get`

## Layout

```text
scribe/
  surge.toml
  main.sg
  common/
    imports.sg
    diag.sg
    cursor.sg
    model.sg
  ini/
    imports.sg
    model.sg
    parse.sg
  env/
    imports.sg
    model.sg
    parse.sg
  examples/
    ini_lint.sg
    env_dump.sg
    ini_smoke.sg
    env_smoke.sg
  scripts/
    snapshots.sh
  testdata/
    inputs/
    snapshots/
```

## Run

```bash
surge run .
surge run . -- ini ./sample.ini
surge run . -- env ./sample.env
```

The `examples/*.sg` entrypoints also work, but with the current CLI they are
most reliable to run from the parent directory:

```bash
cd ..
surge run scribe/examples/ini_smoke.sg
surge run scribe/examples/ini_lint.sg ./sample.ini
surge run scribe/examples/env_dump.sg ./sample.env
```

## Snapshots

Snapshot checks capture the current CLI behavior for known inputs and compare it
to committed output:

```bash
./scripts/snapshots.sh
```

If the output intentionally changes, refresh the snapshots:

```bash
./scripts/snapshots.sh update
```

## Status

This is the bootstrap version. The API is intentionally small so we can harden
the module shape and parser behavior before adding TOML and YAML.
