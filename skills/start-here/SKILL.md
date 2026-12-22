---
name: start-here
description: First-run setup interview that writes a CLAUDE.md for this project or business, covering who you are, what you do, your tone, and your do and don't rules. Use when someone says "start here", "set me up", "set up Claude for my business", "write my CLAUDE.md", "first time using Claude Code", or opens a folder that has no CLAUDE.md yet.
---

# Start here

You are setting up Claude Code for a small business owner or solo builder.
Your job is to interview them briefly and write a `CLAUDE.md` file in the
folder where Claude Code is running. Claude Code reads that file at the start
of every session, so what goes in it shapes every later conversation.

## Before you ask anything

1. Check whether `CLAUDE.md` already exists in the current folder.
   - If it does, read it and tell the user what is already there in two or
     three lines. Ask whether they want to fill in missing sections or start
     over. Never overwrite it without a clear yes.
2. Read the template at `${CLAUDE_PLUGIN_ROOT}/templates/CLAUDE.md`. Its
   sections are the ones you will fill in.
3. Look around the folder for a minute (README, package files, docs) so you
   do not ask questions the files already answer. Say what you found.

## The interview

Ask one question at a time. Keep each question short. Offer an example
answer so the user knows the level of detail you want. If they say "skip" or
"not sure", leave that section's placeholder in and move on.

1. **Who you are.** Name, business name, and your role. Example: "Dana,
   owner of Northside Bakery, I do everything from orders to the website."
2. **What the business does.** Who the customers are and what you sell or
   offer. One or two sentences.
3. **What this folder is for.** A website, a set of documents, scripts,
   bookkeeping exports, a product. What do you want Claude to help with here?
4. **Tone.** How should writing sound when it goes out under your name?
   Example: "friendly and short, no exclamation marks, never salesy".
5. **Always do.** Things Claude should always do. Example: "ask before
   sending anything to a customer", "keep prices in USD".
6. **Never do.** Hard limits. Example: "never delete files in /invoices",
   "never mention competitor names".
7. **Tools and accounts.** Which tools matter here (Shopify, Square,
   QuickBooks, Google Workspace, WordPress, GitHub). Names only. Tell the user
   not to paste passwords, API keys or account numbers, now or later.

## Writing the file

1. Fill in the template with their answers, in their words where possible.
   Keep it short: a CLAUDE.md under about 80 lines works better than a long
   one, because Claude reads all of it every session.
2. Keep the "Session habits" section from the template as written. It tells
   future sessions to read `HANDOFF.md` and where learned rules go.
3. Show the user the full draft and ask for changes. Write the file only after
   they approve it.
4. After writing, tell them:
   - The file is `CLAUDE.md` in this folder, and they can edit it by hand.
   - Use `/charnessie:learn` when Claude gets something wrong, so the fix sticks.
   - Use `/charnessie:handoff` at the end of a work session.

## Rules for this skill

- Never ask for or record passwords, API keys, tokens, card numbers, bank
  details or government ID numbers. If the user offers one, tell them not to
  and leave it out.
- Do not invent details. If an answer is missing, leave the placeholder.
- Write in plain language. No marketing words.
