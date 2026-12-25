{
  description = "Helium Browser for Linux, packaged from the official imputnet/helium-linux tarball";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.05";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      helium = pkgs.stdenv.mkDerivation (finalAttrs: {
        pname = "helium";
        version = "0.23.4.1";

        src = pkgs.fetchurl {
          url = "https://github.com/imputnet/helium-linux/releases/download/${finalAttrs.version}/helium-${finalAttrs.version}-x86_64_linux.tar.xz";
          hash = "sha256-Bez6BMWjKXBGFWr8y3LDli0hCPpG2VZjmeA6dj0/0/o=";
        };

        nativeBuildInputs = [ pkgs.autoPatchelfHook pkgs.makeWrapper ];
        buildInputs = with pkgs; [
          alsa-lib
          at-spi2-atk
          at-spi2-core
          atk
          cairo
          cups
          dbus
          expat
          glib
          gtk3
          libdrm
          libGL
          libxkbcommon
          mesa
          nspr
          nss
          pango
          systemd
          vulkan-loader
          xorg.libX11
          xorg.libXcomposite
          xorg.libXdamage
          xorg.libXext
          xorg.libXfixes
          xorg.libXrandr
          xorg.libxcb
        ];

        # Chromium sandbox helper keeps its setuid expectations upstream;
        # autoPatchelf must not strip it.
        dontStrip = true;
        # Optional Qt integration shims; Helium runs without Qt installed.
        autoPatchelfIgnoreMissingDeps = [
          "libQt5Core.so.5" "libQt5Gui.so.5" "libQt5Widgets.so.5"
          "libQt6Core.so.6" "libQt6Gui.so.6" "libQt6Widgets.so.6"
        ];

        installPhase = ''
          runHook preInstall
          mkdir -p $out/opt/helium $out/bin
          cp -r . $out/opt/helium/
          makeWrapper $out/opt/helium/helium $out/bin/helium \
            --prefix LD_LIBRARY_PATH : ${pkgs.lib.makeLibraryPath finalAttrs.buildInputs}
          if [ -f $out/opt/helium/helium.desktop ]; then
            install -Dm644 $out/opt/helium/helium.desktop $out/share/applications/helium.desktop
          fi
          if [ -f $out/opt/helium/product_logo_256.png ]; then
            install -Dm644 $out/opt/helium/product_logo_256.png $out/share/icons/hicolor/256x256/apps/helium.png
          fi
          runHook postInstall
        '';

        meta = {
          description = "Private, fast and honest Chromium-based web browser by imput";
          homepage = "https://helium.computer";
          # Helium-unique code is GPL-3.0; bundled Chromium/ungoogled-chromium
          # portions keep their BSD-style licenses.
          license = with pkgs.lib.licenses; [ gpl3Only bsd3 ];
          mainProgram = "helium";
          platforms = [ "x86_64-linux" ];
        };
      });
    in
    {
      packages.${system} = {
        inherit helium;
        default = helium;
      };
      apps.${system}.default = {
        type = "app";
        program = "${helium}/bin/helium";
      };
    };
}
