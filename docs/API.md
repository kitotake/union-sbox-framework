# Framework API contract

## Current version

Framework API: `0.1.0` (scaffold only).

## Namespace

Union-owned modules use the global `UnionFramework` namespace. Modules must not write into another module's private tables.

## Current public services

None yet. Do not treat placeholder tables or names as implemented services.

## Planned contract rules

- Server-owned state and all sensitive decisions stay on the server.
- Modules communicate through documented methods or events.
- A module declares its framework version and module dependencies in its manifest.
- Network messages validate caller, permission, arguments, and rate before changing state.
- Persistence is behind module-owned interfaces; database details are not exposed to clients.
