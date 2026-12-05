---
name: coderabbit
description: Use when CodeRabbit is or will be reviewing a PR.
---

# CodeRabbit

## Comments

- Check every CodeRabbit comment and decide whether it is a real issue. Fix the real ones.
- Don't reply to a comment you fixed. CodeRabbit resolves it when it reviews a commit that has the fix, but it often misses some. If the thread is still open after that review, resolve it yourself. Before that review, leave it.
- If you reject an inline comment because it is a false positive or something we don't want, reply once saying why. Leave the thread for CodeRabbit to resolve, unless its answer says it won't.
- Ignore outside-diff comments you reject. Don't reply to them.

## Approval

- CodeRabbit has approved when its latest review is `APPROVED`. The "CodeRabbit" status check passing doesn't count.
- Never post `@coderabbitai approve`, even when its "Automatic approval withheld" message suggests it.

## Rate limit

- CodeRabbit allows one review per hour across the whole repo. Every open PR shares that limit.
- When it is rate limited, the top-level CodeRabbit comment says "Next included review available in N minutes". N counts from that comment's last edit, not from now. Don't work it out from the last review.
- Push your fixes when they are ready, all in one push. A push after the reset gets a review on its own. A push during the limit never does.
- If your last push landed during the limit, post `@coderabbitai review` once the wait is over and every check passes. Schedule that post before you end your turn (`schedule_task` in T3 Code), and skip it if a review has already started.
- When several of your PRs are waiting on CodeRabbit, get one approved before you push to or request a review on the next, so the hourly review doesn't swap between them.

## Watching

- In T3 Code, call `watch_pull_request` in the same turn you add the `coderabbit` label or hear that CodeRabbit is reviewing. Keep watching until the PR is finished, meaning every check passes and CodeRabbit approves.

## Labels and merging

- Only add the `coderabbit` label when told to.
- Only queue a PR for automerge when told to, and only once it is finished.
