class Aislop < Formula
  desc "Scan your code for AI slop"
  homepage "https://scanaislop.com"
  url "https://registry.npmjs.org/aislop/-/aislop-0.27.0.tgz"
  sha256 "43936479cd52a414fb43d78d9d43b10228438187c1e4ddfa7ad2c15a71d88ab5"
  license "MIT"

  depends_on "golangci-lint"
  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    ENV["AISLOP_NO_TELEMETRY"] = "1"
    assert_match version.to_s, shell_output("#{bin}/aislop --version")
    assert_match "aislop scan", shell_output("#{bin}/aislop --help")
    assert_predicate formula_opt_bin("golangci-lint")/"golangci-lint", :executable?
    (testpath/"example.py").write("import os\nanswer = 42\n")
    assert_match "ruff/F401", shell_output("#{bin}/aislop scan . --json", 1)
    system bin/"aislop", "fix", testpath
    assert_equal "answer = 42", (testpath/"example.py").read.strip
    assert_equal 100, JSON.parse(shell_output("#{bin}/aislop scan . --json")).fetch("score")
  end
end
