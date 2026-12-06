class Multitask < Formula
  desc "Manage coding agents in git worktrees and tmux sessions"
  homepage "https://github.com/darth-sid/multitask"
  url "https://github.com/darth-sid/multitask/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "31fa8447fe4a7ee03b364677ebcae7438c572d339fe767016dd9b432898e9dda"
  license "MIT"
  head "https://github.com/darth-sid/multitask.git", branch: "main"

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
