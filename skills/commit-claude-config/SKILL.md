---
name: commit-claude-config
description: Review the uncommitted changes in ~/.claude (prompts, skills, scripts, settings), check each one for secrets and internal values, group them into commits, and push them to main of the public leshikus/claude repository after the user approves the plan. Use when asked to commit, clean up or push the pending ~/.claude changes.
---

# commit-claude-config

`~/.claude` is a clone of the public repository `leshikus/claude`. Commits go straight to `main`, with no branch and no pull request.

## Steps

1. Run `git -C ~/.claude status --short` and `git -C ~/.claude diff` (with `--cached` too). Read every new file in full; do not judge an untracked file by its name.
2. Check each change for content that must not be published. Stop and report the file and line if you find one; do not commit it:
   - a secret: a token, a key, a password, a credential string;
   - an internal value: an account or instance ID, an SSM parameter path, a bucket or function name, a private hostname;
   - a script that takes such a value as a default instead of as a parameter or an environment variable (see `## Scripts` in `prompts/generic.md`).
3. Check that the change still holds: a skill or prompt that names a file, function, flag or command names one that exists. Report a stale reference; do not silently fix it.
4. Group the changes into commits, one subject per commit: one skill, one prompt rule, one script and its catalog line. A new script and its line in `prompts/scripts-catalog.md` go in the same commit.
5. Show the plan in chat: for each commit, the files, a one-line summary of the change and the commit subject. Give the findings of steps 2 and 3 before the plan. Wait for the user's approval; commit nothing before it.
6. After approval, commit each group:
   - `--author="Alexei Fedotov <alexei.fedotov@gmail.com>"`;
   - a signed commit, never `--no-gpg-sign`. If signing fails, rebuild `GNUPGHOME` on `/tmp` with the recipe in the `git-commit-gpgsign-hang` memory and commit with `GNUPGHOME=/tmp/ghome`;
   - the subject in the imperative, and the `Co-Authored-By` line from the attribution reminder.
7. Push with `git push "https://x-access-token:$(gh auth token)@github.com/leshikus/claude.git" HEAD:main`. If the push is rejected as non-fast-forward, run `git pull --no-rebase` and push again; never force.
8. Report the commit hashes and what stays uncommitted, with the reason.
