# Changelog

All notable changes to this project are documented here.

## v1.4.0

- **Model refresh.** `gemini-3-pro-preview` was shut down on 9 March 2026, so every agent pinned to it failed to start in Gemini CLI. Pro-tier agents now use `gemini-3.1-pro-preview` and flash-tier agents use `gemini-3.6-flash`, the replacements Google names on its deprecations page.
- **Editing tool.** Agents that write code now also declare `replace`, Gemini CLI's tool for editing part of a file, so they no longer rewrite whole files with `write_file` to change one line.
- **Antigravity build.** `write_file` and `replace` map to their own Antigravity tools, `web_fetch` and `list_directory` are mapped, Gemini 4 names (`carbon`, `neon`, `helium`) and `flash-lite` map to the right tier, and `plugin.json` now carries the full manifest (`$schema`, display name, version, author, licence, links) with a count built from `agents/`.
- **Validator.** Knows the current Gemini CLI tool list (`ask_user`, `write_todos`, `activate_skill` and others) and drops the retired `save_memory`.
- 13 new subagents (104 total): `a2a-agent-engineer`, `llm-observability-engineer` and `local-llm-engineer` (data, AI and databases); `agent-skills-author` and `context-engineer` (developer experience); `browser-automation-engineer` and `db-migration-reviewer` (quality and testing); `mcp-security-auditor`, `supply-chain-security-auditor` and `passkeys-webauthn-engineer` (security); `ai-governance-reviewer` (specialized domains); `zig-pro` and `elixir-pro` (language specialists).
- From contributors: `web-headers-csp-auditor` (#17) and `pdf-redaction-auditor` (#21).

## v1.3.1

- Documentation refresh: improved SEO metadata, consistent terminology across all docs and templates, normalized whitespace across all source files.

## v1.3.0

- 8 new subagents (89 total): `mcp-server-engineer`, `llm-evals-engineer` and `voice-ai-engineer` (data, AI and databases); `ai-red-teamer` and `privacy-engineer` (security); `finops-engineer` and `platform-engineer` (infrastructure and DevOps); `design-system-engineer` (core development). Each ships in both Gemini CLI and Antigravity formats.

## v1.2.0

- **Antigravity CLI support.** All 81 agents now ship in Antigravity's subagent format as a ready-made plugin (`antigravity/awesome-subagents/`), generated from `agents/` by `scripts/build-antigravity.sh` and checked with `agy plugin validate --strict`. Gemini-format files are skipped by Antigravity, so this is needed to use them there.
- **New installer.** One-line `curl | bash` install with no clone, `--antigravity`, `--category` (repeatable), `--list` and `--uninstall`, alongside the existing `--project`.
- **CI.** `scripts/validate.sh` checks frontmatter, names, tools, README rows and the count badge, and that the Antigravity plugin is in sync. It runs on every push and pull request.
- README rewritten: install for both CLIs, a recipes section pairing agents for common workflows, updated field reference (`mcpServers`, `timeout_mins`, `@name` invocation) and an FAQ.
- Full CC0 1.0 license text, so GitHub detects the license.
- `AGENTS.md` added for agents working on this repo; `GEMINI.md` updated to match.

## v1.1.0

- 30 new subagents (81 total): ten new language specialists (Vue, Angular, Svelte, Flutter, Swift/iOS, Kotlin/Android, C#/.NET, Laravel, Rails, C++), LLM/RAG/MLOps and database experts, AWS / GitHub Actions / serverless / observability / CI-CD infrastructure agents, load and visual regression testing, container security, monorepo management, GraphQL, Electron, browser extensions, realtime systems, data visualization, and Stripe payments.
- Removed stray placeholder files from the repository root.

## v1.0.0 (Initial release)

- 51 subagents across 9 categories: core development, language specialists, infrastructure and DevOps, quality and testing, security, data/AI/databases, developer experience, specialized domains, and product and orchestration.
- One-line installer (`install-agents.sh`) to copy every agent into `~/.gemini/agents/`.
- Correct Gemini CLI frontmatter on every agent (`name`, `description`, `tools`, `model`, `temperature`, `max_turns`).
- Contributing guide and CC0 license.
