# Working on the formulae in this tap

- [How to Create and Maintain a Tap](https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap)
- [Formula Cookbook](https://docs.brew.sh/Formula-Cookbook)
- [RubyDoc `Formula`](https://rubydoc.brew.sh/Formula)

## Which PRs can I merge?

A PR that changes a formula must not be merged with the button: its bottles
would never be published, and `brew install` would then fail with a 404. A PR
that changes no formula has no bottles to publish, so merging it is fine.

| Kind of PR | What to do |
|---|---|
| Dependabot (workflow files only) | Merge with the button once CI is green. |
| `bump-<formula>-<version>`, opened by `livecheck` or by hand | **Don't merge it.** Press **Approve and run** on the test-bot run if asked; the automation publishes the bottles, pushes to `master`, and closes the PR. |
| Other formula changes, on a branch not named `bump-*` | Apply the _pr-pull_ label instead of merging. |

Merged a formula change with the button by mistake? See
[Recovery](#recovery-if-bottles-didnt-get-published).

## Example: `withd`

### Creating the formula

```bash
# Create the formula.
brew create --rust --tap allenap/utils https://github.com/allenap/withd/archive/refs/tags/v0.2.3.tar.gz
# Check that it installs okay.
brew install allenap/utils/withd
# Run the tests in the formula.
brew test allenap/utils/withd
# Test for adherence to Homebrew house style.
brew audit --new --strict --online --tap allenap/utils withd
```

### Checking in later on

```bash
# `livecheck` knows how to find newer versions on GitHub, for example.
brew livecheck --tap allenap/utils withd
```

### Updating the formula

There may be a better way to do this, a more automated way, but this works.

Get the new source code tarball URL and plug it in here:

```bash
curl --location https://github.com/allenap/withd/archive/refs/tags/v0.3.1.tar.gz \
    | shasum -a 256 -b | cut -swf 1 | pbcopy
```

The new SHA-256 checksum is now in your clipboard. Next:

- Update the `url` and `sha256` fields in the formula.
- Commit the changes, push the branch, and open a new PR.
- Wait for CI to pass – or, at least, yield errors that you can fix or ignore.
- Merging and bottle publishing are automatic for version bumps:
  - **Automated bumps** opened by the `livecheck` workflow use a `bump-*`
    branch. Once the bottles are built, _brew test-bot_ dispatches _brew pr-pull_
    itself, which pulls the freshly-built bottles, inserts/updates the `bottle`
    stanzas, pushes to `master`, closes the PR, and deletes the branch. There is
    nothing to remember and no label to set.
  - **Manual bumps**: name your branch `bump-<formula>-<version>` to get the same
    automatic handling, or apply the _pr-pull_ label to the PR to trigger the
    release workflow before merging.

One wrinkle worth knowing, because it will bite again elsewhere: the PR that
`livecheck` opens does not start further workflows by itself. Events raised by
the default `GITHUB_TOKEN` are suppressed, so that workflows cannot set each
other off endlessly, and `workflow_dispatch` and `repository_dispatch` are the
only exceptions to that. It is why _brew pr-pull_ is now dispatched explicitly
rather than hung off a `workflow_run` or a label – both of which are suppressed,
and silently. It is probably also why you have to press **Approve and run** on
the test-bot run for an automated bump; once you do, the rest follows on its own.

That's all; that should be it.

### Recovery: if bottles didn't get published

If a PR was merged without the release workflow running – e.g. it was merged with
the button on a branch not named `bump-*` – the bottles may have been built but
never pushed to ghcr, and `brew install` will then 404 on the missing bottle. To
recover:

1. Go to **Actions → brew pr-pull → Run workflow**.
2. Enter the PR number and click **Run workflow**.

This re-runs `brew pr-pull` for that PR, pulling the already-built bottle
artifacts (CI keeps them for 90 days) and pushing the updated formula to
`master`.

After 90 days the artifacts are gone and this no longer works. Instead, open a
PR on a `bump-*` branch that deletes the formula's stale `bottle do` block, and
let the automation take it from there: CI builds fresh bottles and publishes
them as for any bump. [#22](https://github.com/allenap/homebrew-utils/pull/22)
did this for `withd` 0.3.3.
