class DiskExplorer < Formula
  desc "Scan a directory and browse its disk usage as a treemap"
  homepage "https://github.com/darth-sid/disk-explorer"
  url "https://github.com/darth-sid/disk-explorer/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "5d0dbdc74f88dc72ec463e8b0e56ae10d5b6e8c588cbc556081c24fc2f236ef5"
  license "MIT"
  head "https://github.com/darth-sid/disk-explorer.git", branch: "main"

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
