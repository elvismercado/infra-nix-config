# infra-nix-config

At session start, read the [repository instructions](.github/copilot-instructions.md).
`.github/` is authoritative. When asked to plan, wait for explicit approval before implementing.

## Find applicable guidance

- For each target path, apply **all** matching `applyTo` scopes in `.github/instructions/*.instructions.md`, including overlaps.
- Match task intent to `.github/prompts/*.prompt.md`, roles to `.github/agents/*.agent.md`, and [skill descriptions](.github/skills/) to `.github/skills/*/SKILL.md`. Discovery is not permission to execute. Respect approval gates and require explicit user invocation for `disable-model-invocation: true`.
- Use available equivalents for Copilot tools. Without native subagents, follow the relevant Markdown directly within the same limits.
- Resolve references relative to the containing file. Check supporting docs and tooling, including `.github/scripts/` if present. Skip absent optional resources; report missing or unreadable required guidance before dependent work.

## Work in this repository

- Check the [scoped instructions](.github/instructions/) for cross-platform, Home Manager, nix-darwin and NixOS rules. For example, `hosts/*/configuration/**` matches cross-platform and both system scopes; distinguish platform-specific options.
- Use the [README](README.md) to find platform guides. For installation work, keep the [NixOS scripts](scripts/nixos/) and [install guide](scripts/nixos/INSTALL.md) aligned.
- Prefer evaluation without activation. Inspect [switch tooling](scripts/nix/) before use; do not switch, install or publish without explicit approval.
