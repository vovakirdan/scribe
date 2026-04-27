# scribe

`scribe` is a Surge configuration parsing library for INI, env files, and a
small practical TOML subset. It is meant to be installed as a Surge module and
imported from application code.

## Requirements

- Surge `0.1.10-dev` from commit `764931eb1dfd` or newer.
- The current Surge module manager records git module URLs in `surge.toml`; it
  does not pin tags or revisions yet.

Check your compiler:

```bash
surge version --full
```

## Install As A Module

From the root of a Surge project:

```bash
surge module add https://github.com/vovakirdan/scribe.git --as scribe
```

For local development before publishing the GitHub repository, use the same
module path through a local git URL:

```bash
surge module add file:///home/zov/projects/surge/surge/scribe --as scribe
```

The command clones the module into `deps/scribe` and writes this dependency to
your project's `surge.toml`:

```toml
[modules]
scribe = { source = "git", url = "https://github.com/vovakirdan/scribe.git" }
```

After cloning a project that already has `scribe` in `[modules]`, install
missing dependencies with:

```bash
surge module install
```

## Use As A Library

Import the format module you need:

```sg
import scribe/common::format_diag;
import scribe/ini::{parse_ini, ini_get};
import scribe/env::{parse_env, env_get};
import scribe/toml::{parse_toml, toml_get};
```

Minimal working example:

```sg
import scribe/common::format_diag;
import scribe/ini::{parse_ini, ini_get};
import scribe/env::{parse_env, env_get};
import scribe/toml::{parse_toml, toml_get};

@entrypoint
fn main() -> int {
    let ini_text: string =
        "[server]\n" +
        "host = localhost\n";
    let ini_res = parse_ini(&ini_text);
    compare ini_res {
        Success(doc) => {
            compare ini_get(&doc, "server", "host") {
                Some(host) => print("ini host=" + host);
                nothing => print("missing ini server.host");
            };
        }
        err => {
            print(format_diag(&err));
            return err.code to int;
        }
    };

    let env_text: string =
        "HOST=localhost\n" +
        "PORT=8080\n";
    let env_res = parse_env(&env_text);
    compare env_res {
        Success(doc) => {
            compare env_get(&doc, "PORT") {
                Some(port) => print("env port=" + port);
                nothing => print("missing env PORT");
            };
        }
        err => {
            print(format_diag(&err));
            return err.code to int;
        }
    };

    let toml_text: string =
        "[server]\n" +
        "host = \"localhost\"\n";
    let toml_res = parse_toml(&toml_text);
    compare toml_res {
        Success(doc) => {
            compare toml_get(&doc, "server", "host") {
                Some(host) => print("toml host=" + host);
                nothing => print("missing toml server.host");
            };
        }
        err => {
            print(format_diag(&err));
            return err.code to int;
        }
    };

    return 0;
}
```

Run it from the consuming project:

```bash
surge run .
```

Expected output:

```text
ini host=localhost
env port=8080
toml host=localhost
```

## API

### INI

```sg
import scribe/ini::{parse_ini, ini_entry_count, ini_get_global, ini_get};
```

Supported:

- blank lines
- `#` and `;` comment lines
- inline comments after values and section headers
- global `key=value` pairs
- `[section]` headers
- section-local `key=value` pairs
- continuation lines for indented INI values
- duplicate key diagnostics within globals and within each section
- duplicate section diagnostics

### Env

```sg
import scribe/env::{parse_env, env_entry_count, env_get};
```

Supported:

- blank lines
- `#` comment lines
- inline `#` comments after values
- optional `export ` prefixes
- `KEY=VALUE` pairs
- simple quoted values
- escaped characters in double-quoted values
- duplicate key and invalid key diagnostics

### TOML

```sg
import scribe/toml::{parse_toml, toml_entry_count, toml_get_global, toml_get};
```

Supported:

- blank lines
- `#` comment lines and inline comments
- top-level `key = value` pairs
- `[table]` headers
- table-local `key = value` pairs
- simple quoted values
- escaped characters in double-quoted values
- multiline arrays and triple-quoted strings as raw string values
- duplicate key and duplicate table diagnostics
- array tables are reported as unsupported

`scribe` keeps parsed values as strings. It does not try to type TOML booleans,
numbers, arrays, or inline tables yet.

## CLI

The repository also has a small smoke CLI:

```bash
surge run .
surge run . -- ini ./sample.ini
surge run . -- env ./sample.env
surge run . -- toml ./sample.toml
```

## Development Checks

Run from this repository:

```bash
surge diag .
bash scripts/snapshots.sh
surge build .
surge build --backend vm .
```

The `examples/*.sg` entrypoints are most reliable from the parent directory:

```bash
cd ..
surge run scribe/examples/ini_smoke.sg
surge run scribe/examples/env_smoke.sg
surge run scribe/examples/toml_smoke.sg
surge run scribe/examples/ini_lint.sg ./sample.ini
surge run scribe/examples/env_dump.sg ./sample.env
```
