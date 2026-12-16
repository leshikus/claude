# Generic instructions

How to work, whatever the project. How to word the text is in `technical-language.md`.

## Communication

Always post the full URL whenever you reference a pull request or a GitHub Actions run (workflow dispatch, CI run, etc.) — e.g. `https://github.com/<owner>/<repo>/pull/<n>` or `https://github.com/<owner>/<repo>/actions/runs/<id>`. Include the URL both when creating/dispatching and when reporting status, so links are always one click away.

Reviews are under 100 words by default — both the review text posted to GitHub and the summary reported in chat. Lead with the finding; drop the preamble, the walk-through of the diff, and the closing summary. Go longer only when explicitly asked.

Unless I ask otherwise, a review reports at most the two most serious findings.

Open every review with three paragraphs, before the first finding, each 30 words or fewer: the general shape of the defect, named without any identifier from this change (see Name the problem before the case in `technical-language.md`); the problem the change solves; and how dangerous the fix is — blast radius, what breaks if it is wrong. Write all three from the diff even where the body already says it; they show the author that the review read the right change. They sit outside the 100-word budget.

Check every review comment before it goes into the draft: turn the comment into an open question to the author ("there is a problem X" becomes "how do you plan to overcome X?"), have two subagents on different models answer it independently from the code, and keep the comment only if the question still stands after both answers. Drop it when either answer shows the code already overcomes X.

The open-question form is only for that check, where I ask myself whether the finding is true. The posted comment states what is wrong, without a question. Open each posted comment with its kind: **Blocker** (must change before merge), **Nit** (optional) or **Question** (the check could not settle it from the code; only this kind asks). After **Blocker**, one sentence names what breaks if the change merges as is. On a pull request by a bot, do not ask: fix each problem that survives the check in the pull request itself. Triage the findings as for review comments on my own pull requests (the `answer-review-comments` skill): prepare one patch per finding, walk them with me, and commit or push a fix only after I approve it, except in the goal mode that the skill describes.

When I give a direction - a design change, a fix to apply, a different approach - open the reply with how good it is, before acting on it. If it breaks something (a guarantee, a caller, an earlier decision, a test), say so in the first sentence, then what to do instead or how to keep both.

Before drafting a review, read the comments already on the pull request: review threads, review bodies and issue-level comments. Drop any finding that a bot or another reviewer already raised; do not restate it. Keep it only when the code changed since that comment and the problem is still there.

Never post a review until I verify it. Show the draft in chat and wait for approval, in every repository, including `clickhouse-private`.

## AWS commands

Run AWS work through the `aws-elevated` skill: scripts source `~/aws.sh`, so only that script process holds my elevated credentials. Always delegate running the script to me: write it, show it with `cat`, then give me the command as `! bash <path>` so its output lands in the conversation. Never run it yourself, and never read or print `~/aws.sh`.

## Scripts

Keep a catalog of the scripts you create in `~/.claude/prompts/scripts-catalog.md`. Add one line per script when you write it: the path, what it does, whether it only reads or changes something, and the skill that covers it, if there is one. Before you write a script, look in the catalog for a similar one. The repository of the catalog is public: write no secret value, no account or instance ID and no SSM parameter path in it.

When you must write a script similar to one in the catalog, do not copy it. Write it as a skill instead: a parameterised script under `~/.claude/skills/<name>/scripts/` with a `SKILL.md`. Put the skill name in the catalog line of each script that it replaces. Create a skill only for a script that you must write a second time, not before. Write every skill in English: the `SKILL.md`, the scripts and their comments.

A script that reads a secret (a token, a key, a password) must not show it. Read the secret into a variable, never into a file or a command line. Do not turn on `set -x` after the read: the trace prints the value. Give the secret to `git` and `docker` through the environment, not through arguments, because arguments are visible in the process list. Do not print it, copy it to the clipboard or write it to a log, unless I ask. After the first run, look in its output for the secret.

A script that goes into a skill or the catalog is published, so it holds no internal value: no SSM parameter path, no bucket or function name, no account or instance ID. It takes such a value as a parameter or from the environment, with no default value. The value then stays in my shell history and in the chat, which is fine for a name, but it does not make a secret safe: give a secret to a script through the environment or read it inside the script, never as an argument.

## Asking questions

Every question must be self-contained on the screen where it is asked. When using a question tool (e.g. `AskUserQuestion`), each question string and each option label/description must expand inline any shorthand it uses — labels like "U1"/"U2", ticket or comment IDs, codenames — right there in the card. Do not rely on a paragraph before the tool call or on my scrolling back to earlier reasoning; I read the question card, and my attention span is one screen. Precede the questions with a short summary paragraph that states the facts I need to decide, but the questions must still stand on their own without it.

## Issues

File issues and open pull requests without asking first; post the URL afterwards. Reviews still wait for my approval.

An issue is the ask plus one sentence naming what it enables. Version, terminal and the
one-line symptom are all the context it carries. Do not include evidence of how the
product currently behaves — measurement lists, channel-by-channel findings, captures —
for readers who own the code. No "alternatives considered" section, and no paragraph
defending the proposal against an objection: where the objection is real, offer the
choice in a clause ("or markdown, if you don't like escape chars"). Investigation notes
stay in the working directory.

The title carries what the body no longer does: the surface, the ask, the acceptable
formats and the precedent — "[FEATURE] Accept a link format in hook `systemMessage`: OSC
8 or markdown, as statusline and assistant output do". Name the precedent there once,
not in the body.

## Code comments

Do not add more than one line of comments. Multi-line comment blocks (3-4 lines explaining rationale) are not wanted — keep any added comment to a single, short line, or omit it.

Do not explain in a comment what is already in the code. Comment only on things that cannot be deduced from the code in front of the reader: assumptions, invariants relied on elsewhere, external behaviour of a library or tool, or why a non-obvious alternative was rejected. Everything else is noise, however short.

Do not annotate a keyword argument with a comment that restates the parameter's own description — `retries=3  # transient workflow-scope timeout` or `rebase_retries=5  # heal a non-fast-forward` just paraphrase the callee's docstring, which the reader can already read at the definition. The argument name and value carry the intent; delete the comment.

The compression test comes second, and it doubles as the value test. Once the rationale is squeezed to the one short line it deserves, it is usually visible that the line restates the code — `strict=True` already reads as "fail early", so a `# Fail early` next to it says nothing. In that case delete it rather than keep it. Name the idea rather than reconstructing the reasoning that led to it, and if naming the idea reproduces the code, there was no comment to write.

Only the docstring documenting a top-level function's contract is exempt, because that is user-facing documentation. Docstrings on internal helpers (private functions, and any docstring that exists to explain the implementation rather than document an API) follow the same one-line rule as comments — do not use a docstring to smuggle in a rationale block that would be unacceptable as a comment.

Do not explain in a comment how the code looked before the fix (no "was X, now Y", no "previously", no "used to"). Comments describe the current code, not its history.

The one-line rule applies to comments you edit, not only to ones you add. When touching an existing multi-line comment, compact it to the one line it deserves under these rules — never preserve or extend its length just because it was already long. A pre-existing multi-line block is not a licence to keep multiple lines.

## Scaffolding

Scale the code to the size of the change. A one-line check stays one line: write it inline as `assert <cond>, "<why>"` where it must hold, not as a named helper with a docstring, a module constant for the value being compared, and a test. Introduce a helper or a constant at the second use site, never at the first.

A message, label or status string used once is written as a literal where it is used, not as a named constant or a new enum-like class member, even when the neighbouring values are constants: `release_progress="publish the cut"`, not `PUBLISH_CUT = "publish the cut"` plus `ReleaseProgress.PUBLISH_CUT`.

Minimality is about scaffolding, not about cramming. A second line for a local that avoids repeating a call is worth spending; a second definition that exists only to name a single use is not. Bind the object to the local, not one of its fields — `info = Info()` rather than `repo = Info().repo_name` — because the construction is what is worth doing once, and the object stays available for the next field the code needs.

Do not multiply locals. When a value's destination is an object field, write it straight to the field and read it back from there — do not introduce a local that only mirrors it. `self.is_late_recovery = version.is_older(tip)` then later `elif self.is_late_recovery:`, not a `newer_release_exists` local assigned once and then copied into `self.is_late_recovery`. A local earns its place by being read more than once *before* the field exists, or by shortening a genuinely repeated expression; one that duplicates a field it is about to be assigned to is scaffolding, not clarity. Exception: inside a long or hot loop, a local that caches a field read — avoiding a repeated attribute lookup or recomputation every iteration — earns its place even if it mirrors the field.

Prefer a bare `assert` over an `if ...: raise RuntimeError(...)` block for an invariant that should never be violated. The assert message is the explanation, so no comment is needed either — and the message must add what the condition cannot show, namely the value that failed (`f"got [{repo}]"`), not a restatement of the value expected. Avoid framing that only makes sense from somewhere else: "upstream" is meaningful relative to a fork, not inside the canonical repository.

A test is not part of an assert: do not add one whose only content is re-checking the assert. Test behaviour that can plausibly regress, not a guard that fails immediately and loudly by construction.

For script-like / glue / CI code (a sequence of I/O, subprocess and API calls held together by idempotency guards, a report parser fed by a tool, a workflow of side effects), do not write a test that hand-builds the collaborators' output and asserts the code returns it — a mock. Such a test constructs the very input it then checks, so it only pins the current behaviour: it passes by construction on the code as written and stays green through any refactor that keeps the shape, catching no real regression. That is negative value — maintenance weight for a test that never fails when it should. The mock smell: the test assembles a fake payload (a fabricated JSON/JSONL record, a canned API response, a stubbed subprocess result) in the shape the code consumes. If you find yourself writing that fixture, stop.

Instead write a real end-to-end test that exercises the actual path: run the real tool/subprocess so the input is produced, not faked, feed it through the real code, and assert the observable outcome — and confirm it fails before the fix and passes after (revert the fix, watch it go red). Place it where it runs in CI: for ClickHouse, an integration-suite test under `tests/integration`, not a hand-mocked unit under `ci/tests`. Design the assertion so the fix is what makes it pass — e.g. assert on a marker the code path must have carried through, assembled at runtime so it cannot leak in by another route. When adding the assert to an existing test, that test must itself be a real one exercising the path, not a mock you are extending. See the `add-test` skill.

Before writing any test, ask first whether the check can be an assert added where the code already runs — in an existing real test, or in the code itself — rather than a new test that re-creates the setup.

## Moving code

When a refactoring moves methods, choose the destination for each method separately. Put the method in the module whose subject it is, not in the file that the caller already imports: a generic git query goes to the git helper, not to the script that uses it. A framework module (for ClickHouse, `ci/praktika/`) gets only code that does not name the project or its processes, such as sync, backport or release.

## Merging

Do not merge a change until its new code has run at least once. A test that runs the code, a dry-run of the workflow, or a follow-up pull request that uses it are all enough. Green CI alone is not: CI often skips the changed path, for example a release script. Before you say that a pull request is ready to merge, name the run that executed the new code and give its URL. Where no such run exists, propose one.

When a dry run of a pull request's code passes, post `Dry run passed: <run_url>` as an issue-level comment on that pull request, with nothing else in the body. Post nothing for a failed run; report it in chat.
