class Scryer < Formula
  desc "Self-hosted media acquisition and management platform"
  homepage "https://github.com/scryer-media/scryer"
  version "0.23.2"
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
      url "https://github.com/scryer-media/scryer/releases/download/scryer-v0.23.2/scryer-darwin-arm64-portable.tar.gz"
      sha256 "9550084cb3803b76d2e54527e234607403e22b54ae5a9b6ee8d9078e115cc834"
    end

    on_intel do
      url "https://github.com/scryer-media/scryer/releases/download/scryer-v0.23.2/scryer-darwin-x86_64-portable.tar.gz"
      sha256 "774c183ea901691bd2fd6defcdfe8449b7c74cf4fe56ede6cf82e8d9fe4f1cc2"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/scryer-media/scryer/releases/download/scryer-v0.23.2/scryer-linux-arm64-portable.tar.gz"
      sha256 "d1ae1cea5c0b3244bf989504aeea0ef6dcc7211fd2f010f56d154c924b06536d"
    end

    on_intel do
      url "https://github.com/scryer-media/scryer/releases/download/scryer-v0.23.2/scryer-linux-x86_64-portable.tar.gz"
      sha256 "db81d6aa45af8ee08f6b7d18f952372a64000e24e7e810438a4c14ac253cde77"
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
