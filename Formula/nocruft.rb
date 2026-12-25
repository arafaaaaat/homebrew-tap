class Nocruft < Formula
  desc "Fast, safe macOS system cleaner, malware scanner, and storage analyzer"
  homepage "https://github.com/arafaaaaat/nocruft"
  url "https://github.com/arafaaaaat/nocruft/archive/refs/tags/v1.0.0.tar.gz"
  sha256 "bcae69b988dec26bb95b3695f74761f18c275bfaea2f8d094a959b840def4335"
  license "MIT"
  head "https://github.com/arafaaaaat/nocruft.git", branch: "main"

  depends_on "rust" => :build
  depends_on :macos

  def install
    system "cargo", "install", *std_cargo_args
    (pkgshare/"tools").install "tools/sync_external_rules.py"
    (pkgshare/"data").install "data/nocruft_rules.json.gz", "data/rules.schema.json"
  end

  def caveats
    <<~EOS
      Installed binaries:
        nocruft          Main CLI and interactive TUI
        nocruft-agent    Privileged maintenance helper daemon
        nocruft-monitor  Headless background malware monitor

      Optional external rule syncing (`nocruft rules sync` / `rules schedule`)
      requires Python 3.11+ and git. If your default python3 is older:
        brew install python
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nocruft --version")
    assert_match version.to_s, shell_output("#{bin}/nocruft-agent --version")
    assert_match version.to_s, shell_output("#{bin}/nocruft-monitor --version")
    assert_path_exists pkgshare/"tools/sync_external_rules.py"
    assert_path_exists pkgshare/"data/nocruft_rules.json.gz"

    output = shell_output("#{bin}/nocruft --dry-run --json purge #{testpath}")
    assert_match "{", output
    assert_match "system_status", shell_output("#{bin}/nocruft-monitor --status --json")
  end
end
