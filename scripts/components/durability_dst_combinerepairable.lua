local REPAIR_TAG = "durability_dst_combinerepairable"

local COMPONENTS = {
    {
        name = "armor",
        label = "armor",
    },
    {
        name = "fueled",
        label = "fuel",
    },
    {
        name = "finiteuses",
        label = "uses",
    },
}

local DurabilityCombineRepairable = Class(function(self, inst)
    self.inst = inst
    self.inst:AddTag(REPAIR_TAG)
end)

function DurabilityCombineRepairable:OnRemoveFromEntity()
    self.inst:RemoveTag(REPAIR_TAG)
end

local function GetRepairPair(target, material)
    if target == nil
        or target.components == nil
        or material == nil
        or material.components == nil
    then
        return nil
    end

    for _, repair_component in ipairs(COMPONENTS) do
        local target_component = target.components[repair_component.name]
        local material_component = material.components[repair_component.name]
        if target_component ~= nil
            and material_component ~= nil
            and target_component.GetPercent ~= nil
            and target_component.SetPercent ~= nil
            and material_component.GetPercent ~= nil
        then
            return target_component, material_component, repair_component.label
        end
    end

    return nil
end

local function ConsumeRepairMaterial(material)
    if material.components.stackable ~= nil then
        local consumed = material.components.stackable:Get()
        if consumed ~= nil then
            consumed:Remove()
            return
        end
    end

    material:Remove()
end

function DurabilityCombineRepairable:Repair(doer, material)
    if material == nil
        or self.inst == nil
        or not material:IsValid()
        or not self.inst:IsValid()
        or self.inst == material
        or self.inst.prefab ~= material.prefab
    then
        return false
    end

    local target_component, material_component, label =
        GetRepairPair(self.inst, material)
    if target_component == nil then
        return false
    end

    local target_percent = target_component:GetPercent()
    local material_percent = material_component:GetPercent()
    if target_percent >= 1 or material_percent <= 0 then
        return false
    end

    self.inst:PushEvent("durability_dst_combine_repaired", {
        doer = doer,
        material = material,
        repairtype = label,
    })

    target_component:SetPercent(math.min(target_percent + material_percent, 1))
    ConsumeRepairMaterial(material)

    if doer ~= nil then
        -- Match the vanilla Sewing Kit path. player_classified replicates this
        -- event to the repairing player and plays the repair_clothing HUD sound,
        -- so it also works reliably on dedicated servers.
        doer:PushEvent("repair")
    end

    return true
end

return DurabilityCombineRepairable
