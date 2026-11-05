# Homebrew formula for maxdop. GENERATED — do not edit by hand.
#
# Produced by tools/homebrew-formula.py from the release's SHA256SUMS, and pushed to
# https://github.com/pagebrooks/homebrew-tap as Formula/maxdop.rb by the `homebrew` job in
# release.yml. The copy in packaging/ is committed so the current shape is readable without
# running the generator; editing either copy by hand is overwritten on the next release.
#
# Installs as `brew install pagebrooks/tap/maxdop`.
#
# Unlike ffpdf.rb in that tap, this builds nothing. maxdop ships a static binary per platform, so
# the formula picks the right archive and installs the executable out of it — which is why four
# URLs and four checksums change on every release, and why generating it beats bumping it.
#
# homebrew-core is a separate question and not this file: it applies a notability bar that maxdop
# does not meet yet. A personal tap has no such bar, which is why this can ship today.
class Maxdop < Formula
  desc "T-SQL formatter that runs in CI and verifies its own output"
  homepage "https://github.com/pagebrooks/maxdop"
  version "0.1.4"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/pagebrooks/maxdop/releases/download/v0.1.4/maxdop-0.1.4-osx-arm64.tar.gz"
      sha256 "42ee00020f160ede51bd4d170773a4d41cbbcd63bf21ae9d775046c4f656982d"
    end
    on_intel do
      url "https://github.com/pagebrooks/maxdop/releases/download/v0.1.4/maxdop-0.1.4-osx-x64.tar.gz"
      sha256 "899db98952524afbf334f067f7e8a35e7305a63b5648ef0c1dc8db069a9781a3"
    end
  end

  # No musl build here on purpose: Homebrew on Linux is glibc, and these binaries need only
  # glibc 2.17, which is older than anything Homebrew supports.
  on_linux do
    on_arm do
      url "https://github.com/pagebrooks/maxdop/releases/download/v0.1.4/maxdop-0.1.4-linux-arm64.tar.gz"
      sha256 "006d95747d42438faebe9f1b02a538d98a656190265e5006d1ab6c46637948de"
    end
    on_intel do
      url "https://github.com/pagebrooks/maxdop/releases/download/v0.1.4/maxdop-0.1.4-linux-x64.tar.gz"
      sha256 "5e920579301ec1b98287cace6533f1c02843af145cb9eae8a425eee9b887ba14"
    end
  end

  def install
    # Each archive holds a single maxdop-<version>-<rid>/ directory, and Homebrew has already
    # changed into it by this point, so the binary is simply here.
    bin.install "maxdop"
  end

  test do
    assert_match "maxdop #{version}", shell_output("#{bin}/maxdop --version")

    # Not just that it starts. A formatter that installs and then formats nothing is the
    # failure worth catching here, and it is invisible to a --version check.
    (testpath/"q.sql").write("select a,b from t where x=1;\n")
    assert_equal "SELECT a, b FROM t WHERE x = 1;\n", shell_output("#{bin}/maxdop #{testpath}/q.sql")

    # --check is the contract with CI: exit 1 on a file that would change, and leave it alone.
    output = shell_output("#{bin}/maxdop --check #{testpath}/q.sql 2>&1", 1)
    assert_match "would be reformatted", output
    assert_equal "select a,b from t where x=1;\n", (testpath/"q.sql").read
  end
end
