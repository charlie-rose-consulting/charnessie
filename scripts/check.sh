#!/usr/bin/env bash
# Self-check for the Charnessie repository. Run from anywhere:
#   bash scripts/check.sh
# Exits 0 when every check passes and 1 when any check fails.

set -u

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root" || exit 1

failures=0
pass() { printf 'ok    %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; failures=$((failures + 1)); }

parse_json() {
  if command -v jq >/dev/null 2>&1; then
    jq empty "$1" >/dev/null 2>&1
  elif command -v python3 >/dev/null 2>&1; then
    python3 -I -m json.tool "$1" >/dev/null 2>&1
  else
    echo "Need jq or python3 to check JSON." >&2
    return 1
  fi
}

# 1. JSON files parse.
addon="plugins/charnessie-builder"
for f in .claude-plugin/plugin.json .claude-plugin/marketplace.json hooks/hooks.json \
  "$addon/.claude-plugin/plugin.json"; do
  if [ ! -f "$f" ]; then
    fail "$f is missing"
  elif parse_json "$f"; then
    pass "$f parses"
  else
    fail "$f is not valid JSON"
  fi
done

# 2. Every skill has name and description frontmatter, and the name matches
#    its folder.
skill_count=0
addon_skill_count=0
for skill in skills/*/SKILL.md "$addon"/skills/*/SKILL.md; do
  [ -f "$skill" ] || continue
  case "$skill" in
    "$addon"/*) addon_skill_count=$((addon_skill_count + 1)) ;;
    *) skill_count=$((skill_count + 1)) ;;
  esac
  dir="$(basename "$(dirname "$skill")")"
  # Frontmatter is the block between the first two "---" lines.
  front="$(awk 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 {print}' "$skill")"
  name="$(printf '%s\n' "$front" | sed -n 's/^name:[[:space:]]*//p' | head -n 1)"
  desc="$(printf '%s\n' "$front" | sed -n 's/^description:[[:space:]]*//p' | head -n 1)"
  if [ -z "$name" ]; then
    fail "$skill has no name in its frontmatter"
  elif [ "$name" != "$dir" ]; then
    fail "$skill name '$name' does not match folder '$dir'"
  elif [ -z "$desc" ]; then
    fail "$skill has no description in its frontmatter"
  else
    pass "$skill frontmatter"
  fi
done
if [ "$skill_count" -eq 0 ]; then
  fail "no skills found under skills/"
fi
if [ "$addon_skill_count" -eq 0 ]; then
  fail "no skills found under $addon/skills/"
fi

# 2b. The builder add-on is listed in the marketplace under its own name, and
#     holds only its manifest, its license and skills. It has no hooks,
#     scripts or dependencies.
if grep -q "\"source\": \"./$addon\"" .claude-plugin/marketplace.json &&
  grep -q '"name": "charnessie-builder"' .claude-plugin/marketplace.json &&
  grep -q '"name": "charnessie-builder"' "$addon/.claude-plugin/plugin.json"; then
  pass "$addon is listed in the marketplace"
else
  fail "$addon and its marketplace entry do not match"
fi
addon_extra="$(find "$addon" ! -type d \
  ! -path "$addon/.claude-plugin/plugin.json" \
  ! -path "$addon/LICENSE" \
  ! -path "$addon/skills/*/SKILL.md")"
if [ -n "$addon_extra" ]; then
  fail "unexpected files in $addon:"
  printf '%s\n' "$addon_extra"
elif grep -q -E '"(hooks|mcpServers|lspServers|commands|agents|dependencies|experimental)"' "$addon/.claude-plugin/plugin.json"; then
  fail "$addon/.claude-plugin/plugin.json declares more than skills"
else
  pass "$addon holds only skills"
fi

# 3. Hook scripts are executable and pass a bash syntax check.
for script in hooks/*.sh; do
  [ -f "$script" ] || continue
  if [ ! -x "$script" ]; then
    fail "$script is not executable (run: chmod +x $script)"
  elif ! bash -n "$script"; then
    fail "$script has a bash syntax error"
  elif LC_ALL=C grep -q "$(printf '\r')" "$script"; then
    fail "$script has Windows line endings, which bash cannot run"
  else
    pass "$script is executable"
  fi
done

# Files to scan: everything except .git (a folder, or a file in a worktree).
files="$(find . -type f -not -path './.git/*' -not -path './.git' | sort)"

# 4. No platform branding. The patterns are split so this file does not
#    match itself.
brand_pattern='(^|[^a-z0-9])h''q|indi''go'
brand_hits="$(printf '%s\n' "$files" | xargs grep -I -n -i -E "$brand_pattern" 2>/dev/null)"
if [ -n "$brand_hits" ]; then
  fail "branding words found:"
  printf '%s\n' "$brand_hits"
else
  pass "no branding words"
fi

# 5. No email address except the one allowed contact address, used once at
#    most across the repository.
allowed_email="charlie""@""charlieroseconsulting.com"
email_pattern='[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
all_emails="$(printf '%s\n' "$files" | xargs grep -I -o -h -E "$email_pattern" 2>/dev/null)"
other_emails="$(printf '%s\n' "$all_emails" | grep -v -x -F "$allowed_email" | grep -v '^$')"
allowed_count="$(printf '%s\n' "$all_emails" | grep -c -x -F "$allowed_email")"
if [ -n "$other_emails" ]; then
  fail "unexpected email addresses:"
  printf '%s\n' "$other_emails" | sort -u
elif [ "$allowed_count" -gt 1 ]; then
  fail "the contact address appears $allowed_count times (one at most)"
else
  pass "no unexpected email addresses"
fi

# 6. No secret-shaped strings: cloud keys, API tokens, private key blocks.
secret_pattern='AKIA[0-9A-Z]{16}|ASIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{20,}|(sk|pk|rk)_(live|test)_[A-Za-z0-9]{16,}|gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{22,}|xox[abprs]-[A-Za-z0-9-]{10,}|AIza[0-9A-Za-z_-]{35}|-----BEGIN [A-Z ]*PRIVATE KEY-----'
secret_hits="$(printf '%s\n' "$files" | xargs grep -I -n -E "$secret_pattern" 2>/dev/null)"
if [ -n "$secret_hits" ]; then
  fail "secret-shaped strings found:"
  printf '%s\n' "$secret_hits"
else
  pass "no secret-shaped strings"
fi

echo
if [ "$failures" -eq 0 ]; then
  echo "All checks passed."
  exit 0
fi
echo "$failures check(s) failed."
exit 1
