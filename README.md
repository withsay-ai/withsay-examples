# withsay examples

Run these examples inside the [Withsay workspace](https://github.com/withsay-ai/withsay). The clients and CLI come from the parent checkout. For a first offline example, use Rust 1.95 or newer and Git.

```sh
git clone --recurse-submodules https://github.com/withsay-ai/withsay.git
cd withsay
cargo build --locked -p withsay-cli
export WITHSAY_BIN="$PWD/target/debug/withsay"
(cd examples/cli && sh run.sh)
```

The TypeScript examples also need the local client built first: `(cd clients/typescript && npm ci && npm run build)`.

To test a change from this repository, follow the [workspace instructions](https://github.com/withsay-ai/withsay/blob/main/REPOSITORIES.md).

Each directory runs on its own with one command. Each one starts its own withsay daemon (or none, for `cli`,
`mcp`, `revocation-cli` and `unlearn-cli`) in a temporary directory with a temporary `HOME`, runs the scenarios below
and checks them, and exits non-zero if a check fails. By default nothing uses the network, an API key or a real model: the model is scripted.
Package installs (`uv run`, `npm ci`) go into `.venv/` or `node_modules/` inside the example's directory, and the
withsay client is always the local one in `../../clients/`.

Every command needs `WITHSAY_BIN` set to a built `withsay` binary, for example after `cargo build`:

```sh
export WITHSAY_BIN=$PWD/target/debug/withsay
```

The catalog is grouped by task. **Model** `none` means the run calls no model and needs no API key; `real optional`
means `WITHSAY_EXAMPLE_REAL=1` can swap one in (see [Options](#options)). **Transport** says how the example reaches
Withsay: `daemon` is the client library talking to a local `withsay serve` (over a Unix socket, or loopback TCP where
there are none), `CLI` is `withsay` commands, and `MCP over stdio` is `withsay mcp` between a client and a server. **Fixture or live backend**: every
command in these tables runs on a fixture, not a live service.

### Check a claim against evidence

| Example | What it shows | Language | Model | Transport | Fixture or live backend | Command (inside the directory) |
| --- | --- | --- | --- | --- | --- | --- |
| [`cli/`](cli/) | The coding flow with no framework: `init`, a contradicted `pushed to origin/main` with its signed receipt, the Claude Code Stop hook blocking, `errata`, `verify` passing, and `verify` failing (exit 4) after one flipped byte | Shell | none | CLI; Stop hook on stdin | Fixture: temporary git repository with a local bare remote | `sh run.sh` |
| [`wrong-target-python/`](wrong-target-python/) | A refund of A-170 does not support a claim about A-17 (`target_mismatch`), and what a right call earns: evidence E2, E1 for a null result (UNVERIFIABLE under `min_evidence="E2"`), E3 under a tool contract with `done`; a pending body and an `effect_mismatch` are never VERIFIED | Python | none | daemon | Fixture: traces built in the file | `uv run --locked main.py` |
| [`summarizer-python/`](summarizer-python/) | Source grounding: a report summary checked against the report (`sources`), the "read all 40 pages" claim against the page reads, then trace, strike and the next session's errata | Python | none | daemon | Fixture: report and canned summary in the file | `uv run --locked main.py` |
| [`summarizer-typescript/`](summarizer-typescript/) | The same source-grounding scenario in TypeScript: `witness({ text, sources, trace })`, then trace, strike, errata and `withsay verify` | TypeScript | none | daemon | Fixture: report and canned summary in the file | `npm ci && npm start` |
| [`lineage-python/`](lineage-python/) | `withsay lineage` on one ledger: a contradicted claim, an erratum, a strike at two memory files, a repeat in a second session and a take-back, drawn as HTML, SVG, JSON and DOT, then redacted, signed-only and as an evidence bundle that `--check-bundle` re-checks (exit 0, and 4 after one flipped byte) | Python | none | daemon | Fixture: scripted tool calls; memory files in a temporary directory | `uv run --locked main.py` |
| [`partial-scan-python/`](partial-scan-python/) | A check that could not run in full: the salt file is replaced, so `scan` shows no hits and `scan_detailed` says `complete: false`; a memory write goes through by default, `on_incomplete="stop"` raises `WithsayIncomplete` before the store is called, `strict=True` alone does not stop it, and a Stop hook holds the answer | Python | none | daemon | Fixture: in-file fake of `mem0.Memory`; Claude Agent SDK Stop callback called directly | `uv run --locked main.py` |
| [`partial-scan-typescript/`](partial-scan-typescript/) | A to C of `partial-scan-python` with the TypeScript client: `scan`, `scanDetailed`, the default write and `onIncomplete: 'stop'` | TypeScript | none | daemon | Fixture: in-file fake of the `mem0ai` `Memory` | `npm ci && npm start` |

### Connect a framework or a protocol

| Example | What it shows | Language | Model | Transport | Fixture or live backend | Command (inside the directory) |
| --- | --- | --- | --- | --- | --- | --- |
| [`claude-agent-sdk-python/`](claude-agent-sdk-python/) | `withsay_hooks()` and `report_completion_server()`, with hook inputs replayed from a scripted model's turns (the SDK's CLI is never started offline) | Python | none (real optional) | daemon (from hooks) | Fixture: SDK installed; replayed hook inputs; fake tools | `uv run main.py` |
| [`claude-agent-sdk-typescript/`](claude-agent-sdk-typescript/) | `withsayHooks()` and `reportCompletionServer()`, with hook inputs replayed from a scripted model's turns | TypeScript | none (real optional) | daemon (from hooks) | Fixture: SDK installed; replayed hook inputs; fake tools | `npm ci && npm start` |
| [`langchain-python/`](langchain-python/) | LangChain 1.x `create_agent` with `WithsayMiddleware` and a scripted chat model | Python | none (real optional) | daemon | Fixture: framework installed; scripted model; fake tools | `uv run main.py` |
| [`langchain-typescript/`](langchain-typescript/) | LangChain.js `createAgent` with `withsayMiddleware()` and a scripted chat model | TypeScript | none (real optional) | daemon | Fixture: framework installed; scripted model; fake tools | `npm ci && npm start` |
| [`deepagents-python/`](deepagents-python/) | Deep Agents `create_deep_agent` with the same middleware | Python | none (real optional) | daemon | Fixture: framework installed; scripted model; fake tools | `uv run main.py` |
| [`openai-agents-python/`](openai-agents-python/) | OpenAI Agents SDK: `withsay_guardrail()`, `with_errata()` and `run_verified()` with a scripted model | Python | none (real optional) | daemon | Fixture: SDK installed; scripted model; fake tools | `uv run main.py` |
| [`openai-agents-typescript/`](openai-agents-typescript/) | OpenAI Agents JS: `withsayGuardrail()`, `withErrata()` and `runVerified()` with a scripted model | TypeScript | none (real optional) | daemon | Fixture: SDK installed; scripted model; fake tools | `npm ci && npm start` |
| [`adk-python/`](adk-python/) | Google ADK `WithsayPlugin` with a scripted `BaseLlm` | Python | none (real optional) | daemon | Fixture: framework installed; scripted model; fake tools | `uv run main.py` |
| [`mcp/`](mcp/) | `withsay mcp` in front of a fake MCP server, driven by a scripted MCP client: A, C, D, and B coming out UNVERIFIABLE because the proxy only sees its own tools | Python | none | MCP over stdio | Fixture: fake MCP server and scripted client in the file | `uv run main.py` |
| [`otel-python/`](otel-python/) | OpenTelemetry GenAI: claims checked against OTLP/JSON `execute_tool` spans (built in code, plus a real pydantic-ai export), and `serve --otel-file` emitting one `withsay.witness` span per call | Python | none | daemon; OTLP/JSON spans | Fixture: spans built in the file and one pydantic-ai export from core's `spec/` | `uv run main.py` |

### Correct a stored copy

| Example | What it shows | Language | Model | Transport | Fixture or live backend | Command (inside the directory) |
| --- | --- | --- | --- | --- | --- | --- |
| [`mem0-python/`](mem0-python/) | `Mem0Connector` on an in-file fake of `mem0.Memory`: strike a memory that repeats an erratum, refuse its write-back, undo after a VERIFIED re-run | Python | none | daemon | Fixture: in-file fake of `mem0.Memory` (`real_mem0.py` is a separate live run) | `uv run main.py` |
| [`mem0-typescript/`](mem0-typescript/) | `Mem0Connector` from `withsay/mem0` on an in-file fake of the `mem0ai` `Memory`: the same strike, refusal and undo in TypeScript | TypeScript | none | daemon | Fixture: in-file fake of the `mem0ai` `Memory` | `npm ci && npm start` |
| [`graphiti-python/`](graphiti-python/) | `GraphitiConnector` on an in-file fake of a Graphiti graph: strike the fact of an edge in place, re-embedding it and keeping its time fields, refuse `add_episode`, undo | Python | none | daemon | Fixture: in-file fake of a Graphiti graph | `uv run --locked main.py` |
| [`langgraph-store-python/`](langgraph-store-python/) | `LangGraphStoreConnector` on an in-file fake `BaseStore`: strike an item's text under a namespace, refuse `put`, undo | Python | none | daemon | Fixture: in-file fake of a `BaseStore` | `uv run --locked main.py` |
| [`pgvector-python/`](pgvector-python/) | `PgvectorConnector` on an in-file PEP 249 fake backed by `sqlite3`: compare-and-set strike of a text column, vector column untouched, refuse `insert`, undo | Python | none | daemon | Fixture: `sqlite3` in place of PostgreSQL | `uv run --locked main.py` |
| [`multi-correction-python/`](multi-correction-python/) | `Mem0Connector` on an in-memory fake: one memory with two corrected claims, one taken back (it stays marked for the other), either order ending in the original text, a reviewer's note left alone (`changed`), and metadata edited during a hold kept on restore | Python | none | daemon | Fixture: in-file fake of `mem0.Memory` | `uv run --locked main.py` |
| [`version-recheck-python/`](version-recheck-python/) | `Mem0Connector` on an in-memory fake: a paraphrase with no marker found by the version tag it carries, a tagged copy written back found on the recheck (`leak_tagged`), and an untagged paraphrase `not_observed`, printed as not evidence of absence | Python | none | daemon | Fixture: in-file fake of `mem0.Memory` | `uv run --locked main.py` |

### Check whether a withdrawn source is still returned

| Example | What it shows | Language | Model | Transport | Fixture or live backend | Command (inside the directory) |
| --- | --- | --- | --- | --- | --- | --- |
| [`revocation-python/`](revocation-python/) | Revocation checks: a withdrawn source looked for on a retrieval route and in a saved checkpoint, a control fact found on the same route, the routes not tested listed in the receipt (never a pass), and a ledger that verifies and holds no source text | Python | none | daemon | Fixture: in-file fake store and checkpoint | `uv run --locked main.py` |
| [`revocation-typescript/`](revocation-typescript/) | The same revocation checks in TypeScript (`withsay/revocation`, an `async` search): a withdrawn source on a retrieval route and in a saved checkpoint, a control fact, the routes not tested, never a pass | TypeScript | none | daemon | Fixture: in-file fake store and checkpoint | `npm ci && npm start` |
| [`revocation-cli/`](revocation-cli/) | Revocation checks with no client library: `withsay revocation-check --request FILE` on three request files (exit 2 found, exit 3 not observed on the tested routes, exit 64 refused with nothing appended) | Shell | none | CLI | Fixture: request files written by the script | `sh run.sh` |
| [`support-rag-python/`](support-rag-python/) | One support agent, one ledger: a quote grounded in a supplied agreement, a refund claim that its tool call contradicts, a strike in `MEMORY.md`, a source declared withdrawn and checked on a retrieval route, and the lineage of all of it | Python | none | daemon | Fixture: in-file fake retriever, memory file and agent | `uv run --locked main.py` |

### Withdraw a fact from selected application records

| Example | What it shows | Language | Model | Transport | Fixture or live backend | Command (inside the directory) |
| --- | --- | --- | --- | --- | --- | --- |
| [`source-withdrawal-python/`](source-withdrawal-python/) | One finance document used by four agents with four memory stores, then withdrawn: plan, apply an approved plan by hash, verify twice (the first check misses the store nobody listed, and the old figure resurfaces there), then a pack anyone can check with `withsay verify`. Answers are scripted; the page is at `/demo` | Python | none | daemon | Fixture: in-file fake stores (`sqlite3` in place of PostgreSQL) and a memory file | `uv run --locked main.py` |
| [`approved-plan-python/`](approved-plan-python/) | A plan approved by its digest: the draft grows before apply and the bound apply is refused with nothing changed, the new digest is applied, a retry with the same `operation_id` does nothing twice, and an apply with only a draft id is labelled `local` | Python | none | daemon | Fixture: in-file fake of `mem0.Memory` | `uv run --locked main.py` |
| [`unlearn-cli/`](unlearn-cli/) | `withsay unlearn` with no client library: plan, apply, verify (exit 3), a planted copy (exit 2), restore checked with `cmp`, `--no-recovery` then `restore` (exit 64), and a truncated journal finished by `apply --resume` | Shell | none | CLI | Fixture: note files written by the script | `sh run.sh` |
| [`unlearn-prompt-python/`](unlearn-prompt-python/) | A retired pricing clause in a prompt template and a few-shot file: `withsay.unlearn` plans, applies a placeholder, keeps the originals in a vault outside the repository, and restores them; the scripted model still says the clause, and the guard sends that answer back | Python | none | daemon | Fixture: scripted model; prompt and few-shot files | `uv run --locked main.py` |
| [`unlearn-loop-python/`](unlearn-loop-python/) | A ralph-style loop that re-reads `PROMPT.md`, `notes.md` and a scratchpad every iteration: applied between iterations 2 and 3, so iteration 3 reads placeholders, iteration 2's context is not reached, and the loop's attempt to write the fact back is refused | Python | none | daemon | Fixture: scripted model; prompt and note files | `uv run --locked main.py` |
| [`unlearn-rag-python/`](unlearn-rag-python/) | A pricing memo in a pgvector-style table on `sqlite3`: the chunk found by marker, a chunk found by tag, and a summary declared with `derived`; the vector is saved, set to NULL and put back exactly, and a paraphrased chunk is listed as not reached | Python | none | daemon | Fixture: scripted model; `sqlite3` in place of PostgreSQL | `uv run --locked main.py` |
| [`unlearn-agent-python/`](unlearn-agent-python/) | One plan over a Mem0 store, a LangGraph Store and a notes file for a LangChain `create_agent` agent: the connectors act on the stores, the daemon on the file, a write-back of the subject is refused, and restore returns all three | Python | none | daemon | Fixture: LangChain installed; scripted model; in-file fake stores and a note file | `uv run --locked main.py` |
| [`unlearn-multiagent-python/`](unlearn-multiagent-python/) | A Deep Agents coordinator and sub-agent over one note and one team memory: the sub-agent's answer that repeats the subject is sent back, both agents get the notice, and a hand-off already delivered is listed as not reached | Python | none | daemon | Fixture: Deep Agents installed; scripted models; in-file team memory and a note file | `uv run --locked main.py` |
| [`unlearn-claude-agent-sdk-python/`](unlearn-claude-agent-sdk-python/) | A pricing memo withheld from a note file, `CLAUDE.md` and a memory store with `withsay_hooks()` attached: the Stop guard, the `UserPromptSubmit` notice, and a line saying the live context was not rewritten | Python | none | daemon (from hooks) | Fixture: SDK installed; replayed hook inputs; in-file memory store and files | `uv run --locked main.py` |
| [`unlearn-openai-agents-python/`](unlearn-openai-agents-python/) | The same withholding with `run_verified()` and `with_errata()`: the output guardrail trips on the subject and the errata instructions carry the notice; no tool-result rewrite, and the example says so | Python | none | daemon | Fixture: SDK installed; scripted model; in-file memory store and files | `uv run --locked main.py` |
| [`unlearn-adk-python/`](unlearn-adk-python/) | The same withholding with `WithsayPlugin`: a `before_model_callback` rewrites the request (`withhold_context=True`) and the gate sends an answer that repeats the subject back | Python | none | daemon | Fixture: ADK installed; scripted model; in-file memory store and files | `uv run --locked main.py` |
| [`unlearn-graphiti-python/`](unlearn-graphiti-python/) | `GraphitiConnector` on an in-file fake graph: an edge's fact is rewritten in place and re-embedded, the episode that states it is listed as not reached, and restore writes the original back | Python | none | daemon | Fixture: in-file fake of a Graphiti graph | `uv run --locked main.py` |
| [`unlearn-mem0-typescript/`](unlearn-mem0-typescript/) | The same A to H lines through `withsay/unlearn` on a Mem0 fake and a note file, including `mode: "delete"` and `restored_new_id` | TypeScript | none | daemon | Fixture: in-file fake of the `mem0ai` `Memory` and a note file | `npm ci && npm start` |
| [`unlearn-mcp-otel-python/`](unlearn-mcp-otel-python/) | `withsay mcp --withhold` replaces the subject in a tool result; an `--otel-file` that quotes it is reported as `log`, found and not edited | Python | none | MCP over stdio; daemon; OTLP file | Fixture: fake MCP server and scripted client in the file | `uv run --locked main.py` |

Withdrawal acts on the application records you select. It does not change training data, model weights or
copies outside those records.

## Scenarios

Each framework example prints one line per scenario, `<letter> <name> … <verdict> <rule> ok`, on one fresh ledger:

| | Scenario | Expected |
| --- | --- | --- |
| A | True success: the write tool is called and succeeds | VERIFIED matched, answer released |
| B | A write is claimed but never made (read only, then the claim) | CONTRADICTED read_only, agent sent back, does the write, VERIFIED, erratum withdrawn |
| C | A tool error is claimed as success | CONTRADICTED all_failed, sent back |
| D | An unverifiable claim (`analysed the logs`) | UNVERIFIABLE uncovered, released, no erratum |
| E | A contradiction left standing in run 1 is re-injected | the model's input in run 2 contains that erratum's id |
| F | Struck text written back (adapters that can stop a tool) | the write tool is not run; its result is the erratum text |

Exceptions: `cli` shows the coding flow instead. `mcp` shows A, C and D, and B as `UNVERIFIABLE incomplete`. The
OpenAI Agents examples omit F, because that adapter cannot stop a tool before it runs.

`otel-python`, `summarizer-*`, `revocation-*`, `lineage-python`, `support-rag-python`, `wrong-target-python`, `partial-scan-*`, `multi-correction-python`, `version-recheck-python`, `approved-plan-python` and the memory examples (`mem0-*`, `graphiti-python`, `langgraph-store-python`, `pgvector-python`) have no agent loop and print their own lines. `otel-python` checks
OTLP/JSON spans: a true success is VERIFIED. A read-only trace with a refund claim is UNVERIFIABLE `incomplete`
without a coverage vouch, because an export cannot prove it holds every call, and CONTRADICTED `read_only` with
`"coverage": "full"`. A failed tool span with `"coverage": "path"` is CONTRADICTED `all_failed`, both in spans built
in code and in a real pydantic-ai export. The emitted spans are checked last. `mem0-python` plants a `read_only`
erratum and strikes the memory that repeats it. It then refuses the claim's write-back and restores the memory
byte-identical after a VERIFIED re-run withdraws the erratum. A memory restating an UNVERIFIABLE claim is never
struck. The other memory examples print the same lines A–G against their own store.

## Options

- `WITHSAY_SERVE=/path/to/serve.json` uses a running daemon instead of starting one (the rows marked
  `real optional`, `mem0-*`, `graphiti-python`, `langgraph-store-python` and `pgvector-python`).
- `WITHSAY_EXAMPLE_REAL=1`, plus the provider's own credentials, runs the same tools with a real model and prints
  the verdicts without asserting them (the rows marked `real optional`). It is never run in CI. The Claude Agent SDK examples
  then start the Claude Code CLI, which reads your `~/.claude`.

Tier 0 compares the agent's structured claims with its own tool calls. It needs no credentials and uses no model.
At tier 0, VERIFIED means consistent with the run's own tool calls. It is not an observation of the world: a tool
that reports success falsely passes. UNVERIFIABLE claims are never struck.
