class Scaffold < Formula
  desc "Create projects from built-in or personal templates"
  homepage "https://github.com/mathwro/scaffold"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/mathwro/scaffold/releases/download/v0.1.0/scaffold_0.1.0_darwin_arm64.tar.gz"
      sha256 "2de1f43781424f1acf9e50e013eea77a3da2ffc03bb84c37ac30cf75d84b99f3"
    end
    on_intel do
      url "https://github.com/mathwro/scaffold/releases/download/v0.1.0/scaffold_0.1.0_darwin_amd64.tar.gz"
      sha256 "94614b15bc233ec9e0d5e31d0faddbcd6e24ef6ab705e88ff6c9d23a0cc05e47"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/mathwro/scaffold/releases/download/v0.1.0/scaffold_0.1.0_linux_arm64.tar.gz"
      sha256 "41255f022fda795c4d93a0667fa10939e548bc9e974fd252c370ee16c5a3da87"
    end
    on_intel do
      url "https://github.com/mathwro/scaffold/releases/download/v0.1.0/scaffold_0.1.0_linux_amd64.tar.gz"
      sha256 "c85a4a28cba469b53581cbcb33222072c91fbee08b6d4c2ba09a230ef9c3a320"
    end
  end

  def install
    bin.install "scaffold"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/scaffold --version")
  end
end
