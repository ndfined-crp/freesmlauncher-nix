# freesmlauncher-nix

[🇺🇸 English](README.md) · **🇷🇺 Русский**

> Freesm Launcher для Nix — самый «родной» способ запустить [Freesm Launcher],
> форк Prism Launcher, который даёт бесплатный способ играть в Minecraft,
> на NixOS и других Linux-системах.

[Freesm Launcher]: https://github.com/FreesmTeam/FreesmLauncher

[![Platforms](https://img.shields.io/badge/Linux%20%2B%20macOS-x86__64%20and%20aarch64-informational?logo=linux&logoColor=white&style=flat-square)](-)
[![Flake](https://img.shields.io/badge/nix-flake-blueviolet?logo=nixos&logoColor=white&style=flat-square)](https://nixos.wiki/wiki/Flakes)
[![License](https://img.shields.io/badge/license-GPL--3-blue?logo=opensourceinitiative&logoColor=white&style=flat-square)](https://www.gnu.org/licenses/gpl-3.0)
[![Cachix](https://img.shields.io/badge/cachix-freesmlauncher--nix-7c77f8?style=flat-square)](https://app.cachix.org/cache/freesmlauncher-nix)

---

## Чем отличается

Флейк из upstream собирает дерево через `nix-filter` по самому флейку, поэтому
любой коммит в репозиторий упаковки меняет сборку. Здесь же сборка идёт из
**неизменяемого тега релиза** (`fetchFromGitHub`) с зафиксированными версией и
хешем, а единственный submodule upstream подключается отдельным закреплённым
flake-входом.

Пакет разделён на две части: `freesmlauncher-unwrapped` компилирует лаунчер из
исходников и прогоняет полный набор тестов upstream, а `freesmlauncher` добавляет
окружение рантайма — Java, игровые библиотеки, хуки Qt/GTK и нативные файловые
диалоги. Ярлыки, создаваемые внутри лаунчера, указывают на обёртку, а не на
голый бинарник.

CI собирает каждое изменение и загружает результат в
`freesmlauncher-nix.cachix.org`; кэш подключается автоматически при использовании
этого флейка.

## Требования

| Требование                             | Примечание                           |
| -------------------------------------- | ------------------------------------ |
| Nix с включёнными [flakes]             | из коробки работает `nixos-unstable` |
| Linux или macOS · `x86_64` или `aarch64` | другие платформы CI не покрывает   |

Для Intel Mac используется отдельный закреплённый вход
`nixpkgs-26.05-darwin`: `nixos-unstable` (26.11) больше не поддерживает
`x86_64-darwin`.

[flakes]: https://nixos.org/wiki/Flakes

## Быстрый старт

Попробовать без установки:

```console
nix run github:fractal-l/freesmlauncher-nix
```

Сразу откроется Freesm Launcher. После этого его можно либо использовать как
есть, либо добавить в свою систему.

## Использование в конфигурации

Добавьте input в свой флейк и подгоните его `nixpkgs` под свой, чтобы оба корня
шарили одну ревизию:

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

Системная установка (NixOS):

```nix
{ pkgs, inputs, ... }: {
  environment.systemPackages = [
    inputs.freesmlauncher.packages.${pkgs.system}.default
  ];
}
```

Или для пользователя (Home Manager):

```nix
{ pkgs, inputs, ... }: {
  home.packages = [
    inputs.freesmlauncher.packages.${pkgs.system}.default
  ];
}
```

> После `nixos-rebuild switch` или `home-manager switch` запускайте
> **Freesm Launcher**.

Версии Java и дополнительные возможности можно переопределить:

```nix
inputs.freesmlauncher.packages.${pkgs.system}.freesmlauncher.override {
  jdks = with pkgs; [jdk8 jdk17 jdk21];
  controllerSupport = false;
  textToSpeechSupport = false;
}
```

## Кэш, ручная настройка

Описанный выше кэш обычно подхватывается автоматически из `nixConfig`
флейка. Если ваш Nix-демон его игнорирует — настройте сами:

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

**Какие платформы поддерживаются?**
`x86_64-linux`, `aarch64-linux`, `x86_64-darwin` и `aarch64-darwin`.
Сейчас CI собирает только Linux-системы; Darwin-деривации предоставлены и
проверены вычислением, но не собираются в CI.

**Какие версии Java включены?**
JDK 8, 17, 21 и 25 по умолчанию, доступны через `FREESMLAUNCHER_JAVA_PATHS`.
Список меняется через `jdks`.

## Мейнтейнеры

Флейк поддерживает **[fractal](https://github.com/fractal-l)**. Вклад в код и
отчёты о сборках приветствуются.

## Лицензия

FreesmLauncher распространяется под [GPL-3.0-only] его
[авторами](https://github.com/FreesmTeam/FreesmLauncher).

[GPL-3.0-only]: https://www.gnu.org/licenses/gpl-3.0
