class DiskExplorer < Formula
  desc "Scan a directory and browse its disk usage as a treemap"
  homepage "https://github.com/darth-sid/disk-explorer"
  url "https://github.com/darth-sid/disk-explorer/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "37c785002169fd2fda2f36972437d46f8c5105de80b93843d545b7f2fb79914e"
  license "MIT"
  head "https://github.com/darth-sid/disk-explorer.git", branch: "main"

  bottle do
    root_url "https://github.com/darth-sid/homebrew-tap/releases/download/disk-explorer-0.1.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "8d3b139d6716d7e3fd577bacd8c5b37432a60eb5a8351e94e53ffec0d28791cc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "39fe517e325f24de2f8d89d8ed8fbdd567d751f4a2c5552bf3758ef9ded94131"
    sha256 cellar: :any,                 x86_64_linux:  "4fda91a759c206b1a78a74de8e1fd33d9ac8390456ee4c7bcc6a952e7c12edb8"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/disk-explorer --version")

    mkdir "scan"
    (testpath/"scan/a.txt").write "hello"
    system bin/"disk-explorer", "scan", "--json", "out.json"
    assert_match '"name":"a.txt","kind":"file"', (testpath/"out.json").read
  end
end
