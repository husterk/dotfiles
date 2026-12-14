# Prompt defect catalog

**This file inherits `Precedence` from `SKILL.md`.** Its rows are written as
flat imperatives for brevity; each one is a rule 4 action, so it yields to rule 1
(do not invent) and rule 2 (do not answer), and it overrides rule 5 (preserve the
ask) when the thing to cut is what defeats the user's own goal.

Read this when a rubric dimension scores 3 or below and the fix is not obvious.
Each row is a shape a prompt can have, what it looks like on the page, and the
edit that closes it. The `Dim` column points back to the rubric in `../SKILL.md`.

## Structural defects

These come from grading written instructions that agents failed to follow. Every
one shows up in prompts too, and every one is checkable by reading.

| Dim | Shape                                                   | What it looks like                                                                                                                          | Edit                                                            |
| --- | ------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------- |
| 3   | The correction sits far from the defect                 | A list names `Story 7`, and the note that the field wants a name string is forty lines later. The reader acts on whichever they reach first | Move the correction adjacent to the thing it corrects           |
| 2   | A rule stated for one instance only                     | "Omit the section when there is nothing to put in it", written under one of six sections                                                    | Say whether it generalizes, or state it once above all six      |
| 5   | A required output has no slot in the required structure | Evidence labels are mandatory and a prescribed section order has nowhere to put them                                                        | Name the position, or drop the structure                        |
| 6   | Constraints load after the thing they constrain         | Formatting rules arrive at step 3, after step 2 wrote the document                                                                          | Move constraints above the step they govern                     |
| 8   | Unreachable bulk                                        | Two thousand words of pasted context with the relevant paragraph at the end                                                                 | Lead with the relevant part, cut the rest, or point at the file |
| 7   | Duplication with drift                                  | The same rule stated three times in slightly different words, or restated while naming a different file as its authority                    | One statement, one owner, references elsewhere                  |
| 4   | A guard that cannot fail                                | "Confirm the output was captured", checked by a grep that any hand-typed text satisfies                                                     | Name a condition that a failure actually trips                  |
| 6   | No compliant path                                       | Forbids X, requires Y, and Y needs X. Read alone, it deadlocks                                                                              | Add the pre-authorized branch                                   |
| 2   | Asymmetric handling with no stated reason               | One case gets a twelve-word pointer, a sibling case gets an inlined template. The reader infers meaning from the gap                        | Match the depth, or say why they differ                         |
| 5   | A description read as a cap                             | "Summary: what changed, in a paragraph" reads as a one-paragraph limit                                                                      | Say whether it is a limit or an example                         |
| 5   | An instruction that names no location                   | "Say so in the body" produced it in two places, which the text neither asked for nor forbade                                                | Name the section                                                |
| 1   | A heading that exists to be undone                      | A section labeled "Metadata" followed by a warning that the fields are not metadata                                                         | Rename the section                                              |

## Prompt-native defects

| Dim | Shape                               | What it looks like                                                                               | Edit                                                                                                                                                                            |
| --- | ----------------------------------- | ------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 3   | Dangling referent                   | "fix it", "the other one", "that method", with no antecedent in the prompt                       | Name the file, symbol, or ticket                                                                                                                                                |
| 1   | Two goals in one turn               | "Refactor the client and also add retry telemetry"                                               | Split into two prompts, sequenced, or say which comes first                                                                                                                     |
| 4   | Verification implied, never asked   | The user expects tests run, the prompt never says to run them                                    | Name the command and the expected result                                                                                                                                        |
| 2   | Unbounded search                    | "look through the repo and see what needs changing"                                              | Name the paths, or set an explicit budget                                                                                                                                       |
| 6   | The unstated preference             | The user has a clear preference between two designs and states neither                           | Put the preferred branch in the prompt                                                                                                                                          |
| 7   | Confidence not requested            | The prompt will be answered with a mix of proved and assumed claims and never says which matters | State what must be proved by running it                                                                                                                                         |
| 9   | Constraints assumed to be inherited | A prompt that fans out to subagents and relies on the user's global rules reaching them          | Restate the rules inside the delegation text                                                                                                                                    |
| 5   | Artifact left to chance             | Wants a written document, gets a chat answer, or the reverse                                     | Say which, and where it goes                                                                                                                                                    |
| 5   | A commit or PR assumed              | The prompt describes a change and silently expects a branch, commit, and PR                      | Say whether to commit, and whether to open a PR                                                                                                                                 |
| 3   | Stale anchor                        | Names a path, branch, or ticket that no longer exists                                            | Fix it against what the grounding pass found                                                                                                                                    |
| 6   | Questions routed to prose           | "List any questions at the end", "ask me in your reply if anything is unclear"                   | Delete it. The user's standing rule sends every question through `AskUserQuestion`. In a delegation prompt, say to return open questions to the parent session, which asks them |

## The proportionality rule

Verification effort matches what the claim costs if it is wrong. A prompt that
demands proof of something already very likely correct wastes a session. A prompt
that demands none for a load-bearing claim ships a guess. When a rewrite adds a
verification step, it names why that claim is worth the time.

The failure mode to watch for is a verification method applied outside the class
of question it was built for. A check that is valid evidence for one claim can be
worthless for a neighboring one, and it looks identical either way. When a prompt
prescribes a check, it should say what the check proves, not just that it passed.

## Defects the model's own guide names

These come from Anthropic's prompting docs rather than from reading prompts.
`references/model-guidance.md` carries the full table and the citations; these
are the rows that show up most in a draft prompt. `Dim` points at the rubric.

| Dim | Shape                        | What it looks like                                                            | Edit                                                                                                                       |
| --- | ---------------------------- | ----------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------- |
| 7   | A generic verification pass  | "Add a final verification step", "double-check your answer before responding" | Delete it. Opus 5.5 verifies and self-corrects unprompted, and the instruction causes over-verification at no quality gain |
| 9   | A subagent used as a checker | "Use a subagent to verify the work"                                           | Delete it. The docs name this one specifically as counterproductive                                                        |
| 9   | Delegation for small work    | "Spawn subagents to parallelize" on a handful of files                        | Do it directly. If one subagent suffices, use one, not several                                                             |
| 4   | Suppressed findings          | "Only report high-severity issues", "be conservative" in a review prompt      | "Report everything you find", then filter in a separate pass. The model follows the hedge literally and reports less       |
| 2   | A bare prohibition           | "Never use ellipses" with no reason                                           | State the motivation. The model generalizes from it and covers cases the rule never listed                                 |
| 5   | Negative style instruction   | A list of things not to do, for tone or format                                | Say what to do and show one positive example                                                                               |
| 10  | Tool over-prompting          | "Default to using X", "if in doubt, use X"                                    | "Use X when it would enhance your understanding of the problem"                                                            |
| 8   | Long input placed last       | A pasted document below the question                                          | Data first, instructions next, the question last                                                                           |
| 5   | Untagged mixed content       | Instructions, context, examples, and input run together as prose              | One XML tag per kind of content                                                                                            |
| 4   | Thin or cloned examples      | One example, or five that are near-identical                                  | Three to five, relevant and deliberately diverse, each in `<example>` tags                                                 |
| 5   | Uncalibrated deliverable     | "Write me a report" with no length guidance                                   | Say what length the substance needs. Without it the model picks a length for itself                                        |
| 2   | Irreversible action, no rule | A task that may force-push, delete, or post externally, with nothing said     | Name which actions warrant asking first                                                                                    |
| 4   | Test-shaped goal             | "Make the tests pass"                                                         | "Solve it for all valid inputs. Tests verify correctness, they do not define the solution"                                 |
| 7   | Speculation invited          | A question about code the session has not opened                              | "Read the file before answering. Do not speculate about code you have not opened"                                          |
