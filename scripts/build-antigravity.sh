#!/usr/bin/env bash
#
# Build the Antigravity CLI plugin from the Gemini CLI subagents.
#
# agents/<category>/<name>.md is the single source of truth. This script converts
# each one to Antigravity's subagent format and writes the plugin to
# antigravity/awesome-subagents/. Run it after adding or editing an agent; CI
# fails if the committed plugin is out of date.
#
# Conversion:
#   model   gemini-*-flash-lite*            -> flash_lite
#           gemini-*-flash*, gemini-helium  -> flash
#           gemini-*-pro*, carbon, neon     -> pro
#           anything else (or inherit)      -> omitted, so the session model is used
#   tools   read_file, read_many_files, list_directory -> view_file, list_dir
#           glob                       -> find_by_name
#           grep_search                -> grep_search
#           write_file                 -> write_to_file
#           replace                    -> replace_file_content, multi_replace_file_content
#           run_shell_command          -> run_command
#           google_web_search          -> search_web, read_url_content
#           web_fetch                  -> read_url_content
#           ask_user, write_todos and other Gemini CLI-only tools are dropped.
#   kind, temperature, max_turns, timeout_mins are Gemini CLI only and are dropped.
#   The system prompt (body) is copied unchanged.
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/agents"
PLUGIN="$ROOT/antigravity/awesome-subagents"
OUT="$PLUGIN/agents"

rm -rf "$OUT"
mkdir -p "$OUT"

convert() {
  awk '
    function emit(t) { if (!(t in seen)) { seen[t] = 1; order[++n] = t } }
    function map(t) {
      if (t == "read_file" || t == "read_many_files" || t == "list_directory") { emit("view_file"); emit("list_dir") }
      else if (t == "glob") emit("find_by_name")
      else if (t == "grep_search") emit("grep_search")
      else if (t == "write_file") emit("write_to_file")
      else if (t == "replace") { emit("replace_file_content"); emit("multi_replace_file_content") }
      else if (t == "run_shell_command") emit("run_command")
      else if (t == "google_web_search") { emit("search_web"); emit("read_url_content") }
      else if (t == "web_fetch") emit("read_url_content")
      else if (t == "ask_user" || t == "write_todos" || t == "activate_skill" || t == "get_internal_docs" || t == "list_mcp_resources" || t == "read_mcp_resource") { }
      else { print "unknown tool: " t > "/dev/stderr"; exit 2 }
    }
    NR == 1 && $0 == "---" { fm = 1; next }
    fm && $0 == "---" {
      fm = 0
      print "---"
      print name
      print desc
      if (n) { print "tools:"; for (i = 1; i <= n; i++) print "  - " order[i] }
      if (model != "") print "model: " model
      print "---"
      next
    }
    fm {
      if ($0 ~ /^name:/) name = $0
      else if ($0 ~ /^description:/) desc = $0
      else if ($0 ~ /^model:/) {
        m = $2
        if (m ~ /flash-lite/) model = "flash_lite"
        else if (m ~ /flash/ || m ~ /helium/) model = "flash"
        else if (m ~ /pro/ || m ~ /carbon/ || m ~ /neon/) model = "pro"
        else model = ""
      }
      else if ($0 ~ /^tools:/) intools = 1
      else if (intools && $0 ~ /^  - /) map($2)
      else intools = 0
      next
    }
    { print }
  ' "$1"
}

count=0
while IFS= read -r -d '' file; do
  convert "$file" > "$OUT/$(basename "$file")"
  count=$((count + 1))
done < <(find "$SRC" -type f -name '*.md' -print0 | sort -z)

langs="$(find "$SRC/language-specialists" -type f -name '*.md' | wc -l | tr -d ' ')"
version="$(sed -n 's/^## v\([0-9][0-9.]*\).*/\1/p' "$ROOT/CHANGELOG.md" | head -1)"
cat > "$PLUGIN/plugin.json" <<JSON
{
  "\$schema": "https://antigravity.google/schemas/v1/plugin.json",
  "name": "awesome-subagents",
  "displayName": "Awesome Subagents",
  "description": "$count production-ready AI coding subagents: automated code review, security auditing, test generation, DevOps, data and AI pipelines, and $langs language and framework specialists.",
  "version": "$version",
  "author": { "name": "Joseph Hampton", "url": "https://github.com/JosephHampton" },
  "homepage": "https://josephhampton.github.io/awesome-gemini-cli-subagents/",
  "repository": "https://github.com/JosephHampton/awesome-gemini-cli-subagents",
  "license": "CC0-1.0",
  "keywords": ["subagents", "code-review", "security", "testing", "devops", "ai"]
}
JSON

echo "Built $count Antigravity subagents in ${OUT#"$ROOT"/}"
