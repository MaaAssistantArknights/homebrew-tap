class MaaCliBeta < Formula
  desc "Command-line tool for MAA (MaaAssistantArknights)"
  homepage "https://github.com/MaaAssistantArknights/maa-cli/"
  url "https://github.com/MaaAssistantArknights/maa-cli/archive/refs/tags/v0.8.0-beta.3.tar.gz"
  sha256 "4e58fa50093f2ec2fc2253836e7e10d3c7d98a43f91ebaa92b0347e95f9360d8"
  license "AGPL-3.0-only"

  livecheck do
    url :stable
    regex(/^v?(\d+\.\d+\.\d+(?:-(?:beta|rc)\.\d+)?)$/i)
  end

  bottle do
    root_url "https://github.com/MaaAssistantArknights/homebrew-tap/releases/download/maa-cli-beta-0.8.0-beta.3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9db9a5978f80d7619a77be7b579a4daffe51190a1487c5d006a1064873e577b0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "302bda591f6109cc331cf31761d6affa171f726bf6ab59c03a97c8d51128aefe"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "735a99cec333ef1719226f3518bd37cc8a8e191b0ed45796b08e2423d6618c80"
    sha256 cellar: :any,                 arm64_linux:       "ccc4d1f90362e41678e7fd6c1e6c0ffea38282113f1da71ea81dc21b378d0c78"
    sha256 cellar: :any,                 x86_64_linux:      "a4a31d25ada72f68134dfc4a71b6a72d1b56e001302bf16d7295ae5a1688f5f9"
  end

  option "without-core-installer", "Don't build with core installer"

  depends_on "rust" => :build

  conflicts_with "maa-cli", because: "both provide maa"

  def install
    ENV["CARGO_PROFILE_RELEASE_CODEGEN_UNITS"] = "1"
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "true"
    ENV["CARGO_PROFILE_RELEASE_STRIP"] = "true"
    ENV["MAA_VERSION"] = version.to_s

    args = ["--no-default-features"]
    args += ["--features", "core_installer"] if build.with? "core-installer"
    system "cargo", "install", *args, *std_cargo_args(path: "crates/maa-cli")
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
