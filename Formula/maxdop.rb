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
  version "0.2.0"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "https://github.com/pagebrooks/maxdop/releases/download/v0.2.0/maxdop-0.2.0-osx-arm64.tar.gz"
      sha256 "10efc22b8d1f37ba4488014da13df85ca8317d954e7fde6c0d9d095d518c7d5a"
    end
    on_intel do
      url "https://github.com/pagebrooks/maxdop/releases/download/v0.2.0/maxdop-0.2.0-osx-x64.tar.gz"
      sha256 "b40a13d0cfc3ddd0a0066f77aa6759c4b67e979130abbb3784875047fa1d7075"
    end
  end

  # No musl build here on purpose: Homebrew on Linux is glibc, and these binaries need only
  # glibc 2.17, which is older than anything Homebrew supports.
  on_linux do
    on_arm do
      url "https://github.com/pagebrooks/maxdop/releases/download/v0.2.0/maxdop-0.2.0-linux-arm64.tar.gz"
      sha256 "bd80bcfb6fb207c0d3fcb1d2038b4f71bad9d9c81b6148dfd6a39570d062233c"
    end
    on_intel do
      url "https://github.com/pagebrooks/maxdop/releases/download/v0.2.0/maxdop-0.2.0-linux-x64.tar.gz"
      sha256 "1e9e761b47fb4f9176cb0176d159aee60acea9ecd440f2a0b085336cd1061454"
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
