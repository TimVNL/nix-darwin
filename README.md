# work nix-darwin

My **nix-darwin** configuration with essential settings and apps I use at work.  
Safe to deploy on a fresh macOS system.

---

## ❓ Why nix-darwin?

**nix-darwin** brings the power of the Nix package manager to macOS, allowing you to:

- **Declaratively manage** your macOS system settings and packages
- **Reproduce** your setup on any Mac with a single command
- **Version control** your entire system configuration
- Combine **Nix** and **Homebrew** for maximum package availability

If you like the idea of treating your macOS setup like code, nix-darwin is for you.

---

## 🚀 Getting Started

### 1. Install Nix
Choose one of the following installation methods:

- **Official Installer** → [Nix Installation Guide](https://nixos.org/download.html#nix-install-macos)
- **Determinate Systems Installer** → [DeterminateSystems/nix-installer](https://github.com/DeterminateSystems/nix-installer)

### 2. Install Homebrew
Homebrew is required for most GUI apps and macOS-native tooling: → [brew.sh](https://brew.sh/)

### 3. Review the configuration
Read the files to understand what gets deployed. If you're new to Nix and flakes, check out:  
📖 [ryan4yin/nixos-and-flakes-book](https://github.com/ryan4yin/nixos-and-flakes-book)

---

## 🛠 Daily Commands

| Command        | What it does                                                |
| -------------- | ----------------------------------------------------------- |
| `make deploy`  | Build and activate the current configuration                 |
| `make update`  | Update flake inputs (nixpkgs, nix-darwin) to the latest rev  |
| `make rollback`| Roll back to the previous system generation                  |
| `nix fmt`      | Format all Nix files (alejandra)                             |

If a deploy misbehaves, use `make rollback`, or inspect older generations with
`sudo /run/current-system/sw/bin/darwin-rebuild --list-generations`.

Every push runs a CI check (`.github/workflows/check.yml`) that evaluates the
flake and verifies formatting, so broken configs are caught before deploying.

---

## 🐚 Shell Aliases

Defined in `modules/system.nix` and written to `/etc/zshrc` during activation,
so they work in every interactive zsh session after `make deploy`.

| Alias | Expands to                              | What it does                                                        |
| ----- | --------------------------------------- | ------------------------------------------------------------------- |
| `ll`  | `ls -lah`                               | Long listing with all files (incl. dotfiles) and human-readable sizes |
| `gs`  | `git status`                            | Quick repo status                                                    |
| `gco` | `git checkout`                          | Switch or create branches, restore files                             |
| `gp`  | `git push`                              | Push the current branch                                              |
| `gl`  | `git log --oneline --graph --decorate`  | Compact one-line history with branch graph and refs                  |

Flags and arguments pass straight through (`ll -t`, `gco -b feature-x`), and
aliases defined in your personal `~/.zshrc` override these.

---

## 📂 Configuration Structure

```bash
.
├── flake.lock                   # Auto-generated lock file pinning nixpkgs & nix-darwin
├── flake.nix                    # Entry point (host inventory, inputs)
├── Makefile                     # deploy / update / rollback helpers
├── .github/workflows/check.yml  # CI: evaluates the flake, checks formatting
├── hosts
│   ├── TB50141.nix     # Work machine: work-only apps & overrides
│   └── personal.nix    # Personal machine (scaffold, inert until enabled)
└── modules
    ├── apps.nix        # Shared packages & Homebrew brews/casks
    ├── host-users.nix  # Git revision pin, hostname, primary user, nix trust
    ├── nix-core.nix    # Core Nix settings (flakes, caches, GC, registry)
    └── system.nix      # macOS defaults (Dock, Finder, security, zsh, ...)
```

Each Mac is one entry in the `hosts` inventory in `flake.nix` (username,
architecture). Host-specific overrides live in `hosts/<hostname>.nix`, which
is imported after the shared modules — so adding a machine means one inventory
entry plus one file.

---

## 🏢 Company-managed Machine

This Mac is company-managed (MDM, with SentinelOne for endpoint security), so
some things are deliberately **not** declared here to avoid fighting corporate
policy:

- **Application firewall** — managed by IT; do not add `networking.applicationFirewall`
- **macOS updates** — managed by IT; do not add `SoftwareUpdate` automation

---

## 📚 Resources

- [nix-darwin Manual](https://nix-darwin.github.io/nix-darwin/manual/) — all available options
- [NixOS Official Documentation](https://nixos.org/learn.html)
- [nix-darwin GitHub Repository](https://github.com/LnL7/nix-darwin)
- [ryan4yin/nixos-and-flakes-book](https://github.com/ryan4yin/nixos-and-flakes-book) — Great guide for learning Nix and flakes
- [MyNixOS](https://mynixos.com) — Search and explore Nix packages and options
- [Homebrew Documentation](https://docs.brew.sh/)

---

## 🙏 Acknowledgements

Special thanks to [ryan4yin](https://github.com/ryan4yin) for the  
[nix-darwin-kickstarter minimal configuration](https://github.com/ryan4yin/nix-darwin-kickstarter/tree/main/minimal),  
which served as the foundation for this setup.

---
