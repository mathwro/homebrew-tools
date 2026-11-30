class Azc < Formula
  desc "Fast subscription context switcher for Azure CLI"
  homepage "https://github.com/mathwro/azc"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/mathwro/azc/releases/download/v0.7.0/azc_0.7.0_darwin_arm64.tar.gz"
      sha256 "012e8d4c3e1bbaa7e26cbda2f41a0d6b8f3b89c8e08f1a54e64edaf99b1999d8"
    end
    on_intel do
      url "https://github.com/mathwro/azc/releases/download/v0.7.0/azc_0.7.0_darwin_amd64.tar.gz"
      sha256 "fba7766e00e5b27d7288d4c757b3e65fded28b18abe5da9ca69afd1131c327aa"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/mathwro/azc/releases/download/v0.7.0/azc_0.7.0_linux_arm64.tar.gz"
      sha256 "4dbcfcfcff3a676607bf1914106e0aea060717f695fe1fa9f55e60466bbcab88"
    end
    on_intel do
      url "https://github.com/mathwro/azc/releases/download/v0.7.0/azc_0.7.0_linux_amd64.tar.gz"
      sha256 "dc76aac94b0a99a6efc537408e858af0a6210b5f6bbe62086189197746ad9e99"
    end
  end

  def install
    bin.install "azc"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/azc --version")
  end
end
