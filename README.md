# Union s&box Framework

Union's Lua framework core used by Union-RP on s&box.

## Scope

- Own module registration and initialization, service registration, logging, permissions, shared contracts, and common helpers.
- Keep gameplay features such as characters, inventory, jobs, and economy in separate repositories.
- Use `roleplaydev.roleplay` only as the current Lua runtime and s&box API bridge. Union does not derive its gameplay framework from that package's DarkRP systems.

## Status

The initial module lifecycle, service registry, and logging API are implemented. Permissions, network validation, persistence, and gameplay services still need implementation.

## Layout

- `lua/addons/union_framework/` — Lua addon loaded by the selected runtime.
- `docs/API.md` — public contract for modules depending on this framework.

The add-on manifest uses the runtime's documented Lua addon format. The server install/sync workflow will be added after the module contract is settled.
