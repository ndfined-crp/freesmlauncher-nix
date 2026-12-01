# freesmlauncher-nix

**🇺🇸 English** · [🇷🇺 Русский](README.ru.md)

> Freesm Launcher for Nix — a first-class way to run [Freesm Launcher], a
> Prism Launcher fork aimed to provide a free way to play Minecraft, on NixOS
> and other Linux distributions.

[Freesm Launcher]: https://github.com/FreesmTeam/FreesmLauncher

[![Platforms](https://img.shields.io/badge/Linux%20%2B%20macOS-x86__64%20and%20aarch64-informational?logo=linux&logoColor=white&style=flat-square)](-)
[![Flake](https://img.shields.io/badge/nix-flake-blueviolet?logo=nixos&logoColor=white&style=flat-square)](https://nixos.wiki/wiki/Flakes)
[![License](https://img.shields.io/badge/license-GPL--3-blue?logo=opensourceinitiative&logoColor=white&style=flat-square)](https://www.gnu.org/licenses/gpl-3.0)
[![Cachix](https://img.shields.io/badge/cachix-freesmlauncher--nix-7c77f8?style=flat-square)](https://app.cachix.org/cache/freesmlauncher-nix)

---

## What makes it different

Upstream's flake sources its tree through `nix-filter` over the flake itself,
so any commit to the packaging repo changes the build. This one instead builds
from an **immutable release tag** (`fetchFromGitHub`) with a pinned version and
hash, and takes the only upstream submodule as a separate, pinned flake input.

The package is split in two: `freesmlauncher-unwrapped` compiles the launcher
from source and runs the full upstream test suite, while `freesmlauncher` adds
the runtime environment — bundled Java, game libraries, Qt/GTK hooks and
native file dialogs. Instance shortcuts created inside the launcher point at
the wrapper, not at the bare binary.

CI builds every change and pushes the result to `freesmlauncher-nix.cachix.org`;
the cache is enabled automatically when this flake is used.

## Requirements

| Requirement                            | Notes                                 |
| -------------------------------------- | ------------------------------------- |
| Nix with [flakes] enabled              | `nixos-unstable` works out of the box |
| Linux or macOS · `x86_64` or `aarch64` | other platforms are not covered by CI |

Intel Macs use a separate pinned `nixpkgs-26.05-darwin` input, because
`nixos-unstable` (26.11) no longer supports `x86_64-darwin`.

[flakes]: https://nixos.org/wiki/Flakes

## Quick start

Give it a spin without installing anything:

```console
nix run github:fractal-l/freesmlauncher-nix
```

Freesm Launcher will open right away. From here you can either use it as is,
or add it to your system.

## Using it in a configuration

Add the input to your flake and let its `nixpkgs` follow yours, so both roots
share the same revision:

```nix
{
  inputs = {
    freesmlauncher = {
      url = "github:fractal-l/freesmlauncher-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };
}
```

Install it system-wide (NixOS):

```nix
{ pkgs, inputs, ... }: {
  environment.systemPackages = [
    inputs.freesmlauncher.packages.${pkgs.system}.default
  ];
}
```

Or per user (Home Manager):

```nix
{ pkgs, inputs, ... }: {
  home.packages = [
    inputs.freesmlauncher.packages.${pkgs.system}.default
  ];
}
```

> After `nixos-rebuild switch` or `home-manager switch`, launch
> **Freesm Launcher**.

Bundled Java versions and optional features can be overridden:

```nix
inputs.freesmlauncher.packages.${pkgs.system}.freesmlauncher.override {
  jdks = with pkgs; [jdk8 jdk17 jdk21];
  controllerSupport = false;
  textToSpeechSupport = false;
}
```

## Binary cache, manual setup

The cache listed above is normally picked up from the flake's `nixConfig`.
If your Nix daemon ignores it, set it up yourself:

```nix
nix = {
  settings = {
    substituters = [
      "https://cache.nixos.org"
      "https://freesmlauncher-nix.cachix.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "freesmlauncher-nix.cachix.org-1:nsRIbz74zh54nqjYmHSTrCrAYX731hKK3dmAY6plXiM="
    ];
  };
};
```

## FAQ

**Which platforms are supported?**
`x86_64-linux`, `aarch64-linux`, `x86_64-darwin` and `aarch64-darwin`.
CI currently builds the Linux systems; macOS derivations are provided
and evaluated, but not built in CI.

**Which Java versions are bundled?**
JDK 8, 17, 21 and 25 by default, exposed via `FREESMLAUNCHER_JAVA_PATHS`.
Override `jdks` to change the list.

## Maintainers

This flake is maintained by **[fractal](https://github.com/fractal-l)**.
Contributions and build reports are welcome.

## License

FreesmLauncher is distributed under [GPL-3.0-only] by
[its authors](https://github.com/FreesmTeam/FreesmLauncher).

[GPL-3.0-only]: https://www.gnu.org/licenses/gpl-3.0
