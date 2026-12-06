class Multitask < Formula
  desc "Manage coding agents in git worktrees and tmux sessions"
  homepage "https://github.com/darth-sid/multitask"
  url "https://github.com/darth-sid/multitask/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "31fa8447fe4a7ee03b364677ebcae7438c572d339fe767016dd9b432898e9dda"
  license "MIT"
  head "https://github.com/darth-sid/multitask.git", branch: "main"

  bottle do
    root_url "https://github.com/darth-sid/homebrew-tap/releases/download/multitask-0.1.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "4a789f3336aabd84a1468c2f56a77f3071cd0292ad20745bac80d14249a961ca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "a0d665c09fa0ac2dfb9401f2439ba7f1ef65da781fb075743db6d9a2ae61e5fe"
    sha256 cellar: :any,                 x86_64_linux:  "cf25913d69a2d1b570955ae2b8cb73948a014760db732954031c8ae5b7b36ff2"
  end

  depends_on "go" => :build
  depends_on "tmux"

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/multitask"
    generate_completions_from_executable(bin/"multitask", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/multitask --version")

    system "git", "init", "--quiet", "repo"
    cd "repo" do
      assert_match "no worktrees yet", shell_output("#{bin}/multitask ls")
    end
  end
end
