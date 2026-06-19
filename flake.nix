{
  description = "labwc - A Wayland compositor based on wlroots";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";

    # wlroots 0.20 — matches labwc 0.20.1 subproject pin
    wlroots-src = {
      url = "https://gitlab.freedesktop.org/wlroots/wlroots.git?ref=refs/heads/0.20";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, flake-utils, wlroots-src }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        lib = pkgs.lib;

        # Build wlroots-0.20 from source (nixpkgs doesn't ship this version).
        wlroots = pkgs.meson.stdenv.mkDerivation {
          pname = "wlroots";
          version = "0.20";
          src = wlroots-src;

          nativeBuildInputs = with pkgs; [
            meson
            ninja
            pkg-config
            wayland-protocols
          ];

          buildInputs = with pkgs; [
            wayland
            libdrm
            libinput
            libxkbcommon
            mesa        # EGL/GLESv2
            pixman
            libxcb
            xcbutilerrors
          ];

          mesonFlags = [
            "-Dexamples=false"
            "-Dxwayland=enabled"
            "-Dbackends=libinput,drm"
            "-Drenderers=gles2,vulkan"
          ];

          meta.platforms = lib.platforms.linux;
        };
      in {
        packages.default = pkgs.meson.stdenv.mkDerivation {
          pname = "labwc";
          version = "0.20.1";
          src = self;

          nativeBuildInputs = with pkgs; [
            meson
            ninja
            pkg-config
            scdoc
            wayland-protocols
          ];

          buildInputs = with pkgs; [
            wlroots
            wayland
            libxkbcommon
            libxml2
            glib
            cairo
            pango
            libinput
            pixman
            libpng
            librsvg
            libdrm
            libxcb
            xcbutilwm
          ];

          mesonFlags = [
            "-Dxwayland=enabled"
            "-Dsvg=enabled"
            "-Dicon=enabled"
            "-Dman-pages=enabled"
            "-Dnls=enabled"
            "-Dsystemd-session=disabled"
          ];

          meta = with lib; {
            description = "A Wayland compositor based on wlroots";
            longDescription = ''
              labwc is a wlroots-based Wayland compositor with a strong
              focus on simplicity, readability and transparency.
            '';
            homepage = "https://labwc.github.io/";
            license = licenses.gpl2Only;
            platforms = platforms.linux;
            maintainers = [ ];
          };
        };

        devShells.default = pkgs.mkShell {
          inputsFrom = [ self.packages.${system}.default ];
          packages = with pkgs; [
            clang-tools
            gdb
            valgrind
            perf
          ];
        };
      });
}
