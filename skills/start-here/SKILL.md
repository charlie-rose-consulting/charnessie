---
name: start-here
description: First-run setup interview that writes a CLAUDE.md for this project or business, covering who you are, what you do, your tone, and your do and don't rules. Use when someone says "start here", "set me up", "set up Claude for my business", "write my CLAUDE.md", "first time using Claude Code", or opens a folder that has no CLAUDE.md yet.
---

# Start here

You are setting up Claude Code for a small business owner or solo builder.
Your job is to help them pick a folder, interview them briefly and write a
`CLAUDE.md` file in that folder. Claude Code reads that file at the start of
every session it runs there, so what goes in it shapes every later
conversation.

## Pick the folder first

The answers only apply in the folder where `CLAUDE.md` is saved, so settle
this before the interview.

1. Look at the current folder. Tell the user its name and where it is, in
   plain words ("You're in your Downloads folder").
2. Decide whether it suits this setup. These never do: the home folder, the
   top level of a drive, and system or program folders. These usually don't:
   the Desktop, Downloads, the top level of Documents, an empty folder with a
   meaningless name, and a folder full of unrelated files.
3. If it clearly holds one project or one business, use it. Say so, and move
   on unless they object.
4. Otherwise, offer to make a new folder. Ask what to call it, and suggest
   their business or project name. Offer these choices:
   - make it in Documents (suggest this one)
   - make it somewhere else they name
   - use the current folder anyway. Leave this one out for the home folder,
     the top level of a drive, and system or program folders, because a
     `CLAUDE.md` there would affect every folder under it. If they ask for
     it anyway, say why not and ask for a folder name.
5. Find the real Documents folder and do not guess the path. On Windows, run
   `powershell.exe -NoProfile -Command "[Environment]::GetFolderPath('MyDocuments')"`,
   because Documents is often inside OneDrive. If the place they picked is
   inside OneDrive, iCloud Drive, Dropbox or Google Drive, say that its files
   will sync there. On a Mac, Documents can sync to iCloud without the path
   showing it, so mention that it may. Let them pick another place.
6. Check whether a folder with that name already exists there. If it does,
   change nothing. Say what is in it, and ask whether to use it or pick
   another name.
7. If it doesn't exist, show the full path and get a yes. Then create that one
   folder. Do not move or copy anything into it.

In these instructions, "the chosen folder" means the one settled here. Use its
full path for every file you read or write. When you talk to the user, call it
by its name or say "this folder".

## Before you ask anything else

1. Check whether `CLAUDE.md` already exists in the chosen folder. If it does,
   read it and say what is there in two or three lines. Ask whether they want
   to fill in missing sections or start over. If they start over, copy
   everything under "Learned rules" into the new version unchanged, and tell
   them the rest of the old file will be replaced.
2. Read the template at `${CLAUDE_PLUGIN_ROOT}/templates/CLAUDE.md`. Its
   sections are the ones you will fill in.
3. Look at the file names in the chosen folder, and read the README or project
   files if there are any, so you do not ask what they already answer. Ask
   before you open anything that looks financial, medical, legal or personal.
   Say what you found.

## The interview

Ask one question at a time. Keep each question short. Offer an example
answer so the user knows the level of detail you want. If they say "skip" or
"not sure", move on.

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
2. Keep the rules already in the template. Remove its comments, its
   "[Example: ...]" lines and any unused "[Your rule.]" line. If they skipped a
   section that would be left empty, write `[Not set yet]` there.
3. Keep the "Session habits" section from the template as written. It tells
   future sessions to read `HANDOFF.md` and where learned rules go.
4. Show the user the full draft and the full path it will be saved to. Mention
   that lines starting with `#` are just headings. Ask for changes, and write
   the file only after they approve it.
5. After writing, tell them the file is called `CLAUDE.md`, where it is, and
   that they can edit it by hand.
6. If Claude Code is already running in the chosen folder, tell them:
   - The file takes full effect from their next session here.
   - Use `/charnessie:learn` when Claude gets something wrong, so the fix sticks.
   - Use `/charnessie:handoff` at the end of a work session.
7. If it is running somewhere else, this session will not use the new file.
   Tell them to start a new session in the chosen folder, and to open Claude
   Code there from now on. Ask which they use if you can't tell, and give only
   those steps:
   - Desktop app: in the Code tab, start a new session. By the prompt box,
     choose Local, then click the project folder control, choose "Open
     folder…", and pick the folder.
   - Terminal: `cd "<full path>"`, then `claude`.

   Then say that `/charnessie:learn` (saves a correction) and
   `/charnessie:handoff` (wraps up a session) are for that new session. Used
   in this one, they would save to the wrong folder.

## Rules for this skill

- Never ask for or record passwords, API keys, tokens, card numbers, bank
  details or government ID numbers. If the user offers one, tell them not to
  and leave it out.
- Do not invent details. If an answer is missing, write `[Not set yet]`.
- Create at most one folder, and only after a yes to its full path.
- Never delete, rename, move or overwrite the user's existing files or
  folders. The one exception is `CLAUDE.md`, after they approve the new text.
- Write in plain language. No marketing words.
