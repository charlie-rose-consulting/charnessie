---
name: plan-it
description: Turns an idea for a website, script or small app into a one-page plan before any code is written, with what will be built, what is left out, small steps in order, and a "done when" list. Use when someone says "plan it", "plan this", "I have an idea for", "I want to build", "help me build a website", "can you make a page for" or "where do I start with this app", or asks you to make any new website, page, form or app, even if they only say "make it" and never mention a plan. Use it before writing the first file. Skip it for a quick fix.
---

# Plan it

Turn an idea into a one-page plan the user can read in two minutes. Write no
code until they approve it. If the job is one small edit, say it doesn't need
a plan and offer to do it.

## Look first

1. Look at the current folder: file names, the README, `CLAUDE.md` and any
   project files. Don't open files that hold passwords or keys.
2. If the folder is the home folder, Downloads, or full of unrelated files,
   say so and ask which folder the project should live in.
3. If `PLAN.md` exists, read it. Say in two lines what it covers and how far
   along it looks. Ask whether to carry on with it, update it, replace it, or
   save the new plan under another name.
4. Tell the user what you found that matters: what is already built, what you
   can reuse, and what could break.

## Ask a few questions

Ask one question at a time, five at most. Skip any the user or the files have
already answered. Offer an example answer. If they aren't sure, suggest the
simplest choice and mark it in the plan as your assumption.

1. **Who is it for, and what should they be able to do?** If the idea is
   vague ("an app for my shop"), ask for one real moment: "Tell me about the
   last time you wished you had this. What happened?"
2. **What is the smallest version you would use?** Everything else can wait.
3. **What must not change?** Pages, files, designs or tools to leave alone.
4. **Where will people use it?** Only on this computer, on an existing
   website, or somewhere new.
5. **How will you know it works?** Ask what they would click or run to test it.

If the idea involves payments, logins, or customers' personal details, say
that these are the parts most likely to go wrong. Suggest an established
service for them. If a tool the user already has could do the whole job, say
so before planning a build.

## Write the plan

Keep it to one page, about 50 lines. Use the user's words. Explain any
technical word the first time it appears.

```markdown
# Plan: <name>

Date: <YYYY-MM-DD>

## What we're building
<two or three sentences: who it is for and what they can do>

## What's already here
- <file, page or tool we will reuse, or "Nothing yet">

## Not in this version
- <thing left out>

## Steps
1. <small step that ends with something you can see or run>

## Done when
- [ ] <check anyone can do, with the result to expect>

## Later
- <publishing, if this will go online, or "Nothing">

## Assumptions and open questions
- <item, or "None">
```

- **Steps:** three to seven. Put the riskiest or least certain one early.
- **Done when:** three to seven checks, each able to fail. Good: "Sending the
  form with no email shows a message and sends nothing." Bad: "The form works
  well." Include one check for what happens when something goes wrong. List
  only what can be checked before anything is published.
- **Later:** publishing is not one of the steps or "done when" checks. Put it
  here as its own job, done with `/charnessie-builder:ship-it` once the work
  passes its checks.

## Get a yes, then save

1. Show the whole plan and where it will be saved. Ask what to change.
2. Save `PLAN.md` only after they approve it. Never overwrite a plan that is
   already there unless they said yes to replacing that file.
3. Ask whether to start on step 1. Approving the plan is not a yes to
   publishing, buying or signing up for anything in it.
4. While building, do one step at a time. If the user asks for something that
   isn't in the plan, offer to add it or keep it for later.
5. When the steps are done, use `/charnessie-builder:check-it`. If they stop
   part way and `/charnessie:handoff` is installed, offer it.

Never put passwords, keys or customer details in the plan.
