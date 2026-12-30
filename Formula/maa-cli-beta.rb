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
    root_url "https://github.com/MaaAssistantArknights/homebrew-tap/releases/download/maa-cli-beta-0.8.0-beta.1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f2a7999314bbbd63e5262bb130411cd6566a2ea082b2132e7e9e31e3e01f7480"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f72221db2af6a3c152e546ce85ae046007856f0b310f8238804fb105315ca160"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ea14616c623c4b17460b631a5c6c907931d24542ba632c71a03d708da3aadcb7"
    sha256 cellar: :any,                 arm64_linux:       "f2523d1f0e98436a5d35c11c887450849117ace4da5ba45743266535f25e8428"
    sha256 cellar: :any,                 x86_64_linux:      "be830f6aadb6d0026a60ab5819546c1e8ac8c5769ff90cb58ba1268952afd31e"
  end

  option "without-gix", "Don't build with built-in Git implementation for resource updates"
  option "without-core-installer", "Don't build with core installer"

  depends_on "rust" => :build

  conflicts_with "maa-cli", because: "both provide maa"

  def install
    ENV["CARGO_PROFILE_RELEASE_CODEGEN_UNITS"] = "1"
    ENV["CARGO_PROFILE_RELEASE_LTO"] = "true"
    ENV["CARGO_PROFILE_RELEASE_STRIP"] = "true"
    ENV["MAA_VERSION"] = version.to_s

    features = []
    features += ["gix"] if build.with? "gix"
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
