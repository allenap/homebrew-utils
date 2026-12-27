# Notes for agents

## Commit messages and PR titles

Don't use Conventional Commits: no `feat:`, `fix:`, `chore:`, `build(deps):`,
and so on. Instead:

- For a new version of a formula, use `<formula> <version>`, e.g. `withd 0.3.3`.
  This is Homebrew's convention.
- For other changes to one formula, use `<formula>: <what changed>`, e.g.
  `withd: drop stale 0.3.2 bottle block`.
- For anything else, write a plain sentence in the imperative, e.g.
  `Pin GitHub Actions to commit SHAs`.
