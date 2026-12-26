# Union s&box Framework

Initial scaffold for the Union-owned Lua framework used by Union-RP on s&box.

## Scope

- Own framework services, module lifecycle, permissions, shared contracts, and common helpers.
- Keep gameplay features such as characters, inventory, jobs, and economy in separate repositories.
- Use `roleplaydev.roleplay` only as the current Lua runtime and s&box API bridge. Union does not derive its gameplay framework from that package's DarkRP systems.

## Status

This repository contains only the initial scaffold. The framework lifecycle, security helpers, and service APIs still need implementation.

## Layout

- `lua/addons/union_framework/` — Lua addon loaded by the selected runtime.
- `docs/API.md` — public contract for modules depending on this framework.

The add-on manifest uses the runtime's documented Lua addon format. The server install/sync workflow will be added after the module contract is settled.
