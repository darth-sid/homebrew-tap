# darth-sid/homebrew-tap

Homebrew tap for darth-sid's tools: source formulas (`Formula/<name>.rb`) with bottles.
After a tool's first release, releasing is only tag + push in its own repo; everything
here is automated. Reference: https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap.

## Working on the tap

- Edit a normal clone of this repo, never brew's copy at `$(brew --repository darth-sid/tap)`:
  brew installs from whatever is checked out there, and local changes there break
  `brew update`. Brew's copy syncs from GitHub on its own.
- Confirm with the user before pushing to main or opening PRs; they are learning this flow.

## Workflows

- `tests.yml` (brew test-bot): on PRs, builds and tests each changed formula on
  macos-26, macos-15 and Linux and saves the bottles; on pushes to main, only checks
  syntax and style. Bottles are per macOS version and serve that version or newer, so
  macos-15 covers Sequoia users; older or Intel Macs build from source.
- `publish.yml` (brew pr-pull): uploads a PR's bottles to a GitHub Release, adds the
  `bottle do` block, pushes to main and closes the PR (shown "Closed", not "Merged",
  because commits are rewritten). Runs automatically after green tests on PRs from
  `bump-` branches in this repo (not forks, not Dependabot), passing the tested head SHA
  so a PR changed after testing fails instead of publishing. Manual run: Actions →
  brew pr-pull, with the PR number and its head SHA.
- `autobump.yml` (brew bump): daily (or run manually); finds newer tags via livecheck and
  opens `bump-<name>-<version>` PRs. Authenticates as a GitHub App (variable
  `BREW_COMMIT_CLIENT_ID`, secret `BREW_COMMIT_PRIVATE_KEY`) because PRs opened with
  `GITHUB_TOKEN` don't trigger other workflows. App tokens are minted per run; nothing
  to rotate.
- Actions are pinned to commit SHAs with a version comment; keep that style. Dependabot
  PRs bump them and are reviewed and merged by hand.

## Adding a formula

Needs a tagged release in the tool's repo first (the tarball only exists once the tag is
pushed).

1. Hash the tarball:
   `curl -sL https://github.com/darth-sid/<repo>/archive/refs/tags/v0.1.0.tar.gz | shasum -a 256`
2. On branch `bump-<name>-0.1.0`, write `Formula/<name>.rb` (`brew create <tarball-url>
   --tap darth-sid/homebrew-tap` can scaffold one). Go example:
   ```ruby
   class Name < Formula
     desc "One line"
     homepage "https://github.com/darth-sid/<repo>"
     url "https://github.com/darth-sid/<repo>/archive/refs/tags/v0.1.0.tar.gz"
     sha256 "<from step 1>"
     license "MIT"
     head "https://github.com/darth-sid/<repo>.git", branch: "main"

     depends_on "go" => :build

     def install
       system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/<name>"
     end

     test do
       assert_match version.to_s, shell_output("#{bin}/<name> --version")
       # plus one real behaviour check, no network or services
     end
   end
   ```
   Rust: `depends_on "rust" => :build` and `system "cargo", "install", *std_cargo_args`.
   `std_go_args` already adds `-s -w`. Don't write a `bottle do` block; publish adds it.
3. Commit ("`<name> 0.1.0 (new formula)`") and test through a throwaway tap cloned from
   this checkout (it clones the checked-out branch), leaving brew's real copy alone:
   ```sh
   brew tap darth-sid/tap-dev <path-to-this-clone>
   brew trust darth-sid/tap-dev    # once; kept per source folder across untaps
   brew install --build-from-source darth-sid/tap-dev/<name>
   brew test darth-sid/tap-dev/<name>
   brew audit --strict --online darth-sid/tap-dev/<name>
   brew style darth-sid/tap-dev
   brew uninstall <name> && brew untap darth-sid/tap-dev
   ```
   Source builds install brew's `go`/`rust` and may upgrade runtime dependencies; tell the
   user and offer to uninstall the build dependency afterwards.
4. Push the branch; the user opens the PR. Tests build bottles, publish lands it.
5. Verify: `brew update && brew install darth-sid/tap/<name>` pours a bottle.

Later versions need nothing here: autobump opens the PR after the tool's next tag. A red
PR means nothing shipped; fix the tool and tag a new patch version. Released tags must
never move: the formula's sha256 pins the tarball.

## Gotchas

- Never set `HOMEBREW_NO_INSTALL_FROM_API` when testing: it clones all of homebrew-core
  (>1 GB).
- `brew style` lints workflows with Homebrew's actionlint config, which rejects unknown
  `vars.*` names (`BREW_COMMIT_CLIENT_ID` is a known one). Plain `actionlint` won't catch it.
- Tap trust (brew 7): non-official formulae only load if trusted. Installing by full name
  (`brew install darth-sid/tap/<name>`) trusts that formula; short names after `brew tap`
  are refused until `brew trust`. Document installs by full name.
- A formula named like a homebrew-core one can't be installed alongside it; check with
  `brew info --formula <name>` before choosing a name.
