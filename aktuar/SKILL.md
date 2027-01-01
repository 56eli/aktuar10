---
name: aktuar
description: Turn an actuarial idea, or a linked repository or issue, into its own new repository with a short German paper, recomputable R code and tests, then refuted three times with /aktuar-resume.
disable-model-invocation: true
---

# /aktuar <text>

`<text>` is a few lines, often typed on a phone. Everything it leaves open you decide, and record. The result is a
**draft for an actuary**, who reads page 1, trusts it as far as the evidence goes, and can recompute the rest.

An answer that changes with every revision is the known failure of these papers. So the refuting happens before
delivery, in three further sessions, and what still moves is said on page 1.

## 1. Read `<text>`

| It contains | The work |
|---|---|
| an idea or a question | a paper that answers it |
| a link to an issue | the issue's text is the question |
| a link to a repository | **recreate** its paper: take its questions, derive and compute the answers yourself, and only then compare with its numbers; every difference is explained or listed as open |
| a link and an idea | the idea is the question, the linked work is prior art: reproduce the numbers you build on |
| several separate ideas | one repository each, one after the other |

Keep the wording of the question verbatim; it opens the README. Split it into its parts now: each part gets its own
answer on page 1.

Ask only if two readings would lead to different papers. Otherwise take the simpler, more cautious one and write the
reason in `STATUS.md`.

## 2. Create the repository

- Name: the one given in `<text>`, else `aktuar<N>`, N one above the highest number in the account
  (`gh repo list <account> --limit 200`).
- `<visibility>` is `private`, or `public` if `<text>` says so.
- `gh repo create <account>/<name> --<visibility> --add-readme --clone`.
- Not allowed (403, or a token or cloud session limited to chosen repositories): reply with this link, filled in, say that
  the token needs access to the new repository too, and wait for "done". `https://github.com/new?owner=<account>&name=<name>&visibility=<visibility>` (tick "Add a README").

Write only in this repository. sicr and every linked repository stay as they are; if the question asks for a new
function in a package, it goes into this repository's `R/`, with a line on how to take it over.

Work on a branch with one draft PR, opened when the paper is complete; the person who started this merges it.

## 3. Work order: `STATUS.md`

The first commit on the branch, and the memory of the run: a new session reads it and `git log`, then continues.

- the question verbatim, its parts F1, F2, ...
- what is already known: literature you opened, numbers from earlier repositories, each with its source
- what is decided (scope, parameters, data) and why
- phases with checkboxes, next step, running computations, provisional answer
- what was ruled out
- setup: the commands a fresh session needs to run tests and scripts, and where the sources are

Say in one line how big the run will be (small, or hours of simulation). Commit and push after every phase, because a
cloud container disappears.

**Prior art**, public: [sicr](https://github.com/dskowasch/sicr) (method, example data; pin `c0ad2ad`, version 1.1.1),
[aktuar3](https://github.com/56eli/aktuar3) (`sicr(exact = TRUE)`: expected values without simulation),
[aktuar6](https://github.com/56eli/aktuar6) (special claims), [aktuar7](https://github.com/56eli/aktuar7) (reserve
classes, start and end of tail), [aktuar8](https://github.com/56eli/aktuar8) (classes per development year). Read the
README of those that touch the question. Copied code names its repository and commit in the file header.

## 4. Derive, plan, compute

1. **Theory.** Short theorems with complete proofs, each checked numerically. A step you cannot prove is called a
   conjecture or an approximation, there and wherever it is used.
2. **Core function** in `R/`, base R only. Tests compare it with something independent: a hand calculation,
   unchanged sicr (|z| < 3), or `sicr(exact = TRUE)`.
3. **Plan before results.** Commit `analyse/plan.md` before the main simulation: hypotheses, one main measure, the
   rule for "better" (a minimum effect **and** at least 2 standard errors, paired on the same portfolios), seeds. Tuning
   and evaluation use different seeds. Later changes are noted there with time and reason.
4. **Fair test.** The opponent is the best simple alternative, not the default. Simulate with a known truth, in several
   worlds, at least one built so that your idea should lose. Then the example data with a back-test that uses only what
   was known at each valuation date. What you will recommend is what you simulate: a second route recommended for some
   cases runs in the same worlds, or is not recommended.
5. **Long runs** in the background, in blocks of at most 10 minutes, one result file per block, written complete or
   not at all. Changed code means deleting the old blocks.

Afterwards write under each hypothesis in the plan: held, failed or undecided. A failed one is named in the paper. If
your idea won even in the world built against it, that world was too kind: say so, or build a harder one.

"Not worth it" and "the data cannot decide this" are full results.

## 5. Write

Layout as in aktuar8 at `228f67e`; take its two workflows, `.gitignore` and LaTeX preamble and adapt names:

| Path | Content |
|---|---|
| `paper/<topic>.tex`, `.pdf`, `abb/` | the paper, at most about 12 pages |
| `R/`, `tests/` | functions; tests, including the README's code example |
| `analyse/`, `analyse/ergebnisse/*.csv` | one script per result, fixed seed; every number in the paper is in a CSV |
| `pruefung/` | one report per refuting round, written by `/aktuar-resume` |
| `README.md` | question, answer in short, use, recompute (script, content, duration), history, open points |

- German, plain and short. Page 1 answers every part of the question directly, with size and uncertainty: each answer
  starts with what to do, has at most three numbers, and names its own weakest point. A part that missed the plan's rule
  for "better" says so there, not only in a later section. Everything else moves to the sections.
- Recommendations come with steps for unchanged sicr 1.1.1 where the question is about sicr.
- A claim is as strong as its evidence: "small" or "large" stands next to its number; a result from artificial
  portfolios or from the one example data set says so in the same sentence.
- Cite only what you opened. A source from memory is left out.
- "Grenzen" lists what was not examined. Author: "Claude (KI)"; "eine fachliche Prüfung durch einen Aktuar steht aus".
- No LaTeX on the machine: CI builds the PDF; download the artifact and commit it.

## 6. Review, then hand over

Open the draft PR once the paper is complete, have it reviewed, check the findings yourself and fix them. As cl1:
`cl1-review.sh --post <pr> <clone>`; in Orca: a helper that did not write the paper, its findings posted as a PR comment;
in a cloud session: `/code-review`.

Then read the three rounds in the `/aktuar-resume` skill and check the paper against them yourself: a round is for what
you cannot see.

This session ends when the findings are answered, tests and PDF are green in CI, and everything is pushed. Do not start the
rounds here: each needs a fresh session. Reply short enough for a phone: the provisional answer, and the line for the next
session, which is the same for all three rounds: `/aktuar-resume <link to the PR>`.

## 7. Deliver

Round 3 of `/aktuar-resume` ends here. Done when all of this holds:

- [ ] page 1 answers every part of the question
- [ ] every theorem is proved and checked, everything else is marked
- [ ] every number in paper and README comes from a CSV its script reproduces
- [ ] tests pass locally with sicr installed (not skipped) and in CI
- [ ] the normal review ran and its findings are answered, before round 1
- [ ] the history table has a row per round
- [ ] `STATUS.md` says finished, the PR is ready, its text in German: result, content, checked, limits

Then stop; do not extend. Reply in the language of `<text>`, short enough for a phone: the answer in two or three
sentences, how far to trust it (stable or not, what it rests on), the link to the PDF, the link to the PR. If the question
came from an issue, add a short comment for it, ready to paste; post it only when told to.

On br1, `/aktuar-resume <PR>` after the merge removes the clones, sources and library.

## Setup

Ubuntu 24.04, R 4.3. In a cloud container (CRAN and Posit were blocked there, GitHub and Ubuntu packages reachable):

```sh
apt-get update && apt-get install -y --no-install-recommends r-base-core r-base-dev g++ make r-cran-data.table r-cran-dplyr r-cran-tidyr r-cran-ggplot2 r-cran-rcpp r-cran-r6 r-cran-stringi r-cran-magrittr texlive-latex-recommended texlive-latex-extra texlive-lang-german lmodern cm-super
mkdir -p ~/quellen && cd ~/quellen && git clone https://github.com/cran/openxlsx2 && git clone https://github.com/dskowasch/sicr
git -C sicr checkout -q c0ad2ad && R CMD INSTALL --no-docs openxlsx2 && R CMD INSTALL --no-docs sicr
```

On br1 (`/srv/cl1` exists): clones and sources go under `/srv/cl1` as cl1, under `~/work` in Orca. Install nothing
system-wide. Put sicr into a library directory of this run, with
`/srv/cl1/aktuar4-Rlib` behind it in `R_LIBS` for the dependencies. No LaTeX there. Two cores are shared with live
services: at most 2 processes, under `nice`, and look at the load first.
