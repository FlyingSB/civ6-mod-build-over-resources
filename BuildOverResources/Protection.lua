-- Gameplay only. Stockpiles, improvements and ownership stay under engine control.
local protected = {}
for _, key in ipairs({"HORSES","IRON","NITER","COAL","OIL","ALUMINUM","URANIUM"}) do
    local r = GameInfo.Resources["RESOURCE_" .. key]
    if r and r.ResourceClassType == "RESOURCECLASS_STRATEGIC" then
        protected[r.Index] = true
    end
end

local sites = {}
for _, key in ipairs({
    "AMBER", "CITRUS", "COCOA", "COFFEE", "COTTON",
    "DIAMONDS", "DYES", "FURS", "GYPSUM", "HONEY",
    "INCENSE", "IVORY", "JADE", "MARBLE", "MERCURY",
    "OLIVES", "PEARLS", "SALT", "SILK", "SILVER",
    "SPICES", "SUGAR", "TEA", "TOBACCO", "TRUFFLES",
    "TURTLES", "WHALES", "WINE", "ANTIQUITY_SITE", "SHIPWRECK"
}) do
    local row = GameInfo.Resources["RESOURCE_" .. key]
    if row then
        protected[row.Index] = true
        if row.ResourceClassType == "RESOURCECLASS_ARTIFACT" then sites[row.Index] = true end
    end
end
local harvest = GameInfo.UnitOperations.UNITOPERATION_HARVEST_RESOURCE
local function allowOperation(playerID, unitID, operation)
    if operation ~= harvest.Index and operation ~= harvest.Hash then return true end
    local player = Players[playerID]
    local unit = player and player:GetUnits():FindID(unitID)
    if not unit then return true end
    local plot = Map.GetPlot(unit:GetX(), unit:GetY())
    return not (plot and protected[plot:GetResourceType()])
end
GameEvents.CanStartOperation.Add(allowOperation)

-- On GS the removal event can omit the resource type. Rebuild the sparse
-- cache from the map on every load, without storing hidden resources in saves.
local known, pending = {}, {}
local center = GameInfo.Districts.DISTRICT_CITY_CENTER.Index
local function complete(plot)
    local district=CityManager.GetDistrictAt(plot)
    return district~=nil and district:IsComplete()
end
local function remember(plot)
    local i, r = plot:GetIndex(), plot:GetResourceType()
    pending[i] = nil
    if protected[r] then
        known[i] = {
            finished = sites[r] and complete(plot),
            covered = plot:GetDistrictType() >= 0 or plot:GetWonderType() >= 0,
            resource = r, count = math.max(1, plot:GetResourceCount())
        }
    else
        known[i] = nil
    end
end
for i=0,Map.GetPlotCount()-1 do
    local plot = Map.GetPlotByIndex(i)
    if protected[plot:GetResourceType()] then remember(plot) end
end

local function restore(plot)
    local i = plot:GetIndex()
    local entry = pending[i]
    if not entry then return end
    if plot:GetOwner() ~= entry.owner or entry.turn ~= Game.GetCurrentGameTurn() then
        pending[i] = nil
        return
    end
    if plot:GetResourceType() ~= -1 then
        remember(plot)
        return
    end
    local d, w = plot:GetDistrictType(), plot:GetWonderType()
    if d == center then pending[i] = nil return end
    if (not d or d < 0) and (not w or w < 0) then return end
    -- Consume before mutation. Restoring a deposit can emit a second removal
    -- notification after the resource is back on the plot.
    pending[i] = nil
    ResourceBuilder.SetResourceType(plot, entry.resource, entry.count)
    remember(plot)
end
local function removed(x,y)
    local plot = Map.GetPlot(x,y)
    if not plot then return end
    local i = plot:GetIndex()
    local entry = known[i]
    if not entry then return end
    if plot:GetResourceType() ~= -1 then remember(plot) return end
    known[i] = nil
    if entry.covered and sites[entry.resource] then
        -- A district clears a site again on completion. Excavation must consume it.
        local finished = complete(plot)
        if entry.finished or not finished then return end
    end
    local owner = plot:GetOwner()
    if owner < 0 then return end
    entry.turn, entry.owner = Game.GetCurrentGameTurn(), owner
    pending[i] = entry
    restore(plot)
end
local function placed(x,y)
    if next(pending) then
        local plot = Map.GetPlot(x,y)
        if plot then restore(plot) end
    end
end
Events.ResourceAddedToMap.Add(function(x,y) remember(Map.GetPlot(x,y)) end)
Events.ResourceRemovedFromMap.Add(removed)
Events.DistrictAddedToMap.Add(function(player, district, city, x, y) placed(x,y) end)
Events.BuildingAddedToMap.Add(placed)
Events.CityProductionChanged.Add(function()
    for i in pairs(pending) do restore(Map.GetPlotByIndex(i)) end
end)
Events.TurnBegin.Add(function() pending = {} end)
