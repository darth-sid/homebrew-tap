class DiskExplorer < Formula
  desc "Scan a directory and browse its disk usage as a treemap"
  homepage "https://github.com/darth-sid/disk-explorer"
  url "https://github.com/darth-sid/disk-explorer/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "5d0dbdc74f88dc72ec463e8b0e56ae10d5b6e8c588cbc556081c24fc2f236ef5"
  license "MIT"
  head "https://github.com/darth-sid/disk-explorer.git", branch: "main"

  bottle do
    root_url "https://github.com/darth-sid/homebrew-tap/releases/download/disk-explorer-0.1.0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:   "c6a733864adf075a3abd466428e73bfb0edc4cb0e4e4942bb0d1120bb3f77bd5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "32da1d70828e6afb85a29db60ff51c27ae54209dd952f1beb1eae9bcd9931a9a"
    sha256 cellar: :any,                 x86_64_linux:  "5cad9c5f77c279450d51728b63c1ca6f7e332ddc048b844224d56f94f240c470"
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
