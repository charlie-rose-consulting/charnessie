---
name: check-it
description: Checks finished work on a website, script or small app before it is called done. Looks at what changed, runs the checks that exist, compares the result with the plan, and reports what passed, what failed and what was not checked. Use when someone says "check it", "check my work", "is it done", "does it work", "test this" or "review what you built", and before saying a build is finished or publishing it. To check whether one risky command is safe to run, use a safety check instead.
---

# Check it

Find out whether the work does what it should, and say so honestly. Checking
changes nothing in the project. Fixes come after, and only the ones the user
approves.

## 1. See what changed

- With git (a tool that records changes), run `git status --short`, then look
  at the changes themselves, including new files and commits made since the
  work began. Without git, use this session and the files' dates, and say that
  you may have missed something.
- Read `PLAN.md`, or the plan the user names. If there is none, use their
  request, or ask what the work was meant to do.
- Note any change nobody asked for: extra files, deleted content, new
  packages, edited settings.

## 2. Run the checks that exist

- Look in the README and project files for tests, a build command (it turns
  the source into the finished site or app) and other checks. Read what a
  command does before you run it. Ask first if it would install something,
  contact a live service, send messages, or change real data.
- Open the page or run the script yourself. Make sure it is this project's
  page and not another one at the same address. Try the main thing a user
  would do, then one thing that should fail, such as an empty form. If a form
  reaches real people, ask before you send a test.
- If you can't open a browser, say so. Reading the code is not the same as
  seeing the page work. Give the user the exact clicks to try.
- Stop anything you started, such as a preview server.

## 3. Compare with "Done when"

Go through every item in the plan's list. Mark each one passed, failed or not
checked, with what you saw. Don't edit the list to make an item pass. An item
that can only be tested after publishing is "not checked: after publishing",
not a failure, and doesn't stop the work from being ready to publish.

## 4. Look for the serious problems

- **Exposed secrets.** Passwords, keys or private files in the code, in git
  (`git ls-files` lists what it holds), or in the folder that gets published.
  A file git ignores can still be published. Report the file and line, never
  the value, and don't open a file you know holds secrets. If one was already
  published or pushed, deleting it doesn't make it safe. The user has to
  replace it with the service that issued it.
- **Broken links and forms.** Links to missing pages, missing images, and
  forms that go nowhere or say "sent" when nothing was sent.
- **No plan for errors.** What the user sees when a file is missing, the
  internet is down or the input is wrong.
- **Changes nobody asked for**, from step 1.

## 5. Report

Lead with the answer in one sentence: ready, not ready, or can't tell yet.
Any failed "done when" item or exposed secret means not ready.

```
Result: <ready / not ready / can't tell yet, and why>
Passed: <check, and what you did to test it>
Failed: <what went wrong, where, and what it means for the user>
Not checked: <what, and why>
Not asked for: <changes outside the request, or "none">
```

- List a check as passed only if you ran it in this session, after the last
  change. Reading the code is not running it: put those items under "Not
  checked" and add "looks right in the code". Anything else you didn't run goes
  there too. Never leave that line out; write "nothing" if it is truly empty.
- Put the most serious failure first. Leave out style opinions.
- "No tests exist" goes under "Not checked". It is not a pass.

## 6. Fix what they choose

1. Suggest a fix for each failure and ask which ones to do. Don't change a
   test or remove a check to get a pass.
2. After fixing, run the failed checks again, and any others the fix could
   have affected. Then report again.
3. If the same mistake keeps coming back and `/charnessie:learn` is installed,
   offer to save a rule.
4. When it is ready, tick off the passed items in `PLAN.md` if the user agrees.
   Offer `/charnessie-builder:ship-it` if this is meant to go live, or
   `/charnessie:handoff` if it is installed and they are stopping here.
