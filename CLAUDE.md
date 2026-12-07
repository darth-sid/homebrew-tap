# darth-sid/homebrew-tap

Homebrew tap for darth-sid's command-line tools: users install with
`brew install darth-sid/tap/<name>`.

**Stack:** Homebrew formulae (Ruby DSL) in `Formula/`; GitHub Actions running brew
test-bot, pr-pull and bump; bottles hosted on this repo's GitHub Releases.
Reference: https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap.

## Commands

Hash a tool's release tarball:

```sh
curl -sL https://github.com/darth-sid/<repo>/archive/refs/tags/vX.Y.Z.tar.gz | shasum -a 256
```

Test a formula from this checkout through a throwaway tap (it clones the checked-out
branch, so commit first):

```sh
brew tap darth-sid/tap-dev <path-to-this-clone>
brew trust darth-sid/tap-dev    # first time only
brew install --build-from-source darth-sid/tap-dev/<name>
brew test darth-sid/tap-dev/<name>
brew audit --strict --online darth-sid/tap-dev/<name>
brew style darth-sid/tap-dev    # formulae and workflows
brew uninstall <name> && brew untap darth-sid/tap-dev
```

## Architecture

- `Formula/<name>.rb`: one source formula per tool; publish adds its `bottle do` block.
- `.github/workflows/tests.yml` (brew test-bot): on PRs, builds, tests and bottles changed
  formulae on macos-26, macos-15 and Linux; on pushes to main, checks syntax and style only.
- `.github/workflows/publish.yml` (brew pr-pull): uploads a PR's bottles to a GitHub
  Release, adds the `bottle do` block, pushes to main and closes the PR. Runs automatically
  after green tests on PRs from `bump-` branches in this repo, or manually from Actions with
  a PR number and head SHA.
- `.github/workflows/autobump.yml` (brew bump): daily or manual; opens
  `bump-<name>-<version>` PRs for new tags. Authenticates as a GitHub App via repo variable
  `BREW_COMMIT_CLIENT_ID` and secret `BREW_COMMIT_PRIVATE_KEY`.
- `.github/dependabot.yml`: opens PRs bumping pinned action versions.

## Style & conventions

- Formula template (Go):
  ```ruby
  class Name < Formula
    desc "One line"
    homepage "https://github.com/darth-sid/<repo>"
    url "https://github.com/darth-sid/<repo>/archive/refs/tags/v0.1.0.tar.gz"
    sha256 "0000000000000000000000000000000000000000000000000000000000000000" # tarball hash
    license "MIT"
    head "https://github.com/darth-sid/<repo>.git", branch: "main"

    depends_on "go" => :build

    def install
      system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/<name>"
    end

    test do
      assert_match version.to_s, shell_output("#{bin}/<name> --version")
      # plus one offline check of real behaviour
    end
  end
  ```
  Rust: `depends_on "rust" => :build` and `system "cargo", "install", *std_cargo_args`.
  `brew create <tarball-url> --tap darth-sid/homebrew-tap` scaffolds one.
- Don't add `-s -w` to ldflags (`std_go_args` already does) or write a `bottle do` block
  (publish writes it).
- New formula: branch `bump-<name>-<version>`, commit "`<name> <version> (new formula)`".
- Pin actions to a commit SHA with a version comment.
- Document installs by full name, `brew install darth-sid/tap/<name>`: short names are
  refused until the tap is trusted.

## Workflow & gotchas

- Edit a normal clone of this repo, never brew's copy at
  `$(brew --repository darth-sid/tap)`: brew installs from whatever is checked out there.
- Adding a tool: its repo pushes its first tag → hash the tarball → write the formula on a
  `bump-` branch → test locally (Commands) → push the branch and open a PR → tests build
  bottles and publish lands it → verify `brew update && brew install darth-sid/tap/<name>`
  pours a bottle.
- Later versions need nothing here: the tool's tag triggers autobump. A red bump PR means
  nothing shipped; fix the tool and tag a new patch version.
- Never move or delete a released tag: the formula's sha256 pins its tarball.
- Before naming a formula, check `brew info --formula <name>` finds nothing: a name shared
  with homebrew-core can't be installed alongside it.
- Local source builds install brew's `go`/`rust` and may upgrade runtime dependencies; tell
  the user and offer to uninstall the build dependency afterwards.
- Don't set `HOMEBREW_NO_INSTALL_FROM_API`: it clones all of homebrew-core (>1 GB).
- Lint workflows with `brew style`, not plain `actionlint`, which lacks Homebrew's config;
  it rejects `vars.*` names it doesn't know, so keep `BREW_COMMIT_CLIENT_ID`.
- Review and merge Dependabot PRs by hand; they don't auto-publish.
- Publish closes PRs as "Closed", not "Merged": it pushes rewritten commits to main.

## Decisions

- Source formulas with bottles, not casks — open-source CLIs build from source anywhere,
  and bottles aren't quarantined by Gatekeeper, so unsigned binaries just run.
- Publishing is automatic for green `bump-` PRs from this repo — the tool's tag is the
  release decision; only the user and the app can create branches here, and forks and
  Dependabot never qualify.
- Autobump authenticates as a GitHub App, not a PAT or `GITHUB_TOKEN` — PRs from
  `GITHUB_TOKEN` don't trigger tests, and app tokens are minted per run, so nothing expires.
- macos-15 is in the test matrix alongside macos-26 — bottles only serve their macOS version
  or newer, so Sequoia users would otherwise build from source.
- The editing clone is separate from brew's copy — edits in brew's copy change what brew
  installs and can break `brew update`.
