-- Restore Terrain helper for UniversalSynSaveInstance
-- Usage: place this script into Studio (Command Bar or as a Script in ServerScriptService) and run it.
-- It will look for a Script named "TerrainData" (the payload created by saveinstance) and attempt to restore terrain.

local Terrain = workspace:FindFirstChildOfClass("Terrain") or workspace:FindFirstChild("Terrain") or workspace.Terrain
if not Terrain then
    warn("No Terrain found in workspace.")
    return
end

local function findTerrainDataScript()
    local places = {workspace, game:GetService("ServerStorage"), game:GetService("ReplicatedFirst"), game:GetService("ServerScriptService")}
    for _, container in ipairs(places) do
        local s = container:FindFirstChild("TerrainData")
        if s and s:IsA("LuaSourceContainer") then
            return s
        end
    end
    -- fallback: search descendants
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "TerrainData" and obj:IsA("LuaSourceContainer") then
            return obj
        end
    end
end

local tScript = findTerrainDataScript()
if not tScript then
    warn("TerrainData script not found. Make sure the saved place contains a Script named 'TerrainData' with the serialized payload in its Source.")
    return
end

local payload = tScript.Source or tScript.Value or tostring(tScript)
if not payload or payload == "" then
    warn("TerrainData found but payload is empty.")
    return
end

-- Try Deserialize (Roblox Terrain Serialize/Deserialize API)
local ok, res = pcall(function()
    if Terrain.Deserialize then
        Terrain:Deserialize(payload)
        return true
    end
    return false
end)

if ok and res then
    print("Terrain restored via Terrain:Deserialize().")
    return
end

-- Try WriteVoxels if payload looks like a saved voxel string (best-effort)
-- This is heuristic; exact formats differ by executor. We attempt to load as Lua to inspect structure.
local parsed
ok, parsed = pcall(function()
    return loadstring("return " .. payload)()
end)

if ok and type(parsed) == "table" and Terrain.WriteVoxels then
    -- Expecting parsed = { region = {min={x,y,z}, max={x,y,z}}, voxels = <array>, resolution = n }
    local regionInfo = parsed.region
    local vox = parsed.voxels or parsed.Voxels or parsed.vox
    local resolution = parsed.resolution or parsed.res or 4
    if regionInfo and vox then
        local minp = Vector3.new(regionInfo.min[1], regionInfo.min[2], regionInfo.min[3])
        local maxp = Vector3.new(regionInfo.max[1], regionInfo.max[2], regionInfo.max[3])
        local region = Region3.new(minp, maxp)
        pcall(function()
            Terrain:WriteVoxels(region, vox, resolution)
        end)
        print("Attempted to write voxels via Terrain:WriteVoxels(). Check terrain in Studio.")
        return
    end
end

-- Fallback: print payload length and first lines so user can inspect
print("Automatic restore failed. Payload length:", #payload)
print("First 400 chars:\n", string.sub(payload, 1, 400))

warn("Restore unsuccessful automatically. If payload was produced by terrain:Serialize(), try running this script in Studio with proper API access or manually use Terrain:Deserialize(payload).")
print("If you need, paste the full payload into Studio and call workspace.Terrain:Deserialize(payload) or contact the repository owner for a custom restore tool.")
