# Dendritic Architecture Guide for AI Agents

Welcome to the dendritic NixOS configuration repository. This document serves as the authoritative specification and operating manual for any AI agent or developer maintaining or modifying this system.

---

## 1. Architectural Philosophy: The Dendritic Pattern

Traditional NixOS configurations often suffer from **host-centric fragmentation** and **matrix proliferation**:
- System settings (`nixos/`) and user dotfiles (`home-manager/`) are split into disjoint directories.
- Hosts configure themselves by toggling flat booleans in `settings.nix`, requiring hundreds of lines of glue logic in `default.nix` files.
- Adding a feature requires editing multiple separate files across system modules, home modules, and host configs.

The **dendritic pattern** (from Greek *dendron* = tree) reorganizes the codebase into an organic, hierarchical tree of concerns:

1. **Feature-Centric Organization**:
   Code is structured around *what a feature does* (e.g., `gui/browser`, `shell/nushell`, `gui/theme`), not *where it runs* or *which tool evaluates it*.
2. **Co-located Configurations**:
   A single module file contains everything needed for a feature:
   - External dependencies (`flake-file.inputs`)
   - System-level settings (`nixos` / `environment.systemPackages`, etc.)
   - User-level environment (`home-manager.users.<user> = { ... };`)
   - Fully implicit tree discovery via `import-tree` (no manual `imports = [ ... ]` needed)
3. **Tree-Structured Composition**:
   Modules form a hierarchical tree under the `features` namespace (`core`, `services`, `shell`, `gui`, `compat`, `server`). Enabling a parent node can automatically activate its children according to canonical defaults, while still permitting fine-grained subtree selection.
4. **Automatic Discovery & Minimal Entry Points**:
   All modules in `./modules/` are recursively imported via `inputs.import-tree`. Entry points like `flake.nix` contain no manual list of module paths and can be regenerated declaratively using `flake-file`.

---

## 2. Tree Hierarchy & Directory Layout

```
features
 ├── core                  # Base system bootstrap
 │    ├── nix              # Nix daemon, flakes, caches, gc
 │    ├── users            # User accounts, ssh keys, groups
 │    ├── locale           # Timezone, locale, i18n
 │    ├── boot             # Bootloader, initrd, kernel
 │    └── hardware         # Hardware traits (mobile, touchscreen, slow, etc.)
 ├── services              # System daemons & network services (not full server stacks)
 │    ├── tailscale        # Tailscale mesh VPN daemon & exit-node
 │    ├── openssh          # OpenSSH daemon
 │    ├── waypipe          # Remote Wayland application streaming
 │    ├── weylus           # Touchscreen tablet mirror & stylus input
 │    └── usbip            # USB-over-IP daemon
 ├── shell                 # Terminal environments
 │    ├── nushell          # Nushell shell, modules, scripts
 │    ├── starship         # Starship prompt
 │    ├── git              # Git config, credentials, LFS
 │    ├── ranger           # Terminal file manager
 │    ├── scripts          # Categorized CLI utilities (media, dev, hardware, documents)
 │    └── utils            # CLI package sets (modernCli, fun, nettools)
 ├── gui                   # Graphical environment
 │    ├── desktop          # Compositors & desktop environments
 │    │    ├── driftwm     # DriftWM compositor, desktop package & noctalia shell
 │    │    └── plasma      # KDE Plasma 6
 │    ├── greeter          # Display manager (sddm / greetd / regreet)
 │    ├── theme            # Stylix theming engine (core, wallpaper, font)
 │    ├── apps             # Desktop applications
 │    │    ├── browser     # Ungoogled Chromium & categorized webapps
 │    │    ├── editors     # VSCode, JetBrains (dynamic per lang), LibreOffice & PDF
 │    │    ├── social      # Discord, Telegram, Signal, Teams, Zapfast
 │    │    └── tools       # Dolphin, Konsole, OBS, MIME associations
 │    └── dev              # Workstation developer toolchains & environments
 │         ├── programming # Languages (rust, go, node, kotlin)
 │         ├── python      # Python stacks (dataScience, AI/CUDA, utils)
 │         ├── arduino     # Arduino IDE & board udev rules
 │         ├── documents   # LaTeX & Typst
 │         ├── threed      # Blender, OrcaSlicer, FreeCAD, OpenSCAD
 │         └── android     # Android SDK, adb, udev rules & scrcpy
 ├── compat                # Compatibility, containerization & virtualization
 │    ├── wine             # Wine compatibility layer & declarative registry styling
 │    ├── distrobox        # Distrobox containers
 │    ├── waydroid         # Waydroid Android container emulation
 │    ├── podman           # Podman rootless container runtime & docker-compat
 │    └── kvm              # QEMU / KVM virtualization & virt-manager
 └── server                # Server daemons & network sharing
      └── samba            # Samba network file sharing
```

---

## 3. Anatomy of a Dendritic Module

Every module in `./modules/` is automatically discovered by `import-tree`. **Never declare manual `imports = [ ... ]`**. Here is the canonical anatomy:

```nix
{ config, lib, pkgs, inputs, ... }:
let
  cfg = config.features.gui.apps.browser;
in
{
  # ─────────────────────────────────────────────────────────────────────────────
  # 1. Co-located Flake Inputs (Managed by flake-file)
  # ─────────────────────────────────────────────────────────────────────────────
  # Any input required solely by this feature is declared right here.
  # Run `./flake` to regenerate root flake.nix. Note: `flake-file` lives
  # inside `config` (mkMerge), never as a bare top-level attribute.
  config = lib.mkMerge [
    {
      flake-file.inputs = {
        webicons = {
          url = "github:C10udburst/webicons-nix";
          inputs.nixpkgs.follows = "nixpkgs";
        };
      };
    }

  # ─────────────────────────────────────────────────────────────────────────────
  # 2. Dendritic Option Definitions (Imports are 100% implicit via import-tree)
  # ─────────────────────────────────────────────────────────────────────────────
  options.features.gui.apps.browser = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
    };
    extraFlags = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
    };
    extraCliFlags = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
    };
  };

  # ─────────────────────────────────────────────────────────────────────────────
  # 3. System (NixOS) and User (Home Manager) Configuration
  # ─────────────────────────────────────────────────────────────────────────────
  config = lib.mkIf cfg.enable {
    # System-level NixOS policies
    environment.etc."chromium/policies/managed/GroupPolicy.json".text = builtins.toJSON {
      PasswordManagerEnabled = false;
      SpellcheckEnabled = true;
    };

    # User-level Home Manager browser + MIME bindings
    home-manager.users.cloudburst = {
      programs.chromium = {
        enable = true;
        package = pkgs.ungoogled-chromium.override { enableWideVine = true; };
      };
      xdg.mimeApps.defaultApplications = {
        "text/html" = "chromium-browser.desktop";
        "x-scheme-handler/http" = "chromium-browser.desktop";
        "x-scheme-handler/https" = "chromium-browser.desktop";
      };
    };
    })
  ];
}
```

And in a child submodule, such as `./apps/office.nix`:

```nix
{ config, lib, pkgs, inputs, ... }:
let
  cfg = config.features.gui.apps.browser.apps.office;
  icons = inputs.webicons.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  # No manual imports required! Discovered automatically by import-tree.
  options.features.gui.apps.browser.apps.office = lib.mkOption {
    type = lib.types.bool;
    default = false;
  };

  config = lib.mkIf cfg {
    environment.systemPackages = [
      (pkgs.makeDesktopItem {
        name = "webapp-google-docs";
        desktopName = "Google Docs";
        exec = "chromium --app=https://docs.google.com/document";
        icon = icons.google-docs;
      })
    ];
  };
}
```

---

## 4. Activation Rules, Defaults & Gating Semantics

Every feature in the dendritic configuration tree is governed by strict parent-child gating and canonical defaults:

### The Fundamental Rule: Gating + `features-full.nix` Defaults
1. **If Parent is `false` (`parent.enable == false`)**:
   - **All child submodules are `false`**. A disabled branch never activates any of its descendants.
2. **If Parent is `true` (`parent.enable == true`)**:
   - Submodules do **NOT** blindly cascade to `true`.
   - Instead, each child submodule adopts its **canonical default value**!
3. **Explicit Host Overrides**:
   - Specifying an explicit boolean (e.g. `compat.podman.enable = true;` or `gui.apps.tools.dolphin = false;`) takes highest precedence over the canonical default.
4. **Overrides parent flags**:
   - If a host explicitly sets `parent.enable = false;`, but `parent.child.enable = true;`, the child should be **`true`**. The host's explicit override takes precedence over the parent gating.

Do NOT manually modify the features-full.nix file, configure the defaults within the working modules, then verify correct defaults by executing `./features` to regenerate features-full.nix and read it.

### Concrete Examples

#### Example 1: Enabling `gui.apps.social`
In `features-full.nix`, `social` is defined with:
```nix
social = {
  enable = true;
  discord = true;
  telegram = true;
  signal = true;
  zapfast = true;
};
```
- If `gui.apps.social.enable = false;`, all social apps (discord, telegram, signal, zapfast) are **`false`**.
- If `gui.apps.social.enable = true;`, `discord`, `telegram`, `signal`, and `zapfast` default to **`true`**.

#### Example 2: Enabling `compat`
In `features-full.nix`, `compat` is defined with:
```nix
compat = {
  enable = true;
  wine = false;
  distrobox = false;
  waydroid = false;
  podman = {
    enable = false;
    dockerCompat = true;
  };
  kvm = false;
};
```
- Setting `compat = true;` (or `compat.enable = true;`) enables the compatibility subsystem, but its heavy runtime children (`wine`, `distrobox`, `waydroid`, `podman.enable`, `kvm`) default to **`false`**.
- To activate Podman, the host explicitly declares `compat.podman.enable = true;`. When enabled, `dockerCompat` defaults to **`true`**.

#### Example 3: Enabling `gui.dev`
- If a host sets `gui.dev.enable = true;`:
  - `python.enable` defaults to **`true`**, while `programming.enable`, `arduino.enable`, `threed.enable`, `documents.latex`, and `android.enable` default to **`false`**.
  - Child tool options inside `python` (`dataScience`, `ai`, `utils`) default to **`false`**.

### How This Works in Modules
Modules coordinate this via conditional defaults referencing the parent node's enable option:
- **Nodes with children or other config flags** define an attribute set containing `enable`:
  ```nix
  options.features.<path>.enable = lib.mkOption {
    type = lib.types.bool;
    default = config.features.<parent>.enable && canonicalDefault;
  };
  ```
- **Bare options without any extras** are defined directly on the path:
  ```nix
  options.features.<path> = lib.mkOption {
    type = lib.types.bool;
    default = config.features.<parent>.enable && canonicalDefault;
  };
  ```
- Modules receive common helpers as a first-class module argument: `{ config, lib, pkgs, helpers, ... }:` (e.g. `helpers.render`, `helpers.cleanColors`, `helpers.associatePackage`, `helpers.resolveImage`).

---

## 5. Tooling & Workflow: `flake-file` and `import-tree`

### Automatic Module Discovery (`import-tree`)
- The root flake evaluates `(inputs.import-tree ./modules)`.
- Every `.nix` file inside `modules/` is imported automatically.
- The filter (see `lib/import-tree.nix`) is literally `andNot (hasInfix "/_") (hasSuffix ".nix")`, matched against the path relative to the imported root: **only** `.nix` files are ever imported, and **any** path component starting with `_` prunes the whole subtree.
- **Convention**: Auxiliary content that is NOT a NixOS module (templates, scripts, Python packages, assets) sits under an `_`-prefixed file or folder. Prefixing the folder is enough: files inside it, and any folder below it, may be **normally named** (`_config/main.py`, `_config/gateways/groq.py`). Use a `_`-prefixed *file* for single stray helpers (`_helpers.nix`, `_wallpaper.glsl`).
- Trap: a `.nix` file inside a `_`-prefixed folder is silently **not** imported. Keep such folders free of NixOS modules.
- An `_`-prefixed folder may be referenced as a store path: `${./_config}/main.py` copies the whole tree (required when a script imports its sibling modules), while `${./_config/main.py}` copies that single file only and breaks sibling imports.

### Regenerating `flake.nix` (`flake-file`)
Never manually edit the inputs in `flake.nix`. When adding or changing a flake input:
1. Declare the input in the relevant module:
   ```nix
   flake-file.inputs.noctalia = {
     url = "github:noctalia-dev/noctalia";
     inputs.nixpkgs.follows = "nixpkgs";
   };
   ```
2. Run the generator script (the flake itself exposes no `write-flake` output):
   ```bash
   ./flake
   ```

### Module Scaffolding Helper (`./mkmodule`)
To accelerate creating new dendritic modules and avoid manual boilerplate writing or typos in directory nesting:
```bash
./mkmodule features.gui.apps.browser
# Outputs: modules/gui/apps/browser/default.nix
```
- **Normalizes Path**: Strips `features.` or `config.features.` prefixes.
- **Creates Interim Folders**: Automatically runs `mkdir -p` for all missing parent directories.
- **Scaffolds Boilerplate**: Emits a valid module with inputs/arguments, options under `options.features.<path>`, and conditional `config` block.
- **Prints Output Path**: Returns the relative file path to `stdout` for chaining into tools or editors.

---

## 6. Standard Host Architecture: The 4-File Pattern

Each host directory under `hosts/<hostname>/` is organized into four distinct files, ensuring clear separation of concerns:

1. **`hardware-configuration.nix`** *(Autogenerated)*:
   - Generated by `nixos-generate-config`.
   - Contains raw hardware scan: detected kernel modules, CPU microcode, and root filesystem mounts.
   - Should never be manually cluttered with user applications or services.

2. **`home-manager.nix`** *(Tiny Skeleton File)*:
   - The user-level Home Manager entry point for the primary user.
   - Sets `home.stateVersion = "26.05";` and contains only machine-unique user overrides if any.
   - All actual dotfiles, packages, and desktop tools are automatically injected into this user profile by the dendritic dispatcher from active `features.*` submodules.

3. **`configuration.nix`** *(NixOS Plumbing)*:
   - The standard NixOS system entry point.
   - Imports:
     - `./hardware-configuration.nix`
     - `./features.nix` (the dendritic feature tree)
     - `inputs.home-manager.nixosModules.default`
     - Any machine-specific hardware flakes (e.g. `nixos-hardware`)
   - Configures host-specific essentials: `networking.hostName`, `system.stateVersion`, machine-specific disk mounts (e.g. `/mnt/dane`), and hardware quirks (such as MPTCP or proprietary drivers).

4. **`features.nix`** *(Pure Dendritic Configuration)*:
   - Contains the entire feature tree declaration (`features = { ... };`).
   - Purely declarative toggles for features, cascading theming, desktop options, webapps, development toolchains, and servers.

---

## 6.5 Cache Workers (`hosts/cache/`)

The CI binary cache is not a single host but a set of **per-domain workers**
that build in parallel and publish to one shared GHCR OCI cache. This is a
CI-only construct and intentionally departs from the 4-file host pattern.

```
hosts/cache/
 ├── _base/                 # shared skeleton, NOT a worker (_ prefix = skipped)
 │    ├── configuration.nix # imports hardware + home-manager, sets stateVersion
 │    ├── hardware-configuration.nix
 │    └── home-manager.nix
 ├── core/                  # bare-minimum baseline every device inherits
 │    ├── configuration.nix # imports ../_base/configuration.nix + ./features.nix
 │    └── features.nix
 ├── boot/  desktop/  server/  apps/  threed/  dev/   # one dir per worker
 └── ...                    # adding a dir here adds a `cache-<name>` host + matrix job
```

- **Discovery is automatic**: `outputs.nix` turns every `hosts/cache/<name>`
  directory (except `_`-prefixed ones) into a `nixosConfigurations.cache-<name>`.
  To add a worker, create `hosts/cache/<name>/{configuration,features}.nix` —
  no `outputs.nix` edit needed.
- **Each worker is lean**: its `features.nix` enables only its own domain and
  switches off the rest (`gui.enable`, `shell.utils.llm.enable`, etc.) so it
  builds a small closure. The shared base lives in `_base/`.
- **CI ordering** (`.github/workflows/build-and-cache.yml`): `core` builds first
  as its own job so the parallel workers can substitute its paths; every other
  worker then runs as a matrix job; a final `publish-index` job merges each
  worker's index fragment into the single `cache-index` manifest (parallel
  workers must not race on that manifest). The reusable per-worker pipeline is
  `.github/workflows/cache-worker.yml`.
- **`gc-cache.yml` and `flakevuln.yml`** iterate over all `cache-*` workers,
  not a single `cache` host.

---

## 7. Rules & Best Practices for Future Agents

1. **Dry-Run Rule (Crucial)**:
   Never run commands that modify the host system state (`nixos-rebuild switch`, etc.). The human operator will review and apply configurations. Agents may only perform syntax checks and dry runs:
   ```bash
   nix flake check
   nixos-rebuild dry-run --flake .#cloudburst-desktop
   ```
2. **Co-locate Related Assets**:
   Keep templates, icons, and shell scripts close to the module that uses them:
   ```
    modules/gui/desktop/driftwm/
    ├── default.nix
    ├── desktop.nix
    ├── noctalia.nix
    └── _wallpaper.glsl
   ```
3. **Custom CLI Utilities**:
   Per repository instructions, small custom CLI utilities belong in `scripts/` (or `modules/shell/scripts/`) and must be exposed as packages in `default.nix`.
4. **No SpecialArgs Proliferation**:
   Do not pass arbitrary variables down through `specialArgs` or `extraSpecialArgs`. Everything is accessible via `config.features.<branch>.<node>`.
5. **Verify Options Before Recommending**:
   Always verify NixOS option names against `search.nixos.org/options` or via `nix eval`. Avoid hallucinating non-existent options.
6. **No Redundant Option Descriptions**:
   Do NOT add `description = "..."` attributes to dendritic options or module stubs. Keep options clean, minimal, and free of redundant docstrings.
7. **No Manual Module Imports**:
   Never declare `imports = [ ... ]` in module files under `./modules/`. `import-tree` automatically discovers all `.nix` files recursively. All imports are 100% implicit.
8. **Never Use `pkgs.fetchurl` Directly**:
   Never use `pkgs.fetchurl` directly for external archives or binaries. Always declare all external URLs, archives, and dependencies co-located in `flake-file.inputs` (e.g. with `flake = false;`), and run `./flake` to regenerate `flake.nix`.
9. **Option Definition Convention (No `coercedTo lib.types.bool`)**:
   Never use `lib.types.coercedTo lib.types.bool`. Keep option definitions simple:
   - If a given `options.features` node has children or other config flags, use `options.features.<path>.enable = parent && true/false` (defined alongside its sibling options/submodules). "Children" means **other features** (see rule 10), never fields of a generated config file.
   - If it is just a bare option without any extras, use `options.features.<path> = parent && true/false` directly as a boolean option (`lib.mkOption { type = lib.types.bool; default = ...; }`).
10. **`features.*` Exposes Toggles, Never Config-File Fields**:
    A dendritic option exists to answer "is this feature on, here?" — plus the rare value a host genuinely varies per machine (a port, a path, a package, a list of extra commands). Everything an application itself configures is **module-internal data**: build it in the module's `let` block.
    - Do **not** mirror an upstream config schema as options, no one-option-per-TOML-key, no `package` option for a package that has exactly one source.
11. **Never Decrypt or Inspect Secrets (Strict Privacy Rule)**:
    Agents are strictly prohibited from decrypting, reading, or inspecting secret files (e.g. running `agenix -d`, `age -d`, reading decrypted paths in `/run/agenix`, or inspecting secret contents). When configuring services with secrets, wire the secret paths (e.g. via `config.age.secrets.<name>.path`), define public keys in `secrets.nix`, and either generate random placeholder passwords or instruct the user to edit secrets with `agenix -e`. Never read existing secret plaintext.
12. **Never Edit Config Files Directly (Strict Rule)**:
    All config changes go through this repo (a module under `modules/`), never by writing host dotfiles or `/etc` directly — even when a tool or warning says to. Translate such requests into the appropriate module (e.g. `programs.tmux.extraConfig`).

