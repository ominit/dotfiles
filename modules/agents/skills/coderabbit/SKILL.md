---
name: coderabbit
description: Use when CodeRabbit is or will be reviewing a PR.
---

# CodeRabbit

## Comments

- Check every CodeRabbit comment and decide whether it is a real issue. Fix the real ones.
- Don't reply to a comment you fixed. CodeRabbit resolves it on its next review.
- If a comment you clearly fixed is still open after a few reviews, resolve it yourself without replying.
- If you reject an inline comment because it is a false positive or something we don't want, reply once saying why. Don't resolve it.
- Ignore outside-diff comments you reject. Don't reply to them.

## Rate limit

- CodeRabbit allows one review per hour across the whole repo. Every open PR shares that limit.
- When it is rate limited, the top-level CodeRabbit comment says "Next included review available in N minutes". Read the wait from there.
- It doesn't review on its own after the limit resets. Post `@coderabbitai review` on the PR yourself once the wait is over.
- Batch your fixes into one push so a review doesn't run on half-finished work.
- When you are watching several PRs, finish one before starting the next. A PR is finished when every check passes and CodeRabbit approves.

## Labels and merging

- Only add the `coderabbit` label when told to.
- Only queue a PR for automerge when told to, and only after every check passes and CodeRabbit approves.
