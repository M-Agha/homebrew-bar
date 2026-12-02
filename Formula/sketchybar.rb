# typed: false
# frozen_string_literal: true

# SketchyBar at FelixKratz/SketchyBar commit 527f407d, the head of PR #892:
# on macOS 27 a top bar is lifted above the auto-hidden menu bar's invisible
# window, so clicks reach it on a notched screen. It is v2.24.1 plus the
# upstream commits merged since (#875-#878) and #892's three. Once a release
# carries #892, go back to felixkratz/formulae/sketchybar and retire this tap.
#
# felixkratz/formulae's formula, with these changes: the url and sha256 name
# that commit, the version says it is a later build of 2.24.1, there is no
# head, the man pages are left out (they came from an unpinned download), and
# so are the caveats (an example config) and the build for macOS before 11.
class Sketchybar < Formula
  env :std
  desc "Custom macOS statusbar with shell plugin, interaction and graph support"
  homepage "https://github.com/FelixKratz/SketchyBar"
  url "https://github.com/FelixKratz/SketchyBar/archive/527f407d40f3364366e34914a4b5a1950ace1feb.tar.gz"
  version "2.24.1.post1"
  sha256 "58ced69b031f2e09dea398e296e625a662e1849374fcd2acf170964fa4ef3a43"
  license "GPL-3.0-only"

  def install
    ENV.delete("CFLAGS")
    ENV.delete("LDFLAGS")
    ENV.delete("CXXFLAGS")
    (var/"log/sketchybar").mkpath
    system "make"
    system "codesign", "--force", "-s", "-", "#{buildpath}/bin/sketchybar"
    bin.install "#{buildpath}/bin/sketchybar"
    (pkgshare/"examples").install "#{buildpath}/sketchybarrc"
    (pkgshare/"examples").install "#{buildpath}/plugins/"
  end

  service do
    run "#{opt_bin}/sketchybar"
    environment_variables PATH: std_service_path_env, LANG: "en_US.UTF-8"
    keep_alive true
    process_type :interactive
    log_path "#{var}/log/sketchybar/sketchybar.out.log"
    error_log_path "#{var}/log/sketchybar/sketchybar.err.log"
  end

  test do
    assert_match "sketchybar-v2.24.1", shell_output("#{bin}/sketchybar --version")
  end
end
