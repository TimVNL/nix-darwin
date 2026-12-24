# AGENTS.md

Guidance for AI coding agents working in this repository.

This repo is a **nix-darwin** flake managing one work MacBook (macOS, Apple
Silicon). The README is orientation for humans; this file lists the rules you
must follow when editing anything here.

## Hard rules

- **Never activate the system.** Do not run `make deploy`, `darwin-rebuild
  switch`, `darwin-rebuild rollback`, or any command requiring `sudo`.
  Building and evaluating (`nix build`, `nix flake check`) is fine; switching
  is always the user's job.
- **Never add IT/MDM-owned settings.** This machine is company-managed (MDM,
  SentinelOne for endpoint security). Do not add
  `networking.applicationFirewall`, `system.defaults.SoftwareUpdate`
  automation, or similar IT-controlled settings — they are intentionally
  absent. See "Company-managed Machine" in the README.
- **Never hardcode hostname or username.** They live in the `hosts` inventory
  in `flake.nix` (one entry per Mac: username, fullName, system) and flow
  into all modules via `specialArgs`. Reference them; do not copy the
  literal values.

## Before you claim done

All of these must pass:

```bash
nix flake check   # quick structural check — SHALLOW for darwinConfigurations!
nix fmt           # alejandra, via the formatter wrapper in flake.nix
```

`nix flake check` does **not** deeply evaluate darwin configurations, so it
misses module errors (e.g. a nonexistent option). Always also run a full
evaluation of every host — this is what actually catches breakage:

```bash
nix eval --raw .#darwinConfigurations.TB50141.system.drvPath
```

- `nix fmt` may be invoked with no arguments; the wrapper handles that.
- Do not weaken, skip, or work around checks to make them pass.

## Conventions

- Shared modules live in `modules/`:
  - `nix-core.nix` — Nix daemon settings, caches, GC, registry pin
  - `system.nix` — macOS defaults, security, zsh, user activation
  - `apps.nix` — shared Nix packages and Homebrew brews/casks
  - `host-users.nix` — git revision pin, host identity, primary user
- Per-host overrides live in `hosts/<hostname>.nix`, imported last:
  `TB50141.nix` (work machine), `personal.nix` (inert until the host is
  enabled in the inventory in flake.nix).
- Every option gets a `######` banner comment explaining **why**, matching the
  existing style.
- Dependency updates happen only via `nix flake update` (the whole lock file),
  followed by `nix flake check`. Never hand-edit `flake.lock`.

## Gotchas

- `openlogi`, `pangolin`, and `puremac` are real homebrew-cask entries — do
  not "fix" or remove them.
- `system.configurationRevision` intentionally uses
  `self.rev or self.dirtyRev or null`; leave it as is.
- `~/Pictures/Screenshots` is created by
  `system.activationScripts.extraUserActivation` in `system.nix` — keep that
  script, or the configured screenshot location silently breaks.
- Homebrew `cleanup` is deliberately commented out in `apps.nix`: enabling it
  uninstalls anything not declared in the config.
- Guest account off, screensaver password, and Touch ID sudo are local
  per-user settings that MDM does not push — they are intentionally kept.
- `homebrew.brews`/`casks` and package lists concatenate across modules:
  shared apps belong in `modules/apps.nix`, work-only apps in
  `hosts/TB50141.nix`. Keep that split when adding software.
- `hosts/<hostname>.nix` is imported **in addition to**
  `modules/host-users.nix`, not instead of it — both must stay wired in
  `mkDarwinSystem` in flake.nix (host-users carries primaryUser, hostname,
  revision pin; the host file carries per-host apps/overrides).
- Activation runs as root. The user-run script options
  (`system.activationScripts.extraUserActivation` etc.) are removed in
  current nix-darwin — custom scripts must `chown` created files to the
  primary user themselves.
- Modifying app bundles in `/Applications` is protected by macOS *App
  Management* (TCC) — even `sudo` gets `Operation not permitted`. For
  root-owned strays: `sudo rm -rf` the copy, then reinstall via brew as the
  user.
