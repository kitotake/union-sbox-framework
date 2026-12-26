# Framework API contract

## Current version

Framework package: `0.1.0`.
Framework API: `1`.

## Namespace

Union-owned modules use the global `UnionFramework` namespace. Modules must not write into another module's private tables.

## Module lifecycle

Register module metadata from its shared add-on file:

```lua
UnionFramework.Modules.Register("union_inventory", {
	version = "0.1.0",
	apiVersion = UnionFramework.API_VERSION,
	dependencies = { "union_framework" },
})
```

Each realm can mark its module initialized from its server or client entry file:

```lua
UnionFramework.Modules.Initialize("union_inventory", "server", function()
	-- Register server-owned inventory behavior here.
end)
```

Available module functions: `Register`, `Initialize`, `Get`, and `List`. Module manifests remain responsible for declaring runtime add-on dependencies; the framework registry checks that declared module dependencies have registered before a module registers itself.

## Services

Modules can publish a table under a stable service id:

```lua
UnionFramework.Services.Register("union_inventory", "inventory", {
	-- Public methods go here.
})

local inventory = UnionFramework.Services.Get("inventory")
```

Only the module that registered a service can remove it. Service instances are local to the current Lua realm; server/client communication still needs explicit network messages.

## Logging

`UnionFramework.Log.Info(source, message)`, `Warn`, and `Error` write prefixed messages to the runtime log.

## Current limits

- No gameplay service is implemented yet.
- No network transport, persistence, economy, or permission policy is implemented yet.
- Runtime Lua add-on loading is provided by the selected s&box package, not by this core.

## Planned contract rules

- Server-owned state and all sensitive decisions stay on the server.
- Modules communicate through documented methods or events.
- A module declares its runtime add-on dependencies in `addon.json` and mirrors them in `UnionFramework.Modules.Register`.
- Network messages validate caller, permission, arguments, and rate before changing state.
- Persistence is behind module-owned interfaces; database details are not exposed to clients.
