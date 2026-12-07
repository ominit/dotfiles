---
name: linear
description: Use whenever Linear, the issue tracker, is mentioned.
---

# Linear

This workflow is still a work in progress. If something isn't covered here, or you have any suggestions, tell the user.

## Privacy

- Linear is private and GitHub is public. Information only goes from GitHub to Linear.
- Never put an issue ID, a Linear link, or anything from Linear in a commit message, branch name, PR, or code. Commit messages describe the change like any other commit.
- Ignore the issue's suggested git branch name. It always contains the issue ID.

## Statuses

- Move an issue to In Progress as soon as you start work on it. It stays there while you stop to ask the user something.
- Move it to In Review only when you believe it is fixed and could be marked Done right now. Do it after you update the summary comment, just before you report back.
- When the change goes out, attach it to the issue as a link: the commit when the user has you push to main, or the PR when you open one. Update the summary's status line too. A push to main moves the issue to Done. A PR keeps it in In Review until it merges, then it goes to Done.

## Description and comments

- Never edit an issue's description after it is created. It belongs to whoever wrote it.
- The summary comment starts with `## Summary`. Find it by that heading, and create it if it is missing. Edit it in place so it always describes the total change, ending with a status line: not committed, committed locally and not pushed, or a link to the commit or PR. For a visual change, add before and after screenshots.
- Don't post any comment other than the summary.
- When your work leaves part of the problem for a follow-up issue, link the two and name the follow-up in the summary.

## Footer

Linear shows every comment as written by the user, so end each description and comment you write with a footer that says who wrote it:

```
---

T3 Code thread: <thread ID>
<model name> (<model ID>), <reasoning effort>, <harness> <version>
```

In T3 Code, the thread ID is in `$T3CODE_THREAD_ID`. When you edit a comment another thread or model worked on, add your own two lines below theirs, after a blank line. Never replace theirs. If your lines are already there, leave them.

## Creating issues

- Only create issues when the user tells you to. Search for duplicates first.
- Put new issues in Triage. Set one label from the `repo` group and one from the `type` group, an estimate, and a priority. Don't put it in a cycle.
- Write the description for the user, then put anything only an agent needs in a collapsed Agent notes section at the end, followed by the footer.
- Right after creating it, post a summary comment that says only "Not started." with no footer, so the summary stays the first comment.
