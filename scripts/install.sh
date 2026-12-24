#!/usr/bin/env bash
# Idempotent bootstrap wiring Claude Code, Codex CLI, OpenCode, and Pi.
# Run on a fresh machine or after installing a CLI. New skills need no re-run.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Symlink target -> linkpath; back up any pre-existing non-symlink file.
link() {
  local target="$1" linkpath="$2"
  if [ -e "$linkpath" ] && [ ! -L "$linkpath" ]; then
    local bak="$linkpath.pre-agentic-tools.$(date +%Y%m%d%H%M%S).bak"
    mv "$linkpath" "$bak"
    echo "  backed up $linkpath -> $bak"
  fi
  ln -sfn "$target" "$linkpath"
  echo "  linked $linkpath -> $target"
}

# Register a stdio MCP server in both Claude Code and Codex if not already present.
add_mcp() {
  local name="$1"; shift
  if command -v claude >/dev/null 2>&1; then
    claude mcp list 2>/dev/null | grep -q "^${name}:" \
      && echo "  claude: $name ok" \
      || { claude mcp add --scope user --transport stdio "$name" -- "$@"; echo "  claude: added $name"; }
  fi
  if command -v codex >/dev/null 2>&1; then
    codex mcp list 2>/dev/null | grep -q "$name" \
      && echo "  codex: $name ok" \
      || { codex mcp add "$name" -- "$@"; echo "  codex: added $name"; }
  fi
}

# --- 0. preflight: homelab playbook installs binaries; this script wires them -

missing=()
for cmd in claude codex opencode pi jq dart crit; do
  command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
if [ ${#missing[@]} -gt 0 ]; then
  echo "missing: ${missing[*]} — install via the homelab MacBook playbook, then re-run" >&2
  exit 1
fi

# --- 1. skills & bin scripts --------------------------------------------------

# One root symlink per harness so new skills appear without re-running install.
"$REPO/scripts/link-skills.sh"

# Auto-link executable CLI helpers from bin/ into ~/.local/bin without clobbering foreign links.
if [ -d "$REPO/bin" ]; then
  echo "bin scripts"
  mkdir -p "$HOME/.local/bin"
  for script in "$REPO/bin/"*; do
    [ -f "$script" ] && [ -x "$script" ] || continue
    dest="$HOME/.local/bin/$(basename "$script")"
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$script" ]; then
      echo "  $dest ok"
    elif [ -L "$dest" ]; then
      echo "  warning: $dest already points to $(readlink "$dest") — skipping" >&2
    else
      link "$script" "$dest"
    fi
  done
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) echo "  warning: $HOME/.local/bin is not on PATH" >&2 ;;
  esac
fi

# --- 2. global rules ----------------------------------------------------------

echo "global rules"
mkdir -p "$HOME/.claude" "$HOME/.codex" "$HOME/.config/opencode" "$HOME/.pi/agent"
link "$REPO/GLOBAL-AGENTS.md" "$HOME/.claude/CLAUDE.md"
link "$REPO/GLOBAL-AGENTS.md" "$HOME/.codex/AGENTS.md"
link "$REPO/GLOBAL-AGENTS.md" "$HOME/.config/opencode/AGENTS.md"
link "$REPO/GLOBAL-AGENTS.md" "$HOME/.pi/agent/AGENTS.md"

# --- 3. Claude Code marketplaces + plugins (via CLI, never hand-edited) -------

if command -v claude >/dev/null 2>&1; then
  # Load project AGENTS.md alongside CLAUDE.md natively.
  echo "claude project instructions"
  claude plugin enable cc-plugin-agents-md@builtin --scope user
  claude plugin configure cc-plugin-agents-md@builtin --values-stdin <<<'{"instructionFiles":"claude-md-and-agents-md"}'

  echo "claude marketplaces"
  marketplaces="$(claude plugin marketplace list 2>/dev/null || true)"
  add_marketplace() {
    local name="$1" source="$2"
    if grep -Eq "(^|[[:space:]])${name}([[:space:]]|$)" <<<"$marketplaces"; then
      echo "  marketplace $name ok"
    else
      claude plugin marketplace add "$source"
      echo "  added marketplace $name"
    fi
  }
  add_marketplace "claude-plugins-official" "anthropics/claude-plugins-official"
  add_marketplace "litestar" "litestar-org/litestar-skills"
  add_marketplace "elastic-agent-skills" "elastic/agent-skills"
  add_marketplace "crit" "tomasz-tomczyk/crit"

  # Remove deprecated marketplaces superseded by this repo.
  for legacy in kchernyshev-dotfiles apple-notes-mcp; do
    if grep -q "$legacy" <<<"$marketplaces"; then
      claude plugin marketplace remove "$legacy"
      echo "  removed legacy marketplace $legacy"
    fi
  done

  echo "claude plugins"
  installed="$(claude plugin list 2>/dev/null || true)"
  for plugin in \
    code-simplifier@claude-plugins-official \
    claude-md-management@claude-plugins-official \
    feature-dev@claude-plugins-official \
    frontend-design@claude-plugins-official \
    atlassian@claude-plugins-official \
    elastic-elasticsearch@elastic-agent-skills \
    elastic-kibana@elastic-agent-skills \
    elastic-observability@elastic-agent-skills \
    crit@crit; do
    if grep -qF "$plugin" <<<"$installed"; then
      echo "  $plugin ok"
    else
      claude plugin install "$plugin"
      echo "  installed $plugin"
    fi
  done
fi

# --- 4. MCP servers -----------------------------------------------------------

echo "mcp servers"
# Dart/Flutter MCP (needs Dart >= 3.9); Codex requires --force-roots-fallback.
if command -v dart >/dev/null 2>&1; then
  if command -v claude >/dev/null 2>&1; then
    claude mcp list 2>/dev/null | grep -q '^dart:' && echo "  claude: dart ok" \
      || { claude mcp add --scope user --transport stdio dart -- dart mcp-server; echo "  claude: added dart"; }
  fi
  if command -v codex >/dev/null 2>&1; then
    codex mcp list 2>/dev/null | grep -q 'dart' && echo "  codex: dart ok" \
      || { codex mcp add dart -- dart mcp-server --force-roots-fallback; echo "  codex: added dart"; }
  fi
fi

# FreeCAD MCP (requires local FreeCAD.app and manual FreeCAD addon install; see README).
if [ -d /Applications/FreeCAD.app ] && command -v uvx >/dev/null 2>&1; then
  add_mcp freecad uvx freecad-mcp
fi

# --- 5. permissions & destructive guards --------------------------------------

# Claude Code: disable AI attribution & auto plan-review, merge read-only allowlist, wire Bash guard hook.
if command -v claude >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
  echo "claude permissions & hooks"
  SETTINGS="$HOME/.claude/settings.json"
  [ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
  tmp="$(mktemp)"
  jq --slurpfile rules "$REPO/permissions/claude-allow.json" --arg hookCmd "$REPO/permissions/check_destructive.sh" '
    .attribution = {commit: "", pr: "", sessionUrl: false} |
    .awaySummaryEnabled = false |
    .env.CRIT_PLAN_REVIEW = "off" |
    .permissions.allow = ((.permissions.allow // []) + ($rules[0] - (.permissions.allow // []))) |
    .permissions.defaultMode //= "auto" |
    .hooks.PreToolUse = [{matcher: "Bash", hooks: [{type: "command", command: $hookCmd}]}]
  ' "$SETTINGS" > "$tmp"
  mv "$tmp" "$SETTINGS"
fi

# OpenCode: link destructive-command guard plugin.
if [ -d "$HOME/.config/opencode" ]; then
  mkdir -p "$HOME/.config/opencode/plugins"
  link "$REPO/plugins/check-destructive.js" "$HOME/.config/opencode/plugins/check-destructive.js"
fi

# Codex: additive execpolicy rules (never touches default.rules) + auto_review approvals.
if command -v codex >/dev/null 2>&1; then
  echo "codex execpolicy & approvals"
  mkdir -p "$HOME/.codex/rules"
  link "$REPO/permissions/codex.rules" "$HOME/.codex/rules/agentic-tools.rules"
  codex execpolicy check --rules "$REPO/permissions/codex.rules" -- gh pr view 1 >/dev/null 2>&1 \
    && echo "  execpolicy ok" || echo "  warning: codex execpolicy check failed" >&2

  # Top-level TOML keys must precede any [table] header, so new keys are prepended.
  CODEX_CFG="$HOME/.codex/config.toml"
  touch "$CODEX_CFG"
  set_toml_top() {
    local key="$1" val="$2" tmp
    tmp="$(mktemp)"
    if grep -qE "^[[:space:]]*${key}[[:space:]]*=" "$CODEX_CFG"; then
      sed "s|^[[:space:]]*${key}[[:space:]]*=.*|${key} = \"${val}\"|" "$CODEX_CFG" > "$tmp"
    else
      { printf '%s = "%s"\n' "$key" "$val"; cat "$CODEX_CFG"; } > "$tmp"
    fi
    mv "$tmp" "$CODEX_CFG"
  }
  set_toml_top approvals_reviewer auto_review
  grep -qE '^[[:space:]]*approval_policy[[:space:]]*=' "$CODEX_CFG" || set_toml_top approval_policy on-request

  tmp="$(mktemp)"
  awk '
    /^[[:space:]]*\[/ {
      in_tui = /^[[:space:]]*\[tui\][[:space:]]*(#.*)?$/
      if (in_tui) {
        print
        print "auto_recap = false"
        found_tui = 1
        next
      }
    }
    in_tui && /^[[:space:]]*auto_recap[[:space:]]*=/ { next }
    { print }
    END { if (!found_tui) print "\n[tui]\nauto_recap = false" }
  ' "$CODEX_CFG" > "$tmp"
  mv "$tmp" "$CODEX_CFG"
fi

# --- 6. Pi packages & extensions ----------------------------------------------

if command -v pi >/dev/null 2>&1; then
  echo "pi packages & extensions"
  installed="$(pi list 2>/dev/null || true)"
  for pkg in \
    "npm:pi-web-access" \
    "npm:pi-mcp-adapter" \
    "npm:pi-subagents" \
    "npm:@juicesharp/rpiv-ask-user-question" \
    "npm:pi-youtrack" \
    "npm:@maheidem/pi-slack"; do
    grep -qF "$pkg" <<<"$installed" && echo "  $pkg ok" || { pi install "$pkg"; echo "  installed $pkg"; }
  done

  mkdir -p "$HOME/.pi/agent/extensions"
  link "$REPO/extensions/check-destructive.ts" "$HOME/.pi/agent/extensions/check-destructive.ts"

  # Disable telemetry, collapse thinking blocks, and drop Slack's 6 app-dev skills (keep messaging + search).
  PI_SETTINGS="$HOME/.pi/agent/settings.json"
  if [ -f "$PI_SETTINGS" ] && command -v jq >/dev/null 2>&1; then
    tmp="$(mktemp)"
    jq '
      .enableInstallTelemetry = false |
      .hideThinkingBlock = true |
      .packages = ((.packages // []) | map(
        if (type == "string") and test("^npm:@maheidem/pi-slack(@|$)") then
          {source: ., skills: ["skills/slack-messaging", "skills/slack-search"]}
        elif (type == "object") and ((.source // "") | test("^npm:@maheidem/pi-slack(@|$)")) then
          .skills = ["skills/slack-messaging", "skills/slack-search"]
        else . end
      ))
    ' "$PI_SETTINGS" > "$tmp"
    mv "$tmp" "$PI_SETTINGS"
  fi

  # Keep pi-web-access headless (do not open the curator browser tab unless explicitly configured).
  PI_WEB_SEARCH="$HOME/.pi/agent/web-search.json"
  if command -v jq >/dev/null 2>&1 && [ "$(jq -r '.workflow // "unset"' "$PI_WEB_SEARCH" 2>/dev/null || echo unset)" = "unset" ]; then
    tmp="$(mktemp)"
    jq '.workflow = "none"' "$PI_WEB_SEARCH" > "$tmp" 2>/dev/null || echo '{"workflow":"none"}' > "$tmp"
    mv "$tmp" "$PI_WEB_SEARCH"
  fi
fi

# --- 7. Crit integrations -----------------------------------------------------
# Install Codex first so shared skills land in ~/.agents/skills (Pi reads them there,
# avoiding duplicate copies in ~/.pi/agent/skills). OpenCode installs its own commands.
(cd "$HOME" && crit install codex-plugin && crit install opencode)
echo "done — all detected harnesses are wired."
