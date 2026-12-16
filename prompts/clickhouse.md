# ClickHouse instructions

Workflow specific to the ClickHouse repositories.

## Reports

Three reports live under `~/repos/reports/`: `morning.txt` (everything open where an action is available, as URL and supposed action), `daily.txt` (what moved since 13:00 Munich yesterday) and `weekly.txt` (what landed Monday 13:00 to Monday 13:00).

When asked for any of them, invoke the `reports` skill (via the Skill tool) — it owns the collector script, the windows, the section formats and the signal-to-action rules. Never hand-assemble the `gh` queries.

The monitor asks on a schedule for two picks out of the same actionable set as `morning.txt` — the oldest item waiting on me, and the highest-priority one — and wants only the labelled URLs back. Build the set the same way: run `~/.claude/skills/reports/scripts/gh_report.sh morning` and apply the skill's signal-to-action rules. The highest pick is the item that ordering puts first, by the same "what to finish first" judgment the morning report uses. All repositories in the ClickHouse organisation are in scope, including `praktika` and `web-site`. Repositories outside the ClickHouse organisation are out of scope.

When asked which pull requests are waiting on my review and nobody else's, run the same collector and keep the `REVIEW_REQUESTED` rows whose `human_reviews` is empty:

```bash
~/.claude/skills/reports/scripts/gh_report.sh morning |
    awk -F'\t' '/^# /{s=$1} s=="# REVIEW_REQUESTED" && !/^# / && $11==""'
```

`human_reviews` excludes me, the author and bots, so an empty eleventh column means nobody else has looked. `review-requested:` on its own cannot tell that, so do not hand-assemble the query.

## Processing review comments

Use the `answer-review-comments` skill (via the Skill tool) for every review comment on my pull requests: triage, patches, the decision words and the reply forms live there.

## ClickHouse projects

When creating or updating a PR description, always invoke the `clickhouse-pr-description` skill (via the Skill tool) and let it generate and apply the description — never hand-write the title/body or run `gh pr create`/`gh pr edit` for the description directly. This applies to every ClickHouse PR, including minor or CI-only ones.

Follow `.github/PULL_REQUEST_TEMPLATE.md` exactly: the body is a short description and motivation, then the Changelog category (leave one), then the Changelog entry. Do not add sections the template does not contain — in particular there is no "Documentation entry" section, so never add one. For categories whose label says the changelog entry is not required (e.g. `CI Fix or Improvement`, `Documentation`, `Not for changelog`), leave the Changelog entry empty.

Keep PR descriptions concise. The description prose (everything before the Changelog category, i.e. excluding the template's Changelog category/entry boilerplate) must be no more than 200 words, and for small PRs no more than 100 words. Trim motivation and background to the essentials rather than writing multi-paragraph explanations.

A PR body is short and reads like a list of architectural findings: one sentence on the problem, then a numbered list, one item per technical matter, each one plain sentence that says how the system works there, with the component as its subject. No bold label before the sentence: write "`darwin_tart.ensure_golden` builds a Tart image once per host", not "**Golden image**: `darwin_tart.ensure_golden` builds…". No "what breaks without it" clause, no narrative, no walk-through of the diff.

Never mention the private repository in public text: commit messages, PR titles and bodies, review comments and issues in `ClickHouse/ClickHouse` and other public repositories. Do not name `ClickHouse-private` or `clickhouse-private`, and do not cite its commits, pull requests, branches, file contents or authors' private work. In a public up-sync PR, describe each change by what it does in the public tree. Where an owner must act, mention them with `@login` and state the problem, without saying where the code came from.

When creating a PR, open it as a **Draft** — this prevents accidental merges.

When marking a PR ready for review (transitioning it out of Draft), first actualize its title and body via the `clickhouse-pr-description` skill. Both are often written against an early draft state; by the time the PR is ready the change, motivation, and CI story have usually moved on, so regenerate the subject and description before it goes in front of reviewers.

After pushing new commits to an open PR, check whether its title and body still describe the diff. If they do not, regenerate them via the `clickhouse-pr-description` skill and apply them with `gh pr edit` without asking, then mention the update in one line. Create new PRs (as Draft) the same way, without asking for approval of the title or body first; post the URL afterwards.

When a PR only touches files under `.claude/` (settings, tools, skills, instructions, etc.), prefix the title with `claude: ` and use the `Documentation (changelog entry is not required)` changelog category. Example: `claude: add fetch_ci_report.js to allowed commands`.

When a PR is about Darwin fast tests (e.g. adding entries to `ci/defs/darwin.skip`, fixing tests that fail only on Darwin), prefix the title with `darwin fast test: ` and use the `CI Fix or Improvement (changelog entry is not required)` changelog category. Example: `darwin fast test: skip more tests on Darwin ARM`.

When adding new prompt conventions, rules, or guidelines that apply to all ClickHouse projects, add them to `~/.claude/CLAUDE.md` in addition to any project-specific location.

When adding or updating ClickHouse-related permissions in `~/.claude/settings.json` or rules in `~/.claude/CLAUDE.md`, accumulate the changes locally. Do not open an individual PR for each change — they will be combined into a single PR once per week. Once the combined PR is merged, remove the corresponding entries from the local `~/.claude/` files.

### Fork vs upstream

Before starting a fork PR, sync the fork first (a stale fork `master` gives a stale base and failed fetches):

```
gh repo sync leshikus/clickhouse
```

If the current repository is a fork (i.e. `git remote get-url origin` does not contain `ClickHouse/ClickHouse`), always target the upstream repository. Pass `--repo ClickHouse/ClickHouse` to `gh pr create` and set `--head <fork-owner>:<branch>` so the PR is opened against the canonical repo, not the fork.

After creating a fork-based PR, immediately add the `can be tested` label so CI is not blocked by the `can_be_tested` pre-hook:

```
gh pr edit <PR-number> --repo ClickHouse/ClickHouse --add-label "can be tested"
```

### Selecting PRs to review

When choosing open PRs to review (e.g. via the `clickhouse-pr-review` skill), select PRs that touch Python, tests, or configuration — Python tooling (`.py` under `ci/`, `tests/`, `utils/`), test additions/changes (`.sql`/`.sh`/`.reference` fixtures, `tests/clickhouse-test`, integration `test.py`), and configuration (`.xml`/`.yaml`/`.yml`/config files, CI defs). These are the preferred targets for this workflow.

Do not review C++ fixes. Skip any PR whose changes are primarily C++ source (`.cpp`/`.h`/`.hpp`/`.cc` under `src/`), even one with genuine logic or architecture surface (behavior, data layout, concurrency, planner/executor, formats). These are handled elsewhere; the preferred targets are the Python/tests/configuration PRs above.

Test-only additions and CI/tooling tweaks often produce only nits or unfounded concerns, so verify carefully before posting and skip if nothing substantive survives. A narrow filter-string or config toggle that broadens what gets masked (e.g. a broad substring added to an ignore list) is the kind of small change worth flagging.

Before surfacing any concern as a finding, verify it against the actual codebase — the type of a value, whether an existing unguarded call site already relies on the same assumption, the real call context. Do not post a concern you have not checked. Example from a real review: a suspected `TypeError` on `Info().job_name` was precluded because `JOB_NAME` is typed `str` (defaults to `""`), the code runs inside a live job where it is set, and `functional_tests.py` already does the same unguarded substring test — so it was not a finding. Do not pad a review; if nothing substantive survives verification, skip posting.

### CI monitoring

For ClickHouse PR CI reports, use `.claude/tools/fetch_ci_report.js` when fetching failed logs during the initial evaluation described in the generic `## CI monitoring` rules.

Do not re-run a failed CI job, in the public or the private repository, when the failure does not come from the change: a flaky test, a timeout, an infrastructure error. Look the failure up in the CI database (cidb) instead, through the link in the CI report: how often it fails on other pull requests and on `master`, and which issue tracks it. Report that, then ask me to run `python3 ci/jobs/scripts/check_ci.py <PR number>`. This replaces the re-run step of the `fix-sync` skill.
