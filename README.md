# helium-nix

Helium Browser (Chromium-based, by imput) packaged for Nix from the
**official** Linux binary tarball published at
<https://github.com/imputnet/helium-linux/releases> (also linked from
<https://helium.computer>).

- Version: 0.23.4.1 (x86_64)
- Source: `helium-0.23.4.1-x86_64_linux.tar.xz`, sha256 verified against
  the GitHub release asset digest.
- License: Helium-unique code GPL-3.0; bundled Chromium /
  ungoogled-chromium portions keep their BSD-style licenses.
- Upstream also ships AppImage, .deb and Fedora COPR builds; the tarball
  is the cleanest fit for Nix (`fetchurl` + `autoPatchelfHook`).

```sh
nix run . -- --version
nix build .#helium
```

Note: upstream states packaging not listed in their README is not
officially maintained. This flake is unofficial.
