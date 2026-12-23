---
name: ship-it
description: Publishes a website, script or small app safely. Confirms what goes live, where and under which account, checks that no secret or private file is included, says how to undo it, waits for a clear yes, then opens the live address to confirm it works. Use when someone says "ship it", "publish this", "put it online", "make it live", "launch the site", "deploy" or "push my changes live".
---

# Ship it

Put finished work online without surprises. Publishing waits for a clear yes,
given after the user has seen the summary in step 5. "Ship it" starts this
skill; it is not that yes.

## 1. Make sure it is ready

Unless `/charnessie-builder:check-it` has already run in this session and
nothing has changed since, call it now with the Skill tool, before you do
anything else here. Don't ask whether to run it, and don't swap it for a quick
look of your own. Then come back to this step with its result. If you can't run
it, say so and ask whether to go on without it before you show any summary.
If something failed, say what and recommend fixing it first. The user can
choose to publish with a known problem, but never with an exposed secret.

## 2. Work out how this project publishes

1. Look at the README, project files and git settings for the tool it already
   uses. Use that one. Don't switch tools or add a new one.
2. Find out what triggers publishing. On many projects, sending changes to the
   `main` branch (the primary copy) puts them live straight away, and sending
   any branch can make a public preview. Either one waits for the yes.
3. Find the live address, and which account and project the tool is signed in
   to. If you can't tell, ask. Don't guess.
4. If the project has never been published, suggest one simple option that
   suits it, with any cost, and ask. The user creates the account.
5. If the tool isn't signed in, stop and tell the user how to sign in
   themselves. Don't ask for a password, key or code.

## 3. Check exactly what will go out

- List the files that will be published, from the folder or branch the tool
  really uses. Include hidden files.
- Look for things that shouldn't be public: `.env` and key files, backups,
  database copies, customer lists, invoices, and working notes such as
  `PLAN.md`, `HANDOFF.md` and `CLAUDE.md`. Search the text files for
  passwords and keys with a search that lists file names only, and don't open
  a file that looks like it holds secrets. Name the file, but never show the
  value.
- If you find any, say how to keep them out, such as the tool's list of files
  to skip. Make that change if the user agrees, then list the files again.
- A secret stops the publish until it is out. If it is in git history or was
  ever online, the user must also replace it with the service that issued it.
- If code is going to a site such as GitHub, say whether that copy is public.
- If the project uses git, save the work on a branch (a separate copy of the
  changes). Add files by name, not all at once. Never force push, which can
  erase other work.

## 4. Save the version that is live now

Do this before you write the summary. It doesn't change the live site, so don't
ask first.

- **With git:** find the commit or release that is live now. That is the old
  one, not the one you are about to publish. Compare it with the live site to be
  sure. If you can't match it to a commit, save a copy as below.
- **Without git:** copy the live files to a new folder outside the one that gets
  published. Then compare the copy with the live files and confirm they match.
- **First publish:** say that nothing is live yet. A placeholder page counts as
  live, so save it.
- **If you can't read or copy the live site:** try before you say so. Then tell
  the user what you tried and that there is no way back to the old version. Ask
  whether to go on without one, and wait for the answer before step 5.

Show the result before you go on:

```
Live now: <what is live, or "nothing yet">
Way back: <the commit or release, or the full path of the copy and "matches";
          "none", and what you tried>
```

## 5. Show the summary and ask

```
Publishing: <what is new, and the number of files>
Where: <live address>
Account: <account and project name>
Who can see it: <everyone, or who>
Private files: <"none found", and what you looked for>
Known problems: <from check-it, or "none">
Undo: <how to go back, using the commit or copy from step 4, and what can't be
      undone>
Publish this now? (yes / no)
```

- The Undo line names the commit or copy from step 4. For a first publish, undo
  means taking it offline. Say that anything public may already have been copied.
- A vague answer is not a yes. One yes covers one publish of what you listed.
  If anything changes, show the summary again.
- Buying anything, changing a plan, or changing DNS (the settings that point a
  web address at a site) needs its own question. The user enters any payment
  details. For these and any other risky step, use `/charnessie:safe-check` if
  it is installed. It doesn't need to repeat the question above.

## 6. Publish and look

1. Publish with the project's own tool. If it fails, show the error in plain
   words and stop. Don't force it or try another route.
2. Open the live address. "Published successfully" from the tool is not proof.
   Confirm that the new change shows, the main pages and links work, and the
   private files you left out don't open. Ask before sending a live test form.
3. If the old version still shows, wait a minute and reload before you decide.
4. If the live site is broken, say so first. Offer the undo and do it once they
   say yes. An older version may not skip the private files, so check what it
   will send first, and look at the live address again afterwards.
5. If you can't open the address, say it is published but not confirmed, and
   give the user the address and what to look for.

## 7. Finish

Tell the user the live address, what you confirmed, what you didn't, and how to
undo it. If `/charnessie:handoff` is installed, offer to save that there. If
something went wrong that a rule would prevent, offer `/charnessie:learn`.
