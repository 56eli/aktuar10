---
name: aktuar-resume
description: Run the next of three refuting rounds on a paper made by /aktuar - find the round from the PR, try to prove the paper wrong, fix what falls, and in round 3 finish it.
disable-model-invocation: true
---

# /aktuar-resume <PR>

One session, one round. You start fresh: you did not write this paper, and that is your value. First prove it wrong, then
fix it. The rounds run in **Opus** sessions; if you are another model, say so and stop.

## 1. Which round

Clone the PR's branch into a new folder of your own (on br1 `/srv/cl1/<repo>-runde` as cl1, `~/work/<repo>-runde` in
Orca, deleted at the end). Then:

```sh
gh pr view <PR> --json state,isDraft,headRefName,statusCheckRollup
ls pruefung/befund*.md; grep -oE '^\| *(Runde )?[1-3] *\|' README.md   # reports; finished rounds in the history table
```

| Found | Do |
|---|---|
| PR merged or closed | say so, start no round; on br1 remove this paper's clones, sources and library if nothing in them is unpushed |
| paper incomplete, normal review unanswered, or CI not green, and no round yet | finish that by `/aktuar` sections 4 to 6, then stop: the next `/aktuar-resume` is round 1, because you now wrote part of it |
| `befund<N>.md` without row N | round N was interrupted: go to step 3 with that report |
| rows 1 to N, N below 3 | round N+1 |
| no row, no report | round 1 |
| row 3 | all rounds are done: do what is missing in step 4, start no fourth round |

Say in one line which round this is. If someone else pushes to the branch while you work, stop and say so.

## 2. Refute

Read the question in `STATUS.md`, the paper and the code. Not yet: earlier reports, the history table's text, PR comments, or
any memory about this paper. Setup: `STATUS.md`, else the last section of the `/aktuar` skill.

Recompute, do not just read. Use new seeds and small blocks, write to a temporary folder, change nothing in the repository.
Main focus; anything else you find counts too:

- **Round 1, numbers and code.** Every number on page 1 and in the tables against its CSV, and the CSV against its script.
  Measures that are not what the text calls them. Empty and thin pools, NA, silent skips. Break five key lines in `R/`, one
  at a time: does a test fail each time?
- **Round 2, method.** Theorems used outside their assumptions, above all after the recommendation changed. Knowledge of
  the future in the back-test or the worlds. Worlds that follow the very model the method fits. The simplest alternative,
  missing or handicapped. An assumption that moves the result but is not named.
- **Round 3, page 1.** Read it as the person who asked: is each part answered, can they act on it with their own data?
  Then, for each sentence: was exactly this recommendation simulated, does the back-test contradict it, does it survive
  without the ten most influential claims or portfolios, does it hide a hypothesis of the plan that failed?

Write `pruefung/befund<N>.md`. Per finding: severity (WRONG, TOO STRONG, MISSING, MINOR), file:line, what the paper says,
what you measured, the command and its output. Without a reproduction: UNVERIFIED. At the end: what you checked and found
correct, and what you did not check. **Commit and push it before you fix anything**; afterwards it stays as it is.

## 3. Fix

Now read the earlier reports. A finding that undoes an earlier fix is settled by a computation, not by the newer opinion.

Fix what is wrong or too strong, by the rules of `/aktuar` sections 4 and 5: changed plans are noted, changed code means new
results, every fixed bug gets a test that fails on the old code. Take the PDF from CI. MINOR findings that change nothing
for the reader go under open points.

Last commit of the round: row `| <N> | what was added | what turned out wrong or too strong |` in the README's history
table, and `STATUS.md` with the next step. The row marks the round as finished, so it comes only when tests and PDF are
green in CI.

## 4. End

**Rounds 1 and 2:** reply short enough for a phone: round N of 3, what fell, whether an answer on page 1 changed, and the
line for the next session: `/aktuar-resume <PR>`.

**Round 3 finishes the paper:**

1. If this round changed an answer on page 1, page 1 and the README say which one and that it is **not yet stable**.
2. Have the final state reviewed like any PR (`/aktuar` section 6), because nobody else checks the fixes of round 3. Fix
   what is wrong.
3. Go through the list in `/aktuar` section 7, set `STATUS.md` to finished and the PR to ready (`gh pr ready <PR>`).
4. Reply as `/aktuar` section 7 says. The person who started this merges.
