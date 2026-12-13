# withsay-examples

Usually checked out as `examples/` inside the core workspace (github.com/withsay-ai/withsay).
Examples load the CLI and the clients from the parent checkout (`../../clients/`), so they only
run there. Core's CLAUDE.md has the safety rules and the cross-repo flow.

## Running one

From the workspace root:

```sh
cargo build -p withsay-cli
export WITHSAY_BIN="$PWD/target/debug/withsay"
(cd clients/typescript && npm ci && npm run build)   # only for -typescript examples
cd examples/<name>
sh run.sh | npm ci && npm start | uv run --locked main.py   # whichever the example has
```

## Rules every example keeps

- Offline: scripted model, no API key, no network beyond package installs.
- Starts its own daemon with a temporary HOME; writes nothing outside a temp dir, `.venv/` or `node_modules/`.
- Checks its own scenarios and exits non-zero when one fails.
- A new example needs a row in README.md, an entry in core's CI `examples` matrix and a recording in
  withsay-docs. Core's `/new-example` skill walks through it.
