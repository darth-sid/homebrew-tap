class Multitask < Formula
  desc "Manage coding agents in git worktrees and tmux sessions"
  homepage "https://github.com/darth-sid/multitask"
  url "https://github.com/darth-sid/multitask/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "bfdb5be5c3bf3a51a880885a44e3d94949146e122a0f344c7a9d1abfb05b8701"
  license "MIT"
  head "https://github.com/darth-sid/multitask.git", branch: "main"

  bottle do
    root_url "https://github.com/darth-sid/homebrew-tap/releases/download/multitask-0.3.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "46d34aacffc2cb0f84cb54ffb6950cc33779b4ed5c43ded6167f588b81350e92"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "2e6647254db41f4ad37369152bb6aec179597f43365fcee64b2d2ff51149bd4a"
    sha256 cellar: :any,                 x86_64_linux:  "c2913ba561bd59bc4e773fdb25c4f553ad81c407950eb8bc36920641d6640b9a"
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
