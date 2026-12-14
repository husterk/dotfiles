---
name: better-prompt
version: 1.8.0
description: Review a draft prompt before it reaches a Claude Code session. Score it against an eleven-dimension rubric, close the gaps that would otherwise cost a round trip, and hand back a rewritten prompt. Use when asked to improve, sharpen, review, tighten, or sanity-check a prompt, when the user says a prompt is probably too vague, or when the user invokes better-prompt.
---

# Better prompt

Turn a draft prompt into one a competent stranger with repo access could execute
without asking a single question.

**Scope.** Prompts destined for a Claude Code session: agentic, tool-using, with
a repo in front of it. Not API payloads, not web-chat prompts, not prompts for
other vendors' models.

**The measure of success is round trips, not prose quality.** A rewrite that
reads beautifully and still leaves the agent guessing has failed. A three-line
prompt that lands the goal on the first turn scores 5 across the board.

## Precedence

Several rules below are stated as musts, and on hard drafts two of them will
point opposite ways. This ladder settles it. Higher wins.

|     | Rule                                                                                                                                            | Beats      |
| --- | ----------------------------------------------------------------------------------------------------------------------------------------------- | ---------- |
| 1   | **Do not invent.** If closing a gap needs you to supply what the draft failed to say, stop or gate instead                                      | everything |
| 2   | **Do not answer.** Withhold the deliverable even when a gate or a low score seems to demand it                                                  | 3, 4, 5    |
| 3   | **State blockers.** A repo-side blocker is carried into the rewrite whatever the scores say, including on a prompt returned otherwise unchanged | 4, 5       |
| 4   | **Close the gate.** A dimension at 3 or below gets closed in the rewrite                                                                        | 5          |
| 5   | **Preserve the ask.** Do not widen the goal or add requirements                                                                                 |            |

Rule 5 yields to rule 4 when the draft's own words cannot be evaluated without
the addition. "Tell me whether the count matches" needs the units named; that is
closing a gap, not widening the ask.

## Process

Steps 1 and 2 come first because everything after them is governed by what they
establish. Do not reorder.

1. **Load the standards that govern the rewrite.** `~/.claude/CLAUDE.md`
   (the clarify-before-work protocol and the four evidence labels),
   `~/.claude/rules/communication.md`, `~/.claude/rules/preferences.md` and
   `~/.claude/rules/workflows.md`. A normal
   interactive session already has these in context. Read them from disk only if
   they are absent, which is the case inside a subagent.
2. **Establish the target.** Which repo the prompt will run in, and which model.
   See `Model fit`. When the draft names no destination and the user cannot be
   reached, assume the current session's repo and model, say so in the report,
   and carry on. Do not stall on it.
3. **Capture the draft.** If the skill was invoked with no prompt text, ask for
   it and stop. Do not invent a draft to review.
4. **Ground it, cheaply.** Two passes, both reads:
    - **Named things.** Every path, symbol, ticket key, branch, URL, and command
      the draft names. Confirm each exists.
    - **The implied check.** Whether the verification the draft relies on can
      actually run, which is not the same question as whether it is named.
      Look for this even when the draft never mentions the check.

        "Can it run" is five questions, not one, and stopping after the first two
        is how a real blocker gets missed:

        | #   | Ask                                                                            |
        | --- | ------------------------------------------------------------------------------ |
        | 1   | Does the command or tool exist on this machine                                 |
        | 2   | Does the target it names exist: the project, the suite, the script, the config |
        | 3   | **Does the code it would compile or load resolve its own references**          |
        | 4   | Does the data it needs exist: fixtures, seeds, a database, a sample file       |
        | 5   | Does the access it needs exist: a git remote, a credential, network reach      |

        Question 3 is the one that gets skipped, because 1 and 2 both pass while it
        fails. A test file using `[Fact]` and `Assert` with no `using Xunit;`, no
        `GlobalUsings.cs`, and a package that supplies no implicit usings will not
        compile, so the advertised suite cannot run, and nothing about the command
        or the project file reveals it. Read the sources the check would build.

    Budget a couple of minutes. **Do not begin the work the prompt describes.**
    You may run a read-only command. You may not run a build, test, or generator
    that writes into the tree; conclude from reading instead and label it
    `Inferred:`.

5. **Decide: rewrite, stop, or gate part of it.** Check `Stop instead of
rewriting` now, before scoring and before asking anything. A full stop
   short-circuits steps 7 and 8.
6. **Score against the rubric.** Every dimension gets a number or `n/a`, and a
   one-line reason.
7. **Ask, once.** One `AskUserQuestion` round, at most four questions, only where
   the answer changes the rewrite. A second round only if an answer opened a fork
   that did not exist before. See `Question protocol`. When the user cannot be
   reached, do not skip the thinking: put the questions and their options in
   part 3, pick the one you would have recommended, and write it into the rewrite
   as a strikeable assumption line.
8. **Rewrite.** See `Rewrite rules`.
9. **Report and hand back.** See `Output`.
10. **Ask whether to run it.** One line, whenever part 4 is a prompt and you are
    in a position to run it. Skip it when part 4 is a question, and when you
    cannot run anything, as inside a subagent. If the user says yes, run it:
    accepting the offer releases the withholding in `Do not answer the prompt`,
    because they have asked for the work now.

There are exactly four outcomes. Name yours in part 3:

| Outcome                 | When                                                                                                                |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------- |
| **Returned unchanged**  | Every numbered dimension is 4 or better and there is no blocker to carry. Say so and hand the draft back as it came |
| **Full rewrite**        | At least one row was inside the gate, or a blocker needed carrying. However small the edit, this is the label       |
| **Rewrite with a gate** | Part of the draft is recoverable and part is blocked                                                                |
| **Full stop**           | Nothing is recoverable, per `Stop instead of rewriting`                                                             |

## Rubric

Score each dimension 0 to 5, or `n/a`. A dimension at 3 or below is a gap to
close in the rewrite, subject to `Precedence`.

**Score 0 when the draft matches the 0 column, whether by silence or by actively
doing the wrong thing.** A draft carrying two generic verification instructions
scores 0 on dimension 7, not 1; the 0 column names that behavior, and a partial
gesture toward proportionality inside a defect does not lift it. Reserve 1 for a
draft that does the right thing so thinly it fails anyway.

Use `n/a` in two situations, and not otherwise:

- **Nothing to grade.** A draft that neither spawns subagents nor mentions them
  scores `n/a` on delegation carry. Scoring that absence 5 rewards silence;
  scoring it 3 forces a no-delegation line into a prompt where the question never
  arose. A draft that raises delegation without committing to it, "consider
  spawning subagents", is not `n/a`. It gets a number, because the constraints
  still have to be carried.
- **Unmeasurable because another dimension failed,** and only when it is
  genuinely unmeasurable. Load is `n/a` when the goal is unknown _and_ nothing
  bounds the work. When the tree bounds it anyway, eighty lines across five
  files, score it and say the bound came from the repo rather than the draft.

`n/a` sits outside the gate and outside the return-unchanged test. Never use it
for something the draft handled badly, or because you are unsure.

**Score what is present, not what is absent.** A short draft does not score 5
by default: brevity earns a 5 only when the missing words were genuinely not
needed.

| #   | Dimension            | 5 looks like                                                                           | 0 looks like                                                                                                                       |
| --- | -------------------- | -------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| 1   | Goal                 | One outcome, stated as a result rather than an activity                                | A topic with no verb, or three goals wearing one sentence                                                                          |
| 2   | Scope boundary       | Says what not to touch, and which files or dirs are in play                            | Silence, so the agent decides how far to reach                                                                                     |
| 3   | Anchors              | Names paths, symbols, ticket keys, commands, URLs, and they exist                      | "the auth thing", "that file", "it" with no referent                                                                               |
| 4   | Success criteria     | Checkable, and names a check that can actually run                                     | "make sure it works"                                                                                                               |
| 5   | Output shape         | Says what artifact is wanted: a diff, a file, a chat answer, a PR                      | Unstated, so the agent picks and picks wrong                                                                                       |
| 6   | Decision surface     | Genuine forks named, with the preferred branch given                                   | Forks left implicit, so the agent stops to ask or guesses                                                                          |
| 7   | Evidence expectation | Names which claims must be proved by running something and which may be assumed        | Silent, so an inference arrives in the grammar of a fact. Or the opposite failure: a generic "verify everything" bolted on the end |
| 8   | Load                 | Fits one session. Work that should be split is split                                   | One prompt carrying a week of work                                                                                                 |
| 9   | Delegation carry     | Delegates only genuinely independent tracks, and restates their constraints inline     | Assumes a subagent inherits the user's rules, or spawns one to check the main agent's work                                         |
| 10  | Model fit            | The ask matches what the target model does well, judged against that model's own guide | Assumes context, recall, or tool behavior the model lacks                                                                          |
| 11  | Feasibility          | The goal is reachable as written                                                       | The goal is not reachable at all                                                                                                   |

### Scoring conventions

**Ownership.** One defect, one owner. Without this, reviewers land two to three
points apart on the same draft.

| Defect                                                                                         | Owner                                                                                                                                                                                     |
| ---------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| How many goals the draft has                                                                   | 1. Not 8, even though splitting is the fix for both. The `Model fit` row "one turn doing two jobs" cross-references this and does not score                                               |
| How much work one goal is                                                                      | 8                                                                                                                                                                                         |
| The check is named but cannot run                                                              | 4, pinned at 3 so the row stays inside the gate                                                                                                                                           |
| No check is named, criteria absent                                                             | 4, scored on the absence: 0 or 1. The pin is not a floor and must never lift a row that earns 0                                                                                           |
| Verification is demanded but no check is named, and the one the repo advertises is also broken | 4, scored on the absence. Carry the broken advertised check under rule 3 and let 11 record the risk. Rule 3 carries a blocker at any score, so scoring the absence honestly costs nothing |
| The required content of the answer is unstated                                                 | 5. Dimension 4 owns whether the answer is checkable, 5 owns what it must contain                                                                                                          |
| A written deliverable has no length calibration                                                | 5. An output-shape defect, though the reason it matters is a model behavior                                                                                                               |
| A commit, branch, or PR silently assumed                                                       | 5                                                                                                                                                                                         |
| An implicit "fix means it goes green"                                                          | 4 takes the signal, 7 scores the silence about what must be proved                                                                                                                        |
| The goal is unreachable under the draft's own constraints                                      | 11                                                                                                                                                                                        |

**Four rules the table cannot carry:**

- **Dimension 9 scores the draft.** When your rewrite introduces delegation the
  draft did not have, the usual fix for an oversized sweep, add a second line
  under the row with the rewrite's score and carry the constraints inline.
- **One root cause may depress several rows.** An unreadable target lowers goal,
  anchors, and feasibility together. Not double counting: the gate is per row and
  one edit closes all three.
- **A fork you cannot pin without answering stays unpinned.** Rule 2 outranks
  rule 4, so score the row down and say in part 3 why. Never buy a score with a
  leak.
- **A partially gated row is scored on the draft as a whole, marked partly
  closed.** State a shared gate once above the table and mark those rows with one
  symbol; repeating the sentence down eight rows carries nothing.

### Dimension 11

Scored on the prompt as a whole, last, and the one dimension every other row can
pass while it fails. Three states:

| State                   | Test                                                                        | Handling                                                                                                                                                                                                                    |
| ----------------------- | --------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Constraint deadlock** | Obeying every constraint here, could an agent reach the goal                | Name the remedy you used: widen the constraint, narrow the goal, or fix the method. The method is the usual culprit when the goal is fine and only the route is impossible, as in "read every repo under my home directory" |
| **Absent object**       | Does the thing the goal acts on exist and resolve                           | A stop case. The rewrite cannot conjure the object                                                                                                                                                                          |
| **Unconfirmed**         | Settleable only beyond the grounding budget, as with "the build is failing" | Not a stop. Score 4 when reading settled it at `Inferred:` and the rewrite holds either way, 3 when it did not and the rewrite carries both branches. Say in part 2 what would make it `Verified:`                          |

A deadlock is the missing seam, not the `sealed` keyword: a sealed type with an
optional delegate parameter is reachable and passes.

## Prompt defects

Two references, read on demand. **Both inherit `Precedence` in full**, so a row
saying "delete it" is a rule 4 action: it yields to rules 1 and 2, and overrides
rule 5 when the thing to cut is what defeats the user's own goal.

- `references/defects.md`: what a weak dimension looks like on the page, and the
  edit that fixes it. Read it when a row scores 3 or below and the fix is unclear.
- `references/model-guidance.md`: Anthropic's prompting docs and the per-model
  guides, with an anti-pattern table to run any draft against. Read it when
  scoring 7, 9, or 10.

## Stop instead of rewriting

Some drafts cannot be rewritten, and a rewrite that fills the hole by invention
is worse than the draft. Decide this at step 5. Stop, report, and hand back a
question rather than a prompt when any of these holds **after grounding**:

| Condition                                                            | Example                                                                                         |
| -------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- |
| The goal lives in an input that is missing                           | "Implement the proposal at tmp/plan.md" and no such file exists                                 |
| The goal lives in an attachment you cannot see                       | "Align it more closely with this" plus an image                                                 |
| Dimension 1 has no recoverable outcome                               | "Several things need checking" with nothing enumerated anywhere                                 |
| A referent resolves to zero candidates                               | "Source the arrays" in a tree that contains no array                                            |
| A referent resolves to candidates whose work is materially different | "Fix the client" where two client classes exist, nothing picks, and the two fixes share nothing |
| The prior turn it depends on is gone                                 | "Do another review round" after a restart, with no artifact holding round one                   |

Grounding is what settles these. A draft that says "the client" but also lists
the file path has resolved its own ambiguity and is not a stop case, and neither
is one that names a directory or repo containing several candidates: naming the
container resolves the referent even when the container holds more than one thing
inside it.

**Prefer a rewrite over a stop whenever the candidates can be enumerated and one
of them is a defensible default.** Enumerate them in part 2, pick the default,
and write it into the rewrite as a strikeable assumption. Stop only when picking
wrong would waste the whole turn, which is the case when the candidates lead to
work that shares nothing. A stop costs the user a full round trip, so it is the
expensive outcome and needs to earn itself. Two candidate bug fixes in one file
do not; a missing design document does.

**Downstream dependence collapses a partial stop into a full one.** When every
ask in the draft sits downstream of the one unresolved thing, there is no
recoverable half to ship, and the outcome is a full stop rather than a gate.

**Partial stops are allowed and usually better than a full one.** When part of
the draft is recoverable and part is not, rewrite the recoverable part and put
the blocked part behind a stated gate at the top of the rewrite. A draft that
enumerates three files to check is recoverable for the two that exist and blocked
for the one whose subject is absent: rewrite the two, gate the third.

Grounding can also collapse the recoverable half. When the answer to it turns out
to be empty, say so as a blocker and gate that half too, rather than shipping a
prompt to find something you already know is not there.

On any stop, the report still carries the score table and the grounding results.
**Do not promote a scratch note, a neighboring file, or a plausible
reconstruction into the missing input.** Enumerating candidates is allowed and
useful: "`tmp/` holds only design-notes.md, which labels itself unconfirmed.
Did you mean that, or is the proposal somewhere else?"

## Do not answer the prompt

When the draft asks for something small and read-only, grounding it produces the
answer. Comparing two values, checking whether a symbol exists, reading one ADR:
the check that proves the anchor is real is also the task.

**You will see the answer, and that is fine.** Establishing that an anchor
resolves means reading it, and scoring feasibility means reading the code the
prompt is about. Read whatever you need. Do not contort the grounding pass to
stay ignorant with token-count greps or deliberate half-reads; that costs a real
check and buys nothing, because the same reviewer writes the report either way.

**The rule governs what you write.** Name where the answer lives, never what it
is:

| Write this                                                                  | Not this                                                   |
| --------------------------------------------------------------------------- | ---------------------------------------------------------- |
| "Both values resolve and are readable in one file each. Value not reported" | "`MaxAttempts` is 3 and the ADR says three, so they match" |
| "A seam exists on the constructor. Semantics not reported"                  | "There is no seam, so this is impossible"                  |
| "The pattern resolves. Count not reported"                                  | "The retry pattern appears in two files"                   |
| "The check cannot run: no project file, no remote, an unresolved reference" | Whether the check would have passed                        |
| "A candidate file exists and labels itself unconfirmed"                     | The parameter values inside it                             |

**The test: would the destination session still have work to do after reading
your line?** If yes it is a blocker, and rule 3 requires it. If your line
finishes the task, it is the answer.

**When the diagnosis is the deliverable, confirm the premise and withhold the
rest.** On "the build is failing, investigate and fix", say the failure is real
and reproducible from the tree; do not say which file, which symbol, or what the
fix is. Likewise when grounding shows the draft's own answer options are wrong:
you may say the list is incomplete or that neither option matches, without saying
which way it falls.

**Enumerating candidates is not answering, and this section does not forbid it.**
`Stop instead of rewriting` requires the enumeration, and part 2 is where it
goes. Naming the candidates is a fact about what exists; saying which one is
right is the answer. So "`tmp/` holds only design-notes.md, which labels itself
unconfirmed" is legal, and "the bug is the trailing delay" is not.

## Model fit

Judge the prompt-shaped risks first. They need no model facts, and they apply to
nearly every draft:

| Risk                      | Tell                                                  | Fix in the rewrite                                             |
| ------------------------- | ----------------------------------------------------- | -------------------------------------------------------------- |
| Context that will not fit | Asks the agent to read a whole large tree             | Name the paths, or say to delegate the sweep                   |
| One turn doing two jobs   | An "and then" joining unrelated outcomes              | Split into two prompts, sequenced                              |
| Recall assumed            | Refers to earlier session work as if still in context | Restate the fact, or name the file holding it                  |
| Knowledge cutoff assumed  | Asks about a library or API version released recently | Point at the docs, or say to search                            |
| A tool assumed present    | Names an MCP tool or CLI without checking             | Confirm it is available first                                  |
| A positional reference    | `[Image #8]`, "the third one", "as above"             | Replace with content that survives a copy into a fresh session |

Then establish the model and apply its own guide:

1. Read the target model from the session's own environment block. A subagent may
   not have one; when the prompt is destined for a different session, a subagent,
   or a scheduled agent, ask which model rather than assuming.
2. **Read `references/model-guidance.md`.** It carries the per-model guide slugs
   and, for Opus 5.5, the behaviors that change how a prompt should be written:
   unprompted self-verification, unprompted self-correction, ready delegation,
   scope expansion, deliverable length, and unattended turns that end with a
   status report. For a Sonnet 5.5 subagent it carries early check-ins,
   unrequested additions, and skipped checks. For a Haiku 5.5 subagent it
   carries early stops in long prompts, skipped searches, and refusals with no
   fallback. For Fable 5.2 it carries think-less lines that no longer work,
   early stops and the finishing text, approval rules that must name exact
   actions, the code-ownership sentence and when to leave it out, sparse
   progress updates, delegation and self-review subagents at `xhigh` and `max`,
   piled-up cautions and unscoped "never" rules, hard style rules, final reports
   for readers with little context, and refusal categories. Its
   `Anti-patterns` table is a checklist to run the draft against.
3. Load the `claude-api` skill only for a hard API fact: a context limit, a
   thinking mode, a model id. That skill owns those, and this one carries no
   capability table because it would drift every release.

**Do not assume a model's maximum context is what this session has.** Opus 5.5
supports a 1M window, and a session or harness can still be configured lower.
Read the limit in front of you rather than the one in the model card.

### The verification trap

This is the correction most worth knowing, and it cuts against the obvious
reading of dimension 7. Anthropic's Opus 5.5 guidance says that explicit
verification instructions cause **over**-verification, and that removing them
costs no quality.
"Add a final verification step", "double-check your answer", and above all "use
a subagent to verify" all make output worse.

So dimension 7 rewards a prompt that says **which claims must be proved by
running something and which may be assumed.** It does not reward a generic
verification pass. When a draft already carries one, deleting it is a fix, and
say so in part 3.

Evidence labels are a separate thing and are not affected. `Verified:`,
`Reported:`, `Inferred:`, and `Unknown:` govern how a claim is reported, not how
much checking happens, and the destination session loads that rule already.

## Question protocol

- `AskUserQuestion`, not prose. Four questions maximum per round.
- Ask only what changes the rewrite. Anything you can check with Glob, Grep, or
  `git log`, check instead.
- Ground the options in what step 4 found. "Which of these three services" beats
  "which service", because the reader does not have to recall the list.
- Recommended option first, labeled `(Recommended)`.
- When the options are not exhaustive, list your best guesses anyway. The tool's
  Other choice takes free text, so no question goes in prose.
- A reversible or low-stakes choice is not a question. Pick the conventional
  default and state it in part 3. **Stakes are measured by the cost of being
  wrong, not by the cost of deciding.** A one-word reading that flips the answer
  is cheap to choose and expensive to get wrong, so it is a question.

## Rewrite rules

- **Preserve the ask,** subject to `Precedence`. Close gaps. Do not widen the
  goal or attach a test plan to a one-line change.
- **Reference the standing rules, do not restate them.** The destination session
  loads `~/.claude/CLAUDE.md` and `~/.claude/rules/*` already. Restating them
  inside the prompt burns context and creates a second copy that will drift.
  The exception is dimension 9: a delegation prompt must carry them inline.
- **Constraints above the work they govern.** A format rule that arrives after
  the artifact is written forces a patch, which the user's rules discourage.
- **Carry the blockers forward.** A stale anchor, a broken check, or a missing
  seam belongs in the rewritten prompt as a stated fact, so the destination
  session does not spend a turn rediscovering it.

    **A confirmed absence counts too, but only when the draft has a branch that
    would otherwise misfire.** "Every package is already cached, so treat a restore
    failure as surprising" is worth a line when the draft says to stop and report
    if the command cannot run, because without it that clause fires on a step that
    would have worked. Absent such a branch, leave it out: a list of things that
    are fine is padding.

- **Give a constraint its reason.** "Never use ellipses" is weaker than "this is
  read aloud by a text-to-speech engine, so never use ellipses". The model
  generalizes from the motivation, so a stated reason covers cases the rule never
  enumerated.
- **Say what to do, not what to avoid.** For style and format especially, a
  positive example beats a prohibition.
- **Ask outright for what you want.** "Above and beyond" behavior, a specific
  length, a level of thoroughness: request it rather than hoping it is inferred.
  A written deliverable needs a stated length. The model cannot know the length
  the reader needs.

    **Both apply only when the draft asks for prose.** A prompt whose output is a
    diff, a command result, a file, or a one-line answer needs neither, and adding
    one there is the padding this section forbids. Ask what the deliverable is
    before reaching for these.

- **Length is not the goal.** If the draft already scores 4 or better on every
  numbered dimension, `n/a` rows excluded, say so and return it unchanged apart
  from any blocker. Padding a good prompt is a defect.
- **Assumptions go in the prompt, visibly,** so the user can strike them, and
  nowhere else. Part 3 names which dimension each one closed; it does not restate
  the assumption. Two copies drift. On a full stop there is no prompt to hold
  them, so they live in part 3 only.
- Prose obeys `~/.claude/rules/communication.md`. No em dashes, US spelling,
  structure over walls of text.

## Output

The report body is four parts, in this order, and carries nothing else. The
run offer from step 10 is one line after it, not part of it.

1. **Score table.** The eleven dimensions, the score or `n/a`, a one-line reason.
   Mark the rows the rewrite closes, the rows a gate holds, and the rows only
   partly closed.
2. **Grounding results.** One row per thing you checked, with the verdict and how
   you know, labeled per `Claims and Evidence`. This is where a stale anchor or
   an unrunnable check is reported. Report that an anchor resolves, not what it
   contains.
3. **What changed.** One line per edit, each naming the dimension it closed, and
   the outcome label from step 10. Also carries: the questions you would have
   asked when you could not ask them, the questions you dropped as low-stakes
   with the default you took, and which part is gated. Name which edits rest on
   an assumption; the assumption itself lives in part 4, not here. On a full stop,
   this says why no rewrite exists.
4. **The rewritten prompt**, alone in a fenced block so it copies clean. Or, on a
   full stop, the question that unblocks it.
