# darth-sid/homebrew-tap

Homebrew tap for darth-sid's tools: source formulas in `Formula/<name>.rb`, bottles built
and published by CI. Reference: https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap.

## Working on the tap

- Edit a normal clone of this repo. Never edit brew's copy at
  `$(brew --repository darth-sid/tap)`: brew installs from whatever is checked out there.
- Confirm with the user before pushing to main or opening PRs.

## Workflows

- `tests.yml` (brew test-bot): on PRs, builds, tests and bottles changed formulae on
  macos-26, macos-15 and Linux. On pushes to main, checks syntax and style only.
- `publish.yml` (brew pr-pull): uploads the PR's bottles to a GitHub Release, adds the
  `bottle do` block, pushes to main and closes the PR. Runs automatically after green
  tests on PRs from `bump-` branches in this repo. To run it manually: Actions →
  brew pr-pull → Run workflow, with the PR number and its head SHA.
- `autobump.yml` (brew bump): runs daily or manually; opens `bump-<name>-<version>` PRs
  for new tags. Authenticates as a GitHub App via variable `BREW_COMMIT_CLIENT_ID` and
  secret `BREW_COMMIT_PRIVATE_KEY`.
- Pin actions to a commit SHA with a version comment. Review and merge Dependabot PRs by
  hand.

## Adding a formula

Start after the tool's repo has pushed its first tag.

1. Hash the tarball:
   `curl -sL https://github.com/darth-sid/<repo>/archive/refs/tags/v0.1.0.tar.gz | shasum -a 256`
2. On branch `bump-<name>-0.1.0`, write `Formula/<name>.rb` (or scaffold it with
   `brew create <tarball-url> --tap darth-sid/homebrew-tap`). Go example:
   ```ruby
   class Name < Formula
     desc "One line"
     homepage "https://github.com/darth-sid/<repo>"
     url "https://github.com/darth-sid/<repo>/archive/refs/tags/v0.1.0.tar.gz"
     sha256 "0000000000000000000000000000000000000000000000000000000000000000" # from step 1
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
   Don't add `-s -w` to ldflags (`std_go_args` already does) or write a `bottle do` block
   (publish writes it).
3. Commit as "`<name> 0.1.0 (new formula)`", then test through a throwaway tap cloned from
   this checkout:
   ```sh
   brew tap darth-sid/tap-dev <path-to-this-clone>
   brew trust darth-sid/tap-dev    # first time only
   brew install --build-from-source darth-sid/tap-dev/<name>
   brew test darth-sid/tap-dev/<name>
   brew audit --strict --online darth-sid/tap-dev/<name>
   brew style darth-sid/tap-dev
   brew uninstall <name> && brew untap darth-sid/tap-dev
   ```
   Tell the user if this installs brew's `go`/`rust` or upgrades other packages, and offer
   to uninstall the build dependency afterwards.
4. Push the branch and have the user open the PR.
5. Verify with `brew update && brew install darth-sid/tap/<name>`; it should pour a bottle.

For later versions, tag + push in the tool's repo. If the bump PR goes red, fix the tool
and tag a new patch version. Never move or delete a released tag: the formula's sha256
pins its tarball.

## Gotchas

- Don't set `HOMEBREW_NO_INSTALL_FROM_API`: it clones all of homebrew-core (>1 GB).
- Lint workflows with `brew style`, not plain `actionlint`, which lacks Homebrew's config.
  Use only `vars.*` names it accepts, such as `BREW_COMMIT_CLIENT_ID`.
- Document installs by full name, `brew install darth-sid/tap/<name>`: short names are
  refused until the tap is trusted.
- Before naming a formula, check `brew info --formula <name>` finds nothing.
