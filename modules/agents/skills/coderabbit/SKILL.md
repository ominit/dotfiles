---
name: coderabbit
description: Use whenever CodeRabbit is mentioned, before you act on it, including adding the `coderabbit` label.
---

# CodeRabbit

This skill applies only to a PR that has the `coderabbit` label, or that you are adding it to. On any other PR, do nothing from it.

## Comments

- Check every CodeRabbit comment and decide whether it is a real issue. Fix the real ones.
- Don't reply to a comment you fixed. CodeRabbit usually resolves it soon after the push, but it often misses some. Resolve the ones it missed yourself, but only after it posts a full review of a commit that has the fix. Its replies in threads and its "Automatic approval withheld" note aren't reviews.
- If you reject an inline comment because it is a false positive or something we don't want, reply once saying why. Leave the thread open until CodeRabbit answers. If its answer accepts the reason and the thread is still open, resolve it. If it posts its next full review without answering, resolve the thread yourself.
- Ignore outside-diff comments you reject. Don't reply to them.

## Approval

- CodeRabbit has approved when its latest review is `APPROVED`. The "CodeRabbit" status check passing doesn't count.
- Never post `@coderabbitai approve`, even when its "Automatic approval withheld" message suggests it.

## Rate limit

- CodeRabbit allows one review per hour across the whole repo. Every open PR shares that limit.
- The hour starts at the last review trigger on any PR in the repo, including ones other threads made: a push, a label, or `@coderabbitai review`. It doesn't start when that review finished. CodeRabbit's "Next included review available in N minutes" note can show up late, so don't wait for it.
- Push your fixes when they are ready, all in one push. A push after the reset gets a review on its own. A push during the limit never does.
- If your last push landed during the limit, post `@coderabbitai review` once the wait is over and every check passes. Schedule that post before you end your turn (`schedule_task` in T3 Code), and skip it if a review has already started.
- When several of your PRs are waiting on CodeRabbit, get one approved before you push to or request a review on the next, so the hourly review doesn't swap between them.

## Watching

- In T3 Code, call `watch_pull_request` in the same turn you add the `coderabbit` label or hear that CodeRabbit is reviewing. Keep watching until the PR is finished, meaning every check passes and CodeRabbit approves.

## Labels and merging

- Only add the `coderabbit` label when told to.
- Only queue a PR for automerge when told to, and only once it is finished.
