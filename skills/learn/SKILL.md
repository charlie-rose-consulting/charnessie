---
name: learn
description: Turns a correction into a lasting rule saved in CLAUDE.md, so Claude does not repeat the mistake in later sessions. Use when someone says "learn this", "remember this", "don't do that again", "always do X", "never do Y", "make this a rule", or corrects the same thing twice.
---

# Learn

When the user corrects you, the correction only lasts for this session unless
it is written down. This skill writes it into `CLAUDE.md`, which Claude Code
reads at the start of every session.

## Steps

1. Work out the rule from the correction. If the user did not state it
   directly, take it from the last few messages. Ask one short question if
   it is still unclear.
2. Write the rule as one or two plain sentences that a future session can
   follow without context:
   - Say what to do or not do, and when it applies.
   - Add the reason in a few words if the user gave one.
   - Use concrete names (file, folder, tool, customer type) over vague ones.
   - Good: "Quote prices with tax included. Customers complained about
     surprise totals."
   - Bad: "Be careful with prices."
3. Find where it goes:
   - Open `CLAUDE.md` in the current folder. If there is none, offer to run
     `/charnessie:start-here` first, or create a minimal `CLAUDE.md` holding
     only a `## Learned rules` section.
   - If an existing rule covers the same thing, update that rule instead of
     adding a near-duplicate.
   - If a new rule contradicts an existing one, show both and ask which to
     keep.
4. Show the user the exact line you will add or change, and the section it
   goes in. Write it after they agree.
5. Append new rules under `## Learned rules`, each as a bullet that starts
   with the date in YYYY-MM-DD form.
6. If the section grows past about 30 rules, suggest a cleanup pass to merge
   or drop old ones. A long CLAUDE.md is harder to follow.

## Rules for this skill

- One correction makes one rule. Do not invent extra rules.
- Never put passwords, keys, tokens or account numbers in a rule.
- Only edit the `## Learned rules` section unless the user asks for more.
