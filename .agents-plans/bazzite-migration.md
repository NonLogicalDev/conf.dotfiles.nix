# Bazzite profile migration

The active migration plan and recovery record are maintained in the local environment owner at [Adopt Nix dotfiles](file:///var/home/nonlogical/AgentHome/projects/30-indefinite/bazzite-environment/plans-active/bazzite__2026_q4__local-environment/theme-001-desktop/completed/plan-02%20Adopt%20Nix%20dotfiles.md). Owner authorization is recorded beside that plan in the root `OWNERS.md`.

The `nonlogical@nonlogicals-bazzite` profile adopts the existing developer suite and native VSCodium preferences. Build and inspect the activation package before changing live configuration. Preserve Dotter sources and conflicting targets in a dated recovery location before activation. Host activation and recovery verification are tracked in the canonical plan.

The profile was activated on 2026-10-18 and the ordinary Home Manager switch command was verified. Full x86_64-linux flake checks, native shell startup, Neovim startup, generated VSCodium preferences, LM Studio desktop syntax, and local-only Atuin binding passed. Legacy Dotter links were detached while its source checkout and local edits were retained. The canonical completed plan contains private recovery details.

## OpenCode server integration

The [OpenCode startup and hostname plan](file:///var/home/nonlogical/AgentHome/projects/30-indefinite/bazzite-environment/plans-active/bazzite__2026_q4__local-environment/theme-002-local-ai/EXEC_STATE.md) tracks declarative ownership of the existing server unit and default pairing URLs using bazzite.test. Existing server credentials and provider configuration remain app-managed.

## Unattended desktop startup

The [unattended startup plan](file:///var/home/nonlogical/AgentHome/projects/30-indefinite/bazzite-environment/plans-active/bazzite__2026_q4__local-environment/theme-002-local-ai/active/plan-03%20Unattended%20AI%20startup.md) tracks the approved automatic Plasma login with startup screen locking. Home Manager owns ChatGPT and LM Studio autostart and KDE's `LockOnStart` and `RequirePassword` settings. Bazzite's active Plasma Login Manager owns the system login policy in `/etc/plasmalogin.conf`; Home Manager does not manage that root-owned file. Its explicit `[Autologin]` keys are `User=nonlogical`, `Session=plasma`, `Relogin=false`. SDDM configuration is inactive on this host.

The login policy is applied separately after the user profile is built and activated. Keep a backup of the original system file before changing it. Do not restart the display manager to test this change: observe a separately authorized normal boot. The canonical plan records recovery paths and distinguishes application launch from authenticated readiness when a wallet may still be locked.
