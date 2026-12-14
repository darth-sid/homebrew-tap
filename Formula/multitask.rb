class Multitask < Formula
  desc "Manage coding agents in git worktrees and tmux sessions"
  homepage "https://github.com/darth-sid/multitask"
  url "https://github.com/darth-sid/multitask/archive/refs/tags/v0.5.0.tar.gz"
  sha256 "b01b173d5f2f89ea241ba996263c77f32718db35a0899f9b070f819c1fc07b41"
  license "MIT"
  head "https://github.com/darth-sid/multitask.git", branch: "main"

  bottle do
    root_url "https://github.com/darth-sid/homebrew-tap/releases/download/multitask-0.4.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "acd4948434cba9a42b6767d3d71ebc35eb52d18be7be20165fe9b9d752a6753e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "e9bcd46ebac51fcf946d5974f29462492dde700ba562a1ff7df1317f52ced484"
    sha256 cellar: :any,                 x86_64_linux:  "61506fc5068071ef66efc56078fc9c3897652ce57da03949d0b45a39963f2056"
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
