class PimManager < Formula
  desc "TUI for activating Microsoft PIM assignments"
  homepage "https://github.com/mathwro/pim-manager"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/mathwro/pim-manager/releases/download/v0.6.0/pim-manager_0.6.0_darwin_arm64.tar.gz"
      sha256 "1721f0e9c92f2e3acf7f1ae9747af7a087aa03484453ec14642167d36f697b58"
    end
    on_intel do
      url "https://github.com/mathwro/pim-manager/releases/download/v0.6.0/pim-manager_0.6.0_darwin_amd64.tar.gz"
      sha256 "770e530c59dd27bb7ad30d2c34fdc1f35ee8a33b3f1078728f80ee0aaefd2050"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/mathwro/pim-manager/releases/download/v0.6.0/pim-manager_0.6.0_linux_arm64.tar.gz"
      sha256 "408f3f81901c976782ac8402718cfe2d26a203a7d6b25c7312380b51999d6b98"
    end
    on_intel do
      url "https://github.com/mathwro/pim-manager/releases/download/v0.6.0/pim-manager_0.6.0_linux_amd64.tar.gz"
      sha256 "2662a19a3416b16922e57b3d642b8701b60eec09f29ea90db0aa4ed564604c12"
    end
  end

  def install
    bin.install "pim-manager"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pim-manager --version")
  end
end
