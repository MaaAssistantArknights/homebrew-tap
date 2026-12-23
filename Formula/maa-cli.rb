class MaaCli < Formula
  desc "Command-line tool for MAA (MaaAssistantArknights)"
  homepage "https://github.com/MaaAssistantArknights/maa-cli/"
  url "https://github.com/MaaAssistantArknights/maa-cli/archive/refs/tags/v0.7.9.tar.gz"
  sha256 "69efcf0a3206a5f0ec24599f69d59decdd1b017c4d951e3948e83b0f9b0f63a0"
  license "AGPL-3.0-only"

  livecheck do
    url :stable
    regex(/^v?(\d+\.\d+\.\d+)$/i)
  end

  bottle do
    root_url "https://github.com/MaaAssistantArknights/homebrew-tap/releases/download/maa-cli-0.7.9"
    sha256 cellar: :any, arm64_golden_gate: "a9fe9dd5a4e03e9a681d448c49c3daea8a69ddd6a22955f6a94fef28d57109d0"
    sha256 cellar: :any, arm64_tahoe:       "56f92464f8f307c0e779f3e5c3c13813edc7119a710680cc900df74e79bc5aa6"
    sha256 cellar: :any, arm64_sequoia:     "8c0e865a595989f4e6f6c424b529e1484656794e5b04f0e037018fc1d4fb99e1"
    sha256 cellar: :any, arm64_linux:       "ed8bb5a3461860365148bcdfaec47fec1f3a3de6cc2a5a4545924e33d3e4e7ed"
    sha256 cellar: :any, x86_64_linux:      "2b73e8d98a2d85c6ee16ea6ba32888e5c77137bf0ec6532a48c0341b14d5d25f"
  end

  option "without-git2", "Don't build with libgit2 resource updater backend"
  option "without-core-installer", "Don't build with core installer"

  depends_on "rust" => :build

  # openssl is always required on Linux
  # while it's only required on macOS when building with git2
  depends_on "openssl@4" if OS.linux? || build.with?("git2")

  uses_from_macos "zlib"

  conflicts_with "maa-cli-beta", because: "both provide maa"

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
