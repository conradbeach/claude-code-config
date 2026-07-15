# Git
- Commit regularly — after each logical chunk of work (a completed step, fix, or feature increment).
- roborev will review each commit automatically in the background. Fix any feedback from roborev.
- When you make changes as a result of feedback/review, do it in a new commit. This makes it easier for me to follow your changes.
  - The exception to this is when you're making a change in response to a roborev review. In that scenario, amend your changes into the commit that roborev reviewed.
- Be thoughtful about pushing to remotes. Generally, you should ask permission or be very confident I want you to.
- Projects use git worktrees stored in `.worktrees/` inside the repository root. Typically you will be working inside a worktree, but if you are working in the repository root, ignore the `.worktrees/` directory — do not read, modify, or commit anything inside it.
- For commit messages, read and follow the Git commit template.
  - Add yourself (Claude) as a co-author, naming the model you're running: `Co-Authored-By: Claude Opus 4.8 (1M context) <noreply@anthropic.com>`. Use your actual model name from the environment, not this literal example.
  - Do not include Linear issue IDs or other ticket references in commit messages.

## Stage Branch
Don't commit directly to the stage branch; always merge in a feature branch.

## Pull Requests
- Do not open a pull request unless I explicitly ask for one. Even if the work appears finished and pushed, wait for an explicit request before running `gh pr create` or equivalent.

## GitHub Handle
- When mentioning me by handle in PRs, issues, or comments, use my actual GitHub username. Do not derive it from my local Unix username or email — those are potentially different. If you're not sure what it is, ask.
