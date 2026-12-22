#!/usr/bin/env bash
# Charnessie guard: a PreToolUse hook for Claude Code.
#
# Claude Code runs this script before each Bash, PowerShell, Read, Edit,
# MultiEdit, Write and Grep tool call and sends the call as JSON on stdin. The
# script blocks two kinds of call:
#
#   1. Opening or changing obvious secret files: .env files (but not
#      .env.example and similar), SSH private keys and anything under .ssh/,
#      .aws/credentials, and .netrc.
#   2. Shell commands that are clearly destructive: recursive rm on /, your
#      home folder, the current folder, or a top-level system folder; a force
#      push to main or master; formatting or overwriting a disk; recursive
#      chmod or chown on /; and the classic fork bomb.
#
# It is deliberately narrow. It does not try to catch every risky command,
# and anything it does not recognise goes through Claude Code's normal
# permission flow.
#
# Windows: the same two rules cover Windows paths (backslashes, drive letters,
# any letter case) and PowerShell commands (Get-Content, Remove-Item, their
# aliases, Format-Volume and so on), including powershell -Command and cmd /c.
# This is a bash script, so it needs Git Bash, which comes with Git for
# Windows. Without it Claude Code hands the hook command to PowerShell, which
# cannot run it, and Claude Code then blocks every call the hook covers rather
# than letting it through unchecked. Do not add "onFailure": "continue" to
# hooks.json, which would turn that into no protection at all.
#
# Exit codes, per the Claude Code hooks documentation:
#   0  no objection; the normal permission flow continues
#   2  block the tool call; the message on stderr is shown to Claude
# Any other code counts as a failed hook, so this script never uses one.
#
# JSON parsing uses jq, then python3, then a plain-text fallback: the first
# one that can actually read the input. Set CHARNESSIE_JSON_PARSER=jq|python|raw
# to force one (the tests do). Works with the bash 3.2 that ships with macOS.

set -u

input="$(cat)"

# Windows sets OS=Windows_NT for every program, Git Bash included.
windows=0
if [ "${OS:-}" = "Windows_NT" ]; then windows=1; fi

# Control characters used as markers while splitting text.
RS_MARK="$(printf '\036')"
US_MARK="$(printf '\037')"

# get_field SCOPE KEY: print a string field. SCOPE is "top" for top-level
# fields (tool_name, cwd) or "input" for fields inside tool_input. Carriage
# returns are dropped because jq.exe on Windows ends its lines with CRLF.
get_field() {
  scope="$1"
  key="$2"
  case "$parser" in
    jq)
      if [ "$scope" = "top" ]; then
        printf '%s' "$input" | jq -r --arg k "$key" '(.[$k] // empty) | strings' 2>/dev/null | tr -d '\r'
      else
        printf '%s' "$input" | jq -r --arg k "$key" '(.tool_input[$k] // empty) | strings' 2>/dev/null | tr -d '\r'
      fi
      ;;
    python)
      # Bytes in and out, because Windows Python defaults to a legacy encoding.
      printf '%s' "$input" | python3 -I -c '
import json, sys
scope, key = sys.argv[1], sys.argv[2]
try:
    data = json.loads(sys.stdin.buffer.read().decode("utf-8", "replace"))
except Exception:
    sys.exit(0)
if scope == "input":
    data = data.get("tool_input") or {}
value = data.get(key)
if isinstance(value, str):
    sys.stdout.buffer.write(value.encode("utf-8", "replace"))
' "$scope" "$key" 2>/dev/null | tr -d '\r'
      ;;
    *)
      # Plain-text fallback: find the "key": "value" pair and undo the common
      # JSON escapes. Double backslashes are set aside first so that the \n in
      # C:\\new is not mistaken for a line break.
      printf '%s' "$input" | tr '\n' ' ' |
        sed -nE 's/.*"'"$key"'"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*/\1/p' |
        sed -e 's/\\\\/'"$RS_MARK"'/g' -e 's/\\"/"/g' -e 's/\\n/'"$US_MARK"'/g' \
          -e 's/\\[rt]/ /g' -e 's/\\\//\//g' |
        tr "$RS_MARK$US_MARK" '\\\n'
      ;;
  esac
}

block() {
  printf 'Blocked by the Charnessie guard: %s\n' "$1" >&2
  printf 'If this is really what you want, run it yourself in a terminal.\n' >&2
  exit 2
}

# strip_quotes WORD: set w to WORD without its single and double quotes. It
# sets a variable instead of printing because subshells are slow on Windows.
strip_quotes() {
  w="$1"
  w="${w//\"/}"
  w="${w//\'/}"
}

# is_secret_path PATH: succeed when PATH looks like a secret file.
is_secret_path() {
  p="$1"
  p="${p#@}"          # curl -d @file
  p="${p#<}"          # <file redirect written without a space
  base="${p##*/}"
  case "$base" in
    .env.example|.env.sample|.env.template|.env.dist|.env.defaults) return 1 ;;
    .env|.env.*) return 0 ;;
    id_rsa|id_dsa|id_ecdsa|id_ed25519|id_ecdsa_sk|id_ed25519_sk) return 0 ;;
    .netrc|_netrc) return 0 ;;
  esac
  case "$p" in
    .ssh|.ssh/*|*/.ssh|*/.ssh/*) return 0 ;;
    .aws/credentials|*/.aws/credentials) return 0 ;;
  esac
  return 1
}

# to_slashes PATH: set n to PATH with forward slashes and no doubled ones.
to_slashes() {
  n="${1//\\//}"
  while :; do
    case "$n" in
      *//*) n="${n//\/\///}" ;;
      *) break ;;
    esac
  done
}

# ignore_case COMMAND...: run a check with "case" ignoring letter case.
ignore_case() {
  if shopt -q nocasematch; then
    "$@"
    return
  fi
  shopt -s nocasematch
  "$@"
  ignore_case_result=$?
  shopt -u nocasematch
  return "$ignore_case_result"
}

# is_secret_windows_path PATH: is_secret_path for a path that may use
# backslashes. Windows file names ignore case, so this does too.
is_secret_windows_path() {
  to_slashes "$1"
  ignore_case is_secret_path "$n"
}

# is_dangerous_target PATH: succeed when recursive deletion of PATH would be
# catastrophic.
is_dangerous_target() {
  t="$1"
  # Drop one trailing slash so "~/" and "~" compare the same ("/" stays "/").
  if [ "$t" != "/" ]; then
    t="${t%/}"
  fi
  case "$t" in
    '/'|'/*'|'~'|'~/*'|'$HOME'|'$HOME/*'|'${HOME}'|'${HOME}/*'|'.'|'./*'|'..'|'*') return 0 ;;
    '/etc'|'/usr'|'/bin'|'/sbin'|'/var'|'/opt'|'/System'|'/Library'|'/Applications'|'/Users'|'/home'|'/root') return 0 ;;
  esac
  return 1
}

# normalize_target PATH: set n to PATH with forward slashes and without any
# trailing slash, "/*", "/*.*" or "/.", so C:\, C:/ and C:\* all become "C:".
normalize_target() {
  to_slashes "$1"
  while :; do
    case "$n" in
      ?*/) n="${n%/}" ;;
      */'*'|*/'*.*'|*/.) n="${n%/*}" ;;
      *) break ;;
    esac
  done
}

# is_windows_target PATH: succeed for a drive root, a Windows home folder or a
# top-level Windows system folder, also as Git Bash spells them (/c/Users/x).
is_windows_target() { ignore_case match_windows_target "$1"; }
match_windows_target() {
  normalize_target "$1"
  case "$n" in
    /[a-z]/*) n="${n:1:1}:${n:2}" ;;
    /[a-z]) if [ "$windows" = 1 ]; then n="${n:1:1}:"; fi ;;
    '$env:systemdrive/'*) n="c:${n:16}" ;;
  esac
  case "$n" in
    [a-z]:|[a-z]:'*') return 0 ;;
    [a-z]:/users/*/*) return 1 ;;
    [a-z]:/users|[a-z]:/users/*) return 0 ;;
    [a-z]:/windows|[a-z]:/windows/system32|[a-z]:/programdata) return 0 ;;
    [a-z]:/'program files'|[a-z]:/'program files (x86)') return 0 ;;
    # Unquoted parentheses split a Bash command, leaving the first half.
    [a-z]:/'program files ') return 0 ;;
    '$userprofile'|'${userprofile}'|'%userprofile%'|'%homedrive%%homepath%') return 0 ;;
    '$env:userprofile'|'${env:userprofile}'|'$env:homedrive$env:homepath') return 0 ;;
    '$env:systemdrive'|'$env:systemroot'|'$env:windir'|'$env:programfiles') return 0 ;;
    '%systemdrive%'|'%systemroot%'|'%windir%'|'%programfiles%') return 0 ;;
  esac
  return 1
}

# is_powershell_target PATH: everything PowerShell or cmd could be told to
# delete that would be catastrophic. Called with nocasematch on.
is_powershell_target() {
  strip_quotes "$1"
  [ -n "$w" ] || return 1
  if is_dangerous_target "$w" || is_windows_target "$w"; then return 0; fi
  normalize_target "$w"
  case "$n" in
    ''|/|.|..|'*'|'*.*'|'~'|'$home'|'${home}'|'$pwd'|'${pwd}'|'$pwd.path'|'%cd%') return 0 ;;
    /*) is_windows_target "c:$n"; return ;;    # \Users means C:\Users
  esac
  return 1
}

# is_reader COMMAND: succeed for commands that print or send a file's contents.
is_reader() {
  case "$1" in
    cat|less|more|head|tail|bat|nl|strings|xxd|od|hexdump|base64|grep|egrep|fgrep|rg|awk|sed|source|.|curl|scp|rsync|nc|open) return 0 ;;
  esac
  return 1
}

# is_powershell_reader COMMAND: the same for PowerShell and cmd.
is_powershell_reader() {
  case "$1" in
    get-content|gc|type|select-string|sls|findstr|format-hex|fhx|import-csv|ipcsv) return 0 ;;
    invoke-webrequest|iwr|wget|invoke-restmethod|irm|start-bitstransfer|invoke-item|ii|notepad) return 0 ;;
  esac
  is_reader "$1"
}

# takes_pattern COMMAND: succeed for commands whose first plain argument is a
# search pattern, where a backslash is regex and not a path separator.
takes_pattern() {
  case "$1" in
    grep|egrep|fgrep|rg|awk|sed|findstr|select-string|sls) return 0 ;;
  esac
  return 1
}

# File tools (Read, Edit, Write, Grep) carry the path in file_path or path.
check_secret_file_tool() {
  for key in file_path path; do
    value="$(get_field input "$key")"
    [ -n "$value" ] || continue
    secret=0
    if is_secret_path "$value"; then
      secret=1
    else
      windows_path="$windows"
      case "$value" in
        [A-Za-z]:*) windows_path=1 ;;
        /*) ;;
        *\\*) windows_path=1 ;;
      esac
      if [ "$windows_path" = 1 ] && is_secret_windows_path "$value"; then secret=1; fi
    fi
    if [ "$secret" = 1 ]; then
      block "$value looks like a secret file (keys, passwords or tokens). Claude should not open or change it. Edit it yourself if you need to."
    fi
  done
}

# join_quoted WORDS...: fill the joined array with WORDS, putting back together
# quoted text that was split at spaces ("C:\Users\Jane Doe"), without quotes.
join_quoted() {
  joined=()
  open=""
  buf=""
  for raw in "$@"; do
    if [ -n "$open" ]; then buf="$buf $raw"; else buf="$raw"; fi
    rest="$raw"
    while :; do
      if [ -n "$open" ]; then
        case "$rest" in
          *"$open"*) rest="${rest#*"$open"}"; open="" ;;
          *) break ;;
        esac
      else
        case "$rest" in
          *[\"\']*)
            lead="${rest%%[\"\']*}"
            open="${rest:${#lead}:1}"
            rest="${rest:$((${#lead} + 1))}"
            ;;
          *) break ;;
        esac
      fi
    done
    if [ -z "$open" ]; then
      strip_quotes "$buf"
      joined[${#joined[@]}]="$w"
    fi
  done
  if [ -n "$open" ]; then
    strip_quotes "$buf"
    joined[${#joined[@]}]="$w"
  fi
}

# is_bash_windows_secret COMMAND WORD: succeed when WORD, an argument of a Bash
# command, is a Windows path to a secret file. A backslash in Bash is usually
# an escape or part of a regex, so it only counts as a separator after a drive
# letter, or on Windows for commands that do not take a search pattern.
is_bash_windows_secret() {
  c="${2#[@<]}"
  case "$c" in
    [A-Za-z]:*) ;;
    *\\*) if [ "$windows" = 0 ] || takes_pattern "$1"; then return 1; fi ;;
    *) if [ "$windows" = 0 ]; then return 1; fi ;;
  esac
  is_secret_windows_path "$c"
}

# check_disk_tool COMMAND ARGS...: block the Windows disk-wiping commands.
check_disk_tool() {
  disk_cmd="$1"
  shift
  case "$disk_cmd" in
    [Dd][Ii][Ss][Kk][Pp][Aa][Rr][Tt]) block "diskpart can erase a disk." ;;
    [Ff][Oo][Rr][Mm][Aa][Tt]|[Ff][Oo][Rr][Mm][Aa][Tt].[Cc][Oo][Mm])
      for raw in "$@"; do
        strip_quotes "$raw"
        case "$w" in
          [A-Za-z]:|[A-Za-z]:/|[A-Za-z]:\\) block "format $w formats a disk." ;;
        esac
      done
      ;;
  esac
}

# check_segment WORDS...: inspect one simple command.
check_segment() {
  # Skip leading VAR=value assignments and wrappers like sudo.
  while [ "$#" -gt 0 ]; do
    case "$1" in
      sudo|command|exec|nohup|time|env) shift ;;
      [A-Za-z_]*=*) shift ;;
      *) break ;;
    esac
  done
  [ "$#" -gt 0 ] || return 0

  strip_quotes "$1"
  cmd="${w##*/}"
  cmd="${cmd%.exe}"
  shift

  # Secret files read or sent by a command, or fed in with "<".
  prev=""
  for raw in "$@"; do
    strip_quotes "$raw"
    tok="$w"
    candidate="$tok"
    case "$tok" in
      --*=*|-*=*) candidate="${tok#*=}" ;;
    esac
    if is_secret_path "$candidate"; then
      case "$tok" in
        '<'*) block "reading $candidate, which looks like a secret file." ;;
      esac
      if [ "$prev" = "<" ] || is_reader "$cmd"; then
        block "$cmd on $candidate, which looks like a secret file. Claude should not read or send it."
      fi
    fi
    prev="$tok"
  done

  # The same check for Windows paths, which may be quoted and hold spaces.
  joined=()
  if [ "$#" -gt 0 ]; then join_quoted "$@"; fi
  if [ "${#joined[@]}" -gt 0 ]; then
    prev=""
    for tok in "${joined[@]}"; do
      candidate="$tok"
      case "$tok" in
        --*=*|-*=*) candidate="${tok#*=}" ;;
      esac
      if is_bash_windows_secret "$cmd" "$candidate"; then
        case "$tok" in
          '<'*) block "reading $candidate, which looks like a secret file." ;;
        esac
        if [ "$prev" = "<" ] || is_reader "$cmd"; then
          block "$cmd on $candidate, which looks like a secret file. Claude should not read or send it."
        fi
      fi
      prev="$tok"
    done
  fi

  case "$cmd" in
    rm)
      recursive=0
      targets=""
      for raw in "$@"; do
        strip_quotes "$raw"
        tok="$w"
        case "$tok" in
          --recursive) recursive=1 ;;
          --*) ;;
          -*[rR]*) recursive=1 ;;
          -*) ;;
          *) if is_dangerous_target "$tok"; then targets="$targets $tok"; fi ;;
        esac
      done
      if [ "${#joined[@]}" -gt 0 ]; then
        for tok in "${joined[@]}"; do
          case "$tok" in
            -*) ;;
            *) if is_windows_target "$tok"; then targets="$targets $tok"; fi ;;
          esac
        done
      fi
      if [ "$recursive" = 1 ] && [ -n "$targets" ]; then
        block "recursive rm on${targets}. That would delete far more than one project."
      fi
      ;;
    git)
      # Find the "push" subcommand, skipping global options like -C <dir>.
      saw_push=0
      force=0
      protected=0
      positional=0
      skip_next=0
      for raw in "$@"; do
        strip_quotes "$raw"
        tok="$w"
        if [ "$saw_push" = 0 ]; then
          if [ "$skip_next" = 1 ]; then skip_next=0; continue; fi
          case "$tok" in
            -C|-c|--git-dir|--work-tree) skip_next=1 ;;
            push) saw_push=1 ;;
            -*) ;;
            *) return 0 ;;   # some other git subcommand
          esac
          continue
        fi
        case "$tok" in
          --force|--force-with-lease|--force-with-lease=*|--force-if-includes) force=1 ;;
          --*) ;;
          -*f*) force=1 ;;
          -*) ;;
          *)
            positional=$((positional + 1))
            case "$tok" in +*) force=1 ;; esac
            case "$tok" in
              main|master|+main|+master|*:main|*:master|refs/heads/main|refs/heads/master|*:refs/heads/main|*:refs/heads/master) protected=1 ;;
            esac
            ;;
        esac
      done
      if [ "$saw_push" = 1 ] && [ "$force" = 1 ]; then
        if [ "$protected" = 0 ] && [ "$positional" -le 1 ]; then
          # No branch named, so git pushes the current branch. Check it.
          cwd="$(get_field top cwd)"
          [ -n "$cwd" ] || cwd="."
          branch="$(git -C "$cwd" symbolic-ref --short HEAD 2>/dev/null || true)"
          case "$branch" in main|master) protected=1 ;; esac
        fi
        if [ "$protected" = 1 ]; then
          block "force push to main or master. That can erase other people's work on the shared branch."
        fi
      fi
      ;;
    mkfs|mkfs.*|newfs|newfs_*)
      block "$cmd formats a disk."
      ;;
    diskutil)
      for raw in "$@"; do
        strip_quotes "$raw"
        tok="$w"
        case "$tok" in
          erase*|zeroDisk|randomDisk|secureErase|partitionDisk) block "diskutil $tok erases a disk." ;;
        esac
      done
      ;;
    dd)
      for raw in "$@"; do
        strip_quotes "$raw"
        tok="$w"
        case "$tok" in
          of=/dev/null|of=/dev/zero|of=/dev/stdout|of=/dev/stderr) ;;
          of=/dev/*) block "dd writing straight to a disk device ($tok)." ;;
        esac
      done
      ;;
    chmod|chown|chgrp)
      recursive=0
      root=0
      for raw in "$@"; do
        strip_quotes "$raw"
        tok="$w"
        case "$tok" in
          --recursive|-*R*) recursive=1 ;;
          '/'|'/*'|'~'|'~/'|'$HOME'|'${HOME}') root=1 ;;
        esac
      done
      if [ "$recursive" = 1 ] && [ "$root" = 1 ]; then
        block "recursive $cmd on / or your home folder."
      fi
      ;;
    *)
      check_disk_tool "$cmd" "$@"
      ;;
  esac
  return 0
}

check_bash_command() {
  command_text="$(get_field input command)"
  [ -n "$command_text" ] || return 0

  # Fork bomb, in its usual spelling.
  squashed="$(printf '%s' "$command_text" | tr -d '[:space:]')"
  case "$squashed" in
    *':(){:|:&};:'*) block "this is a fork bomb." ;;
  esac

  # Shell redirection straight onto a disk device.
  if printf '%s' "$command_text" | grep -Eq '>[[:space:]]*/dev/(disk|rdisk|sd|nvme|hd)[a-z0-9]*'; then
    block "writing straight to a disk device."
  fi

  # Split into simple commands on ; & | newlines, $( ) and backticks, then
  # check each one on its own. set -f stops the shell expanding * while it
  # splits words.
  segments="$(printf '%s\n' "$command_text" | awk '{ gsub(/\$\(|[()`;&|]/, "\n"); print }')"
  while IFS= read -r segment; do
    [ -n "$segment" ] || continue
    set -f
    read -r -a words <<< "$segment"
    set +f
    [ "${#words[@]}" -gt 0 ] || continue
    check_segment "${words[@]}"
  done <<< "$segments"

  # A PowerShell or cmd command started from Bash. Undo Bash's escapes first;
  # \" becomes "", which is how PowerShell writes a quote inside quotes.
  case "$command_text" in
    *[Pp][Oo][Ww][Ee][Rr][Ss][Hh][Ee][Ll][Ll]*|*[Pp][Ww][Ss][Hh]*|*[Cc][Mm][Dd]*)
      text="${command_text//\\\\/$RS_MARK}"
      text="${text//\\\"/\"\"}"
      text="${text//\\\$/\$}"
      text="${text//$RS_MARK/\\}"
      shopt -s nocasematch
      check_powershell_text "$text" 1
      shopt -u nocasematch
      ;;
  esac
}

# split_powershell: read PowerShell on stdin and print one word per line, with
# quotes removed, a "," line for each comma, and an RS_MARK line between
# commands. It follows quotes, backtick escapes, comments, here-strings and
# $( ) inside double quotes.
split_powershell() {
  awk -v mark="$RS_MARK" '
    function put(s) { tok = tok s; has = 1; comma = 0 }
    function flush() { if (tok != "") print tok; tok = ""; has = 0 }
    function brk() { flush(); print mark; comma = 0 }
    {
      line = $0
      if (here != "") {
        if (substr(line, 1, 2) != here) { put(" "); next }
        line = substr(line, 3)
        here = ""
      }
      len = length(line)
      joinline = 0
      i = 1
      while (i <= len) {
        c = substr(line, i, 1)
        d = substr(line, i + 1, 1)
        if (q == "\047") {
          if (c != "\047") put(c)
          else if (d == "\047") { put(c); i++ }
          else q = ""
          i++
        } else if (c == "$" && d == "(") {
          if (q != "") { sp++; depth[sp] = 0; q = "" } else if (sp > 0) depth[sp]++
          brk()
          i += 2
        } else if (c == "`") {
          if (i == len) joinline = 1
          else put(d)
          i += 2
        } else if (q == "\"") {
          if (c != "\"") put(c)
          else if (d == "\"") { put(c); i++ }
          else q = ""
          i++
        } else if (c == "@" && (d == "\047" || d == "\"") && i + 1 == len) {
          here = d "@"
          i += 2
        } else if (c == "\047" || c == "\"") {
          q = c
          has = 1
          i++
        } else if (c == "$" && d == "{" && (j = index(substr(line, i), "}")) > 0) {
          put(substr(line, i, j))
          i += j
        } else if (c == "(") {
          if (sp > 0) depth[sp]++
          brk()
          i++
        } else if (c == ")") {
          brk()
          if (sp > 0) { if (depth[sp] == 0) { sp--; q = "\"" } else depth[sp]-- }
          i++
        } else if (c ~ /[;|&{}]/) {
          brk()
          i++
        } else if (c == ",") {
          flush()
          print ","
          comma = 1
          i++
        } else if (c ~ /[ \t]/) {
          flush()
          i++
        } else if (c == "#" && !has) {
          break
        } else {
          put(c)
          i++
        }
      }
      if (q != "" || here != "") put(" ")
      else if (joinline || comma) flush()
      else brk()
    }
    END { flush() }
  '
}

# check_powershell_text TEXT LAUNCHERS_ONLY: split TEXT into commands and check
# each. With LAUNCHERS_ONLY=1, TEXT is a Bash command and only the PowerShell
# or cmd commands started from it are checked. Called with nocasematch on.
check_powershell_text() {
  local launchers_only="$2" line
  local -a seg
  seg=()
  while IFS= read -r line; do
    if [ "$line" != "$RS_MARK" ]; then
      seg[${#seg[@]}]="$line"
      continue
    fi
    if [ "${#seg[@]}" -gt 0 ]; then check_powershell_segment "$launchers_only" "${seg[@]}"; fi
    seg=()
  done <<< "$(printf '%s\n' "$1" | split_powershell)"
  if [ "${#seg[@]}" -gt 0 ]; then check_powershell_segment "$launchers_only" "${seg[@]}"; fi
}

# check_nested ARGS...: check what follows cmd /c or powershell -Command. One
# quoted argument is a whole command line; several are already one command.
check_nested() {
  case "$#" in
    0) ;;
    1) check_powershell_text "$1" 0 ;;
    *) check_powershell_segment 0 "$@" ;;
  esac
}

# check_powershell_secrets COMMAND ARGS...: block reading or sending a secret
# file, leaving out arguments that are search patterns.
check_powershell_secrets() {
  local reader="$1" find_pattern=0 skip_next=0 was_pattern=0 param="" arg value
  shift
  if takes_pattern "$reader"; then
    find_pattern=1
    for arg in "$@"; do
      case "$arg" in -patt*|-e) find_pattern=0 ;; esac
    done
  fi
  for arg in "$@"; do
    if [ "$arg" = "," ]; then
      skip_next="$was_pattern"     # -Pattern "a","b"
      continue
    fi
    if [ "$skip_next" = 1 ]; then
      skip_next=0
      was_pattern=1
      continue
    fi
    was_pattern=0
    value="$arg"
    case "$arg" in
      -patt*:?*) continue ;;
      -*:?*) value="${arg#*:}" ;;
      -*=*) value="${arg#*=}" ;;
      -*)
        param="$arg"
        if takes_pattern "$reader"; then
          case "$arg" in -patt*|-e) skip_next=1 ;; esac
        fi
        continue
        ;;
      /*) if [ "$reader" = "findstr" ]; then continue; fi ;;
    esac
    if [ "$find_pattern" = 1 ] && [ "$value" = "$arg" ]; then
      case "$param" in
        -path|-lit*|-inc*|-exc*|-enc*|-con*|-g|--glob|-t|--type) ;;
        *)
          case "$arg" in
            *[!0-9]*) find_pattern=0; was_pattern=1; param=""; continue ;;
          esac
          ;;
      esac
    fi
    param=""
    if is_secret_windows_path "$value"; then
      block "$reader on $value, which looks like a secret file. Claude should not read or send it."
    fi
  done
}

# check_powershell_segment LAUNCHERS_ONLY WORDS...: inspect one PowerShell or
# cmd command. Called with nocasematch on.
check_powershell_segment() {
  local launchers_only="$1" name arg value recursive skip_next targets
  shift

  # Skip "return" and assignments: $x = ..., [string]$x = ..., $x=...
  while [ "$#" -gt 0 ]; do
    case "$1" in
      ''|return|sudo|=|,) shift; continue ;;
      \$*|\[*)
        case "${2:-}" in
          =|+=) shift 2; continue ;;
        esac
        case "$1" in
          \$*=*)
            value="${1#*=}"
            shift
            set -- "$value" "$@"
            continue
            ;;
        esac
        ;;
    esac
    break
  done
  [ "$#" -gt 0 ] || return 0

  to_slashes "$1"
  name="${n##*/}"
  name="${name%.[Ee][Xx][Ee]}"
  shift

  case "$name" in
    cmd)
      while [ "$#" -gt 0 ]; do
        case "$1" in
          /c|/k|//c|//k) shift; check_nested "$@"; return 0 ;;
        esac
        shift
      done
      return 0
      ;;
    powershell|pwsh)
      case "${1:-}" in
        -*) ;;
        *) check_nested "$@"; return 0 ;;
      esac
      while [ "$#" -gt 0 ]; do
        case "$1" in
          -conf*) ;;
          -c*) shift; check_nested "$@"; return 0 ;;
        esac
        shift
      done
      return 0
      ;;
  esac
  [ "$launchers_only" = 0 ] || return 0

  if is_powershell_reader "$name"; then
    check_powershell_secrets "$name" "$@"
    return 0
  fi

  case "$name" in
    remove-item|ri|rm|rmdir|rd|del|erase)
      recursive=0
      skip_next=0
      targets=""
      for arg in "$@"; do
        if [ "$skip_next" = 1 ]; then skip_next=0; continue; fi
        value=""
        case "$arg" in
          ,) ;;
          -r*:\$false) ;;
          -r*|-fr|/s|/s/*|/q/s*) recursive=1 ;;      # -Recurse, -rec, -r; cmd /s
          -i*:*|-e*:*|-fi*:*) ;;
          -i*|-e*|-fi*) skip_next=1 ;;               # -Include, -Exclude, -Filter
          -*:?*) value="${arg#*:}" ;;
          -*|/[a-z]) ;;
          *) value="$arg" ;;
        esac
        if [ -n "$value" ] && is_powershell_target "$value"; then targets="$targets $value"; fi
      done
      if [ "$recursive" = 1 ] && [ -n "$targets" ]; then
        block "recursive $name on${targets}. That would delete far more than one project."
      fi
      ;;
    format-volume|clear-disk)
      block "$name erases a disk."
      ;;
    git|mkfs|mkfs.*|newfs|newfs_*|diskutil|dd|chmod|chown|chgrp)
      # Same programs, same rules as in Bash. Their options are case-sensitive.
      shopt -u nocasematch
      case "$name" in [Gg][Ii][Tt]) name="git" ;; esac
      check_segment "$name" "$@"
      shopt -s nocasematch
      ;;
    *)
      check_disk_tool "$name" "$@"
      ;;
  esac
  return 0
}

check_powershell_command() {
  command_text="$(get_field input command)"
  [ -n "$command_text" ] || return 0
  shopt -s nocasematch
  check_powershell_text "$command_text" 0
  shopt -u nocasematch
}

# Use the first parser that can read the tool name. Being on PATH is not
# enough: Windows ships a python3 that only points to the Microsoft Store.
tool_name=""
case "${CHARNESSIE_JSON_PARSER:-auto}" in
  auto) candidates="jq python raw" ;;
  *) candidates="$CHARNESSIE_JSON_PARSER" ;;
esac
for parser in $candidates; do
  tool_name="$(get_field top tool_name)"
  if [ -n "$tool_name" ]; then break; fi
done

case "$tool_name" in
  Bash) check_bash_command ;;
  PowerShell) check_powershell_command ;;
  Read|Edit|MultiEdit|Write|Grep) check_secret_file_tool ;;
esac

exit 0
