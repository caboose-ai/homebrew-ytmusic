class Ytmusic < Formula
  desc "Tiny native YouTube Music wrapper for macOS, built from source"
  homepage "https://github.com/caboose-ai/homebrew-ytmusic"
  url "https://github.com/caboose-ai/homebrew-ytmusic/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "8def06708416c447a23de8ee321564ae5c6ab033eadb93f680132a40332e1756"
  license "MIT"
  head "https://github.com/caboose-ai/homebrew-ytmusic.git", branch: "main"

  depends_on macos: :ventura

  def install
    system "bash", "scripts/build-app.sh", "dist"
    prefix.install "dist/YTMusic.app"
  end

  # A real copy, not a symlink: launchers (Raycast, Spotlight) resolve symlinks
  # down to the versioned Cellar folder, which is deleted on every upgrade.
  # Copying into /Applications from a formula is unusual, but this is a personal tap.
  def post_install_steps
    target = Pathname("/Applications/YTMusic.app")
    rm_r(target) if target.exist? || target.symlink?
    cp_r(prefix/"YTMusic.app", target)
  rescue SystemCallError => e
    opoo "Could not copy YTMusic.app into /Applications (#{e.message}). " \
         "Copy it yourself: cp -R #{prefix}/YTMusic.app /Applications/"
  end

  def caveats
    <<~EOS
      YTMusic.app is copied into /Applications on every install and upgrade,
      so Spotlight and Raycast keep working across versions. Quit the app
      before upgrading so the copy can be replaced.
    EOS
  end

  test do
    assert_predicate prefix/"YTMusic.app/Contents/MacOS/YTMusic", :executable?
    system "plutil", "-lint", prefix/"YTMusic.app/Contents/Info.plist"
  end
end
