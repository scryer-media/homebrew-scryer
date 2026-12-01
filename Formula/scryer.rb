class Scryer < Formula
  desc "Self-hosted media acquisition and management platform"
  homepage "https://github.com/scryer-media/scryer"
  version "0.23.3"
  license "MIT"

  def install_support_files
    (pkgshare/"config.env.example").write <<~EOS
      # Homebrew-managed Scryer service overrides.
      SCRYER_BIND=127.0.0.1:8686
    EOS

    (libexec/"scryer-service").write <<~SH
      #!/bin/sh
      CONFIG_FILE="#{etc}/scryer/config.env"

      if [ -f "$CONFIG_FILE" ]; then
        set -a
        . "$CONFIG_FILE"
        set +a
      fi

      SCRYER_PACKAGE=homebrew
      export SCRYER_PACKAGE

      exec "#{opt_bin}/scryer" --data-dir "#{var}/scryer" "$@"
    SH

    chmod 0755, libexec/"scryer-service"
  end

  on_macos do
    on_arm do
      url "https://github.com/scryer-media/scryer/releases/download/scryer-v0.23.3/scryer-darwin-arm64-portable.tar.gz"
      sha256 "2e949b1e14b979fba3075bcc4f85143f3a9aecdd64dabdecc39e68d53135afb2"
    end

    on_intel do
      url "https://github.com/scryer-media/scryer/releases/download/scryer-v0.23.3/scryer-darwin-x86_64-portable.tar.gz"
      sha256 "e407cf420c7a0d1747810acd5708cab25a1fb6ea9ee317c746d4098336d92fcd"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/scryer-media/scryer/releases/download/scryer-v0.23.3/scryer-linux-arm64-portable.tar.gz"
      sha256 "a8690c2f32bcc1e908853fe85f5aae2446c3196e30fc35fc6c02a3a66fd58761"
    end

    on_intel do
      url "https://github.com/scryer-media/scryer/releases/download/scryer-v0.23.3/scryer-linux-x86_64-portable.tar.gz"
      sha256 "7d6509859e80a0eadd55eeacac9378ac4a555cfd89f7ef7073acac1d61161f0d"
    end
  end

  def install
    bin.install "scryer"
    install_support_files

    config_dir = etc/"scryer"
    config_dir.mkpath
    (var/"scryer").mkpath
    (var/"log").mkpath
    config_file = config_dir/"config.env"
    unless config_file.exist?
      config_file.write <<~EOS
        SCRYER_BIND=127.0.0.1:8686
      EOS
    end
  end

  def caveats
    <<~EOS
      Edit #{etc}/scryer/config.env to customize the Homebrew-managed service,
      then restart it with:
        brew services restart scryer
    EOS
  end

  service do
    run [opt_libexec/"scryer-service"]
    keep_alive true
    log_path var/"log/scryer.log"
    error_log_path var/"log/scryer.log"
  end

  test do
    assert_match "scryer", shell_output("#{bin}/scryer --version")
  end
end
