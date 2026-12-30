<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo.svg" alt="Charnessie" width="420">
  </picture>
</h1>

Charnessie™ is a free starter setup for Claude Code. I built it for small
business owners and solo builders who want Claude Code to know their business,
remember corrections, and stay away from the riskiest mistakes. Installing it
takes a few minutes.

I'm Charlie Rose. I run Charlie Rose Consulting and help small teams start
using Claude well. If you came here from charlieroseconsulting.com/start,
this is the setup I point people to first.

## What you get

Five skills and one safety hook.

| Skill | Run it as | What it does |
|---|---|---|
| Start here | `/charnessie:start-here` | Helps you pick or make a folder, asks you seven short questions about you, your business, your tone and your rules, then writes a `CLAUDE.md` in your project folder. Claude Code reads that file at the start of every session. |
| Handoff | `/charnessie:handoff` | At the end of a session, saves a short `HANDOFF.md` with what got done, what is open, and the next steps. Next time, say "pick up where we left off". |
| Learn | `/charnessie:learn` | When Claude gets something wrong, this turns your correction into a dated rule in `CLAUDE.md` so the fix carries over to later sessions. |
| Plain English | `/charnessie:plain-english` | Rewrites text to drop the usual AI giveaways: buzzwords, filler openers, forced contrasts, slogan endings. |
| Safe check | `/charnessie:safe-check` | Before anything that deletes, sends, publishes, deploys or spends, lists exactly what it will touch and whether it can be undone, then waits for your yes. |

You don't always need to type the command. Claude also picks a skill up from
plain requests such as "set me up", "wrap up for today", "remember this",
"make this sound human" or "is this safe?".

**The guard hook** runs before Claude reads, edits or runs anything. It
blocks two things:

- Opening or changing secret files: `.env` files (but `.env.example` is
  fine), SSH keys and anything in `.ssh/`, `.aws/credentials`, and `.netrc`.
- Shell commands that are clearly destructive: `rm -rf` on `/`, your home
  folder or the current folder; a force push to `main` or `master`;
  formatting or overwriting a disk; and a few others listed at the top of
  `hooks/guard.sh`.

On Windows it applies the same rules to Windows paths such as
`C:\Users\you\.ssh` and to PowerShell commands such as `Get-Content`,
`Remove-Item -Recurse` and `Format-Volume`.

The guard is narrow on purpose. It catches the worst cases and leaves
everything else to Claude Code's normal permission prompts. It can miss a
command written in an unusual way, such as a file name stored in a variable
or a list of files piped into a delete. It is a safety net and does not
replace reading what Claude asks to do.

## Your data

Charnessie collects nothing and sends nothing to Charlie Rose Consulting. It has
no usage tracking and no account. If data sharing is ever added, it will be
off until you choose to turn it on. Claude Code itself is made by Anthropic
and has its own privacy settings.

## Install

You need Claude Code installed and signed in. On Windows you also need Git
for Windows; see the note below before you start.

1. Open Claude Code in the folder you want to work in. If you don't have one
   yet, start anywhere; the setup in step 3 offers to make one for you.
2. Add the marketplace, then install the plugin:

   ```
   /plugin marketplace add charlie-rose-consulting/charnessie
   /plugin install charnessie@charnessie
   ```

3. Restart Claude Code (or run `/reload-plugins`), then run
   `/charnessie:start-here` and answer the questions.

When it finishes you'll have a `CLAUDE.md` in the folder you chose. Open it
and edit anything that isn't right. It's a plain text file.

Your answers apply only in that folder, so open Claude Code there when you
want to use them. If the setup made a new folder for you, start a new session
in it. The skills and the guard work in every folder.

### If you installed it as Charness

This plugin was called Charness before version 0.3.0. Uninstall the old one
first, then follow the install steps above. This command removes the old
marketplace and uninstalls the plugin that came from it:

```
/plugin marketplace remove charness
```

Files already in your folders stay where they are. If your `CLAUDE.md`
mentions `/charness:` commands, change them to `/charnessie:`.

### On Windows

Install [Git for Windows](https://git-scm.com/downloads/win) first, with its
default options, then start a new Claude Code session. The guard is a Bash
script, and Git for Windows includes the Bash program that runs it.

Without it, a current version of Claude Code can't run the guard, so it
refuses to read, edit or run anything while Charnessie is installed. The error
says "Git Bash wasn't found". Install Git for Windows and start a new session
to fix it. If you already have Git and still see the error, set
`CLAUDE_CODE_GIT_BASH_PATH` to the location of `bash.exe`, as described in the
[Claude Code setup guide](https://code.claude.com/docs/en/setup).

The Windows rules are tested with sample Windows commands on a Mac. They have
not yet been tested on a Windows computer. If something is blocked that
shouldn't be, or gets through when it shouldn't, please open an issue.

## Remove it

```
/plugin uninstall charnessie@charnessie
/plugin marketplace remove charnessie
```

Uninstalling removes the skills and the guard hook. Files the skills wrote
in your folders (`CLAUDE.md`, `HANDOFF.md`) stay where they are; delete them
yourself if you don't want them.

## Optional: Charnessie for builders

Skip this unless you use Claude Code to build websites, scripts or small apps.
Charnessie is complete without it.

This is a separate add-on with three more skills:

| Skill | Run it as | What it does |
|---|---|---|
| Plan it | `/charnessie-builder:plan-it` | Asks a few questions, then writes a one-page `PLAN.md` before any code: what to build, what to leave out, the steps, and how you'll know it's done. |
| Check it | `/charnessie-builder:check-it` | Looks at what changed, runs the checks that exist, and tells you what passed, what failed and what wasn't checked. |
| Ship it | `/charnessie-builder:ship-it` | Shows what will go live, where, and how to undo it. Publishes after your yes, then opens the live address to confirm it works. |

Once you have added the marketplace from the install steps above, run:

```
/plugin install charnessie-builder@charnessie
```

Then restart Claude Code or run `/reload-plugins`. The add-on has no hook and
collects nothing. It works without the main plugin, but the guard hook comes
only with the main one, so I suggest using both. To remove just the add-on, run
`/plugin uninstall charnessie-builder@charnessie`.

This is an early version (0.1.0). It was tested in live Claude Code sessions on
a Mac, on small text-only practice sites. It has not been tested on Windows, in
the Claude desktop app, with a real web host, or on a site with images or many
files. Before you say yes to publishing, check that the Undo line names a saved
copy or an earlier version.

## Check it yourself

The repository includes two scripts you can run from its folder:

- `bash scripts/check.sh` checks that the JSON files parse, every skill has a
  name and description, the hook script is executable, and nothing in the
  repository looks like a secret or a stray email address.
- `bash tests/test-guard.sh` sends sample tool calls to the guard and checks
  that it blocks and allows the right ones.

On Windows, run them in Git Bash.

The guard uses `jq` or `python3` to read Claude Code's input if either is
installed and working, and falls back to plain text matching if neither is.

## Questions and team setups

Questions or problems: open an issue on this repository, or email me at
charlie@charlieroseconsulting.com.

I also set up teams on a managed platform with shared context and access
controls. Details are at
[charlieroseconsulting.com/start](https://charlieroseconsulting.com/start).

## Not an Anthropic product

Charnessie is an independent project. It is not made, endorsed or sponsored by
Anthropic. Claude and Claude Code are Anthropic's names, used here only to say
what Charnessie works with.

## License

MIT. Copyright 2026 Charlie Rose Consulting. See [LICENSE](LICENSE).

The Charnessie name and logo belong to Charlie Rose and are not covered by the MIT license.
