class Multitask < Formula
  desc "Manage coding agents in git worktrees and tmux sessions"
  homepage "https://github.com/darth-sid/multitask"
  url "https://github.com/darth-sid/multitask/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "9cd65e38a679d65364ae2eee71a1b42a40e113162034aa3c5fa66a74d5f75d80"
  license "MIT"
  head "https://github.com/darth-sid/multitask.git", branch: "main"

  bottle do
    root_url "https://github.com/darth-sid/homebrew-tap/releases/download/multitask-0.2.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "eca1c42258ae2000f8597deeea22ec72fd75ce5e42e24cb081ab3cf888ae254b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "906befd2f0e077ca8cfa6e4fc216af547629f7eec6907d8bcaa96c6e50cb2f19"
    sha256 cellar: :any,                 x86_64_linux:  "9ac48cd5f2ca218ab6e8ef3e3365371de3ca118dab63d80e1c36f2ee954e9dbf"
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
