class Withd < Formula
  desc "Run a command in a specific (maybe temporary) directory"
  homepage "https://github.com/allenap/withd"
  url "https://github.com/allenap/withd/archive/refs/tags/v0.3.3.tar.gz"
  sha256 "b3eeffe7079900461f8a659b698f326fdb14b8b60e0b08bc302c1486a1d74e21"
  license "GPL-3.0-or-later"

  head "https://github.com/allenap/withd.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    root_url "https://ghcr.io/v2/allenap/utils"
    rebuild 1
    manifest_sha256 "1025d1d96c1523166bdd76ad7f7ca2bd51771add7f9edc7a5356371b0a08a76e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "781c210a5bd66da5a1283954526a1efd1bed07416c9048dca00a55fcffc1f4fa"
    sha256 cellar: :any,                 x86_64_linux: "2bd0ebb65aae776bcdcf7a07c9b1751c97fdbd735e4f8487c343cac250e535de"
  end

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
    bash_completion.install "completions/withd.bash" => "withd"
  end

  test do
    system "#{bin}/withd", "--help"
    system "#{bin}/withd", "-c", "alice/one", "pwd"
    system "#{bin}/withd", "--create", "bob/one", "pwd"
    system "#{bin}/withd", "-tc", "carol/one.XXXXXX.two", "pwd"
    system "#{bin}/withd", "--temporary", "--create", "dave/one.XXXXXX.two", "pwd"
    system "#{bin}/withd", "-tc", "eve.XXXXXX", "pwd"
    system "#{bin}/withd", "-tc", "", "pwd"
  end
end
