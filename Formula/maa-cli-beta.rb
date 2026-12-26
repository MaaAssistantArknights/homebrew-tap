class MaaCliBeta < Formula
  desc "Command-line tool for MAA (MaaAssistantArknights)"
  homepage "https://github.com/MaaAssistantArknights/maa-cli/"
  url "https://github.com/MaaAssistantArknights/maa-cli/archive/refs/tags/v0.8.0-beta.1.tar.gz"
  sha256 "bb8a25752e2712309eca74c66a524ed65e9ee102b79965be6d24a2e9163bdc1f"
  license "AGPL-3.0-only"

  livecheck do
    url :stable
    regex(/^v?(\d+\.\d+\.\d+(?:-(?:beta|rc)\.\d+)?)$/i)
  end

  bottle do
    root_url "https://github.com/MaaAssistantArknights/homebrew-tap/releases/download/maa-cli-beta-0.7.9"
    sha256 cellar: :any, arm64_golden_gate: "d8adc9e6abbd9eec7a3f2ae2dda4c097e74294552f7b92f9f9ec03a2196246a6"
    sha256 cellar: :any, arm64_tahoe:       "c495a817948e49aed79383cb41dfa04e4831d2b5d93c138edbd439a56b0b86ee"
    sha256 cellar: :any, arm64_sequoia:     "2c248c30fc8e33933e5379bf09922d2e5a0b3bc3778fcaefd8e2177f2b631530"
    sha256 cellar: :any, arm64_linux:       "27df331b4a5cd3ce45fb5db1126faf482e13a7d36f50b47d0af94a0250e411f0"
    sha256 cellar: :any, x86_64_linux:      "b1c8c9c1168f835a351e86210b2312c0e23c4a03457022a6a4afc0d9e4b4a21a"
  end

  option "without-git2", "Don't build with libgit2 resource updater backend"
  option "without-core-installer", "Don't build with core installer"

  depends_on "rust" => :build

  # openssl is always required on Linux
  # while it's only required on macOS when building with git2
  depends_on "openssl@4" if OS.linux? || build.with?("git2")
  uses_from_macos "zlib"

  conflicts_with "maa-cli", because: "both provide maa"

  def install
    ENV["CARGO_PROFILE_RELEASE_CODEGEN_UNITS"] = "1"
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "true"
    ENV["CARGO_PROFILE_RELEASE_STRIP"] = "true"
    ENV["MAA_VERSION"] = version.to_s
    ENV["OPENSSL_DIR"] = formula_opt_prefix("openssl@4") if OS.linux? || build.with?("git2")

    features = []
    features += ["git2", "git2/vendored-libgit2"] if build.with? "git2"
    features += ["core_installer"] if build.with? "core-installer"

    package_path = "crates/maa-cli"

    system "cargo", "install", "--no-default-features",
      "--features", features.join(","), *std_cargo_args(path: package_path)
    {
      bash_completion/"maa"      => "bash",
      zsh_completion/"_maa"      => "zsh",
      fish_completion/"maa.fish" => "fish",
    }.each do |completion, shell|
      completion.write Utils.safe_popen_read({ "MAA_COMPLETE" => shell }, bin/"maa")
    end
  end

  test do
    assert_match "maa #{version}", shell_output("#{bin}/maa --version")
  end
end
