-- Union Framework's shared API. Add-ons that depend on union_framework load after this file.
UnionFramework = UnionFramework or {}

UnionFramework.Name = "Union Framework"
UnionFramework.Version = "0.1.0"
UnionFramework.API_VERSION = 1

local modules = {}
local services = {}
local validRealms = {
	shared = true,
	server = true,
	client = true,
}

local function fail(message, level)
	error("[Union Framework] " .. message, (level or 1) + 1)
end

local function validId(value)
	return type(value) == "string" and value:match("^[a-z][a-z0-9_]*$") ~= nil
end

local function copyStates(states)
	local result = {}
	for realm, state in pairs(states) do
		result[realm] = state
	end
	return result
end

local function snapshot(record)
	return {
		id = record.id,
		version = record.version,
		apiVersion = record.apiVersion,
		dependencies = { unpack(record.dependencies) },
		states = copyStates(record.states),
	}
end

local function requireRecord(id, level)
	local record = modules[id]
	if not record then
		fail("Unknown module '" .. tostring(id) .. "'.", (level or 1) + 1)
	end
	return record
end

UnionFramework.Modules = {}

function UnionFramework.Modules.Register(id, definition)
	if not validId(id) then
		fail("Module id must use lowercase letters, digits, and underscores.", 2)
	end
	if type(definition) ~= "table" then
		fail("Definition for module '" .. id .. "' must be a table.", 2)
	end
	if modules[id] then
		fail("Module '" .. id .. "' was registered more than once.", 2)
	end
	if type(definition.version) ~= "string" or definition.version == "" then
		fail("Module '" .. id .. "' must provide a version string.", 2)
	end

	local apiVersion = definition.apiVersion or UnionFramework.API_VERSION
	if type(apiVersion) ~= "number" or apiVersion ~= UnionFramework.API_VERSION then
		fail("Module '" .. id .. "' requires an incompatible framework API version.", 2)
	end

	local dependencies = definition.dependencies or {}
	if type(dependencies) ~= "table" then
		fail("Dependencies for module '" .. id .. "' must be a table.", 2)
	end

	local normalizedDependencies = {}
	local seenDependencies = {}
	for _, dependencyId in ipairs(dependencies) do
		if not validId(dependencyId) then
			fail("Module '" .. id .. "' has an invalid dependency id.", 2)
		end
		if dependencyId == id then
			fail("Module '" .. id .. "' cannot depend on itself.", 2)
		end
		if not modules[dependencyId] then
			fail("Dependency '" .. dependencyId .. "' for module '" .. id .. "' has not loaded.", 2)
		end
		if seenDependencies[dependencyId] then
			fail("Module '" .. id .. "' lists dependency '" .. dependencyId .. "' more than once.", 2)
		end
		seenDependencies[dependencyId] = true
		normalizedDependencies[#normalizedDependencies + 1] = dependencyId
	end

	modules[id] = {
		id = id,
		version = definition.version,
		apiVersion = apiVersion,
		dependencies = normalizedDependencies,
		states = { shared = "registered" },
	}

	return snapshot(modules[id])
end

function UnionFramework.Modules.Initialize(id, realm, initializer)
	local record = requireRecord(id, 2)
	if not validRealms[realm] then
		fail("Invalid realm '" .. tostring(realm) .. "' for module '" .. id .. "'.", 2)
	end
	if type(initializer) ~= "function" then
		fail("Initializer for module '" .. id .. "' must be a function.", 2)
	end
	if record.states[realm] == "ready" then
		return false
	end
	if record.states[realm] == "initializing" then
		fail("Module '" .. id .. "' is already initializing in the " .. realm .. " realm.", 2)
	end

	record.states[realm] = "initializing"
	local ok, result = pcall(initializer, snapshot(record))
	if not ok then
		record.states[realm] = "failed"
		fail("Initialization failed for module '" .. id .. "' in the " .. realm .. " realm: " .. tostring(result), 2)
	end

	record.states[realm] = "ready"
	return true, result
end

function UnionFramework.Modules.Get(id)
	local record = modules[id]
	if not record then
		return nil
	end
	return snapshot(record)
end

function UnionFramework.Modules.List()
	local result = {}
	for _, record in pairs(modules) do
		result[#result + 1] = snapshot(record)
	end
	table.sort(result, function(left, right)
		return left.id < right.id
	end)
	return result
end

UnionFramework.Services = {}

function UnionFramework.Services.Register(ownerId, serviceId, service)
	requireRecord(ownerId, 2)
	if not validId(serviceId) then
		fail("Service id must use lowercase letters, digits, and underscores.", 2)
	end
	if type(service) ~= "table" then
		fail("Service '" .. serviceId .. "' must be a table.", 2)
	end
	if services[serviceId] then
		fail("Service '" .. serviceId .. "' was already registered.", 2)
	end

	services[serviceId] = {
		owner = ownerId,
		api = service,
	}
	return service
end

function UnionFramework.Services.Get(serviceId)
	local record = services[serviceId]
	if not record then
		return nil
	end
	return record.api
end

function UnionFramework.Services.Remove(ownerId, serviceId)
	local record = services[serviceId]
	if not record then
		return false
	end
	if record.owner ~= ownerId then
		fail("Module '" .. tostring(ownerId) .. "' cannot remove service '" .. serviceId .. "' owned by '" .. record.owner .. "'.", 2)
	end
	services[serviceId] = nil
	return true
end

UnionFramework.Log = {}

local function writeLog(level, source, message)
	print("[Union Framework][" .. level .. "][" .. tostring(source) .. "] " .. tostring(message))
end

function UnionFramework.Log.Info(source, message)
	writeLog("INFO", source, message)
end

function UnionFramework.Log.Warn(source, message)
	writeLog("WARN", source, message)
end

function UnionFramework.Log.Error(source, message)
	writeLog("ERROR", source, message)
end

UnionFramework.Modules.Register("union_framework", {
	version = UnionFramework.Version,
	apiVersion = UnionFramework.API_VERSION,
	dependencies = {},
})

UnionFramework.Modules.Initialize("union_framework", "shared", function()
	UnionFramework.Log.Info("core", "shared API ready")
end)
