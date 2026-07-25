local VERSION = "1.3.5"
local DEBUG_ENABLED = GetModConfigData("debug_logging") == true

local function RuntimeName()
    if GLOBAL.TheNet == nil then
        return "no-network"
    end
    return GLOBAL.TheNet:GetIsServer() and "server" or "client"
end

local function WriteLog(message, ...)
    GLOBAL.print(string.format(
        "[Durability & Repair %s][%s] %s",
        VERSION,
        RuntimeName(),
        string.format(message, ...)
    ))
end

local function DebugLog(message, ...)
    if DEBUG_ENABLED then
        WriteLog(message, ...)
    end
end

local function DebugLogClientSkip(prefab, component_name)
    DebugLog(
        "%s skipped: %s component missing (normal on clients; if no matching "
            .. "server log exists, the mod is not enabled on the server)",
        tostring(prefab),
        component_name
    )
end

local function SettingEnabled(name)
    return GetModConfigData(name) ~= false
end

local function SettingExplicitlyEnabled(name)
    return GetModConfigData(name) == true
end

local DREADSTONE_ENABLED = SettingExplicitlyEnabled("enable_dreadstone")

local SETTINGS = {
    yellowamulet = SettingEnabled("enable_yellowamulet"),
    eyemaskhat = SettingEnabled("enable_eyemaskhat"),
    shieldofterror = SettingEnabled("enable_shieldofterror"),
    skeletonhat = SettingEnabled("enable_skeletonhat"),
    armordreadstone = DREADSTONE_ENABLED,
    dreadstonehat = DREADSTONE_ENABLED,
    heatrock = SettingEnabled("enable_heatrock"),
}

local MODIFY_SEWABLE_ITEMS = SettingEnabled("enable_sewable_items")
local MODIFY_ALL_ARMOR = SettingEnabled("enable_all_armor")
local ENABLE_REPAIR_COMBINE = SettingEnabled("enable_repair_combine")

local COMBINE_REPAIR_COMPONENT = "durability_dst_combinerepairable"
local COMBINE_REPAIR_TAG = "durability_dst_combinerepairable"

local SEWABLE_ITEMS = {
    earmuffshat = true,
    beefalohat = true,
    featherhat = true,
    goggleshat = true,
    deserthat = true,
    winterhat = true,
    walrushat = true,
    tophat = true,
    sweatervest = true,
    trunkvest_summer = true,
    trunkvest_winter = true,
    armorslurper = true,
    beargervest = true,
    umbrella = true,
    eyebrellahat = true,
    rainhat = true,
    raincoat = true,
    catcoonhat = true,
    reflectivevest = true,
    strawhat = true,
    bernie_inactive = true,
    walterhat = true,
    moonstorm_goggleshat = true,
    carnival_vest_a = true,
    carnival_vest_b = true,
    carnival_vest_c = true,
    dragonheadhat = true,
    dragonbodyhat = true,
    dragontailhat = true,
    monkey_smallhat = true,
    monkey_mediumhat = true,
    polly_rogershat = true,
}

local PERSISTENT_SPECIAL_ARMOR = {
    eyemaskhat = true,
    shieldofterror = true,
    skeletonhat = true,
}

-- Dreadstone uses its own opt-in patch. Keep it out of the generic armor and
-- Repair Combine paths even when another mod adds a repair component.
local DREADSTONE_PREFABS = {
    armordreadstone = true,
    dreadstonehat = true,
}

DebugLog("modmain loaded")

local function IsMasterSim()
    return GLOBAL.TheWorld ~= nil and GLOBAL.TheWorld.ismastersim
end

local function HasRepairPath(inst)
    return inst.components.repairable ~= nil
        or inst.components.fueled ~= nil
        or inst.components.finiteuses ~= nil
end

local function IsPatchableRepairableArmor(inst)
    return inst.components.armor ~= nil
        and inst.components.inventoryitem ~= nil
        and inst.components.equippable ~= nil
        and HasRepairPath(inst)
        and not DREADSTONE_PREFABS[inst.prefab]
        and not PERSISTENT_SPECIAL_ARMOR[inst.prefab]
end

local function HasCombinableDurability(inst)
    return inst.components.armor ~= nil
        or inst.components.fueled ~= nil
        or inst.components.finiteuses ~= nil
end

local function IsCombineRepairCandidate(inst)
    return inst.prefab ~= "heatrock"
        and not DREADSTONE_PREFABS[inst.prefab]
        and inst.components.inventoryitem ~= nil
        and HasCombinableDurability(inst)
end

local function IsEmpty(inst, component_name)
    local component = inst.components[component_name]
    return component ~= nil and component:GetPercent() <= 0
end

local function GetEquippedOwner(inst)
    local equippable = inst.components.equippable
    local inventoryitem = inst.components.inventoryitem
    return equippable ~= nil
        and equippable:IsEquipped()
        and inventoryitem ~= nil
        and inventoryitem.owner
        or nil
end

local function FindReplacementEquipment(inventory, broken_item, component_name, equipslot)
    if inventory.FindItem == nil then
        return nil
    end

    return inventory:FindItem(function(item)
        return item ~= broken_item
            and item.prefab == broken_item.prefab
            and item.components ~= nil
            and item.components.equippable ~= nil
            and item.components.equippable.equipslot == equipslot
            and not IsEmpty(item, component_name)
    end)
end

local function EquipReplacementIfAvailable(owner, broken_item, component_name, equipslot)
    local inventory = owner.components.inventory
    if inventory == nil or inventory.Equip == nil then
        return
    end

    local replacement = FindReplacementEquipment(
        inventory,
        broken_item,
        component_name,
        equipslot
    )
    if replacement ~= nil then
        DebugLog(
            "%s: equipping matching replacement",
            tostring(broken_item.prefab)
        )
        inventory:Equip(replacement)
    end
end

local function UnequipIfEmpty(inst, component_name)
    if not IsEmpty(inst, component_name) then
        return
    end

    local owner = GetEquippedOwner(inst)
    if owner ~= nil and owner.components.inventory ~= nil then
        DebugLog("%s: unequipping broken item", tostring(inst.prefab))
        local inventory = owner.components.inventory
        local equipslot = inst.components.equippable.equipslot
        local item = inventory:Unequip(equipslot)
        if item ~= nil then
            -- Unequip only clears the equipment slot and returns the item; it
            -- does not put it back into an inventory slot by itself.
            inventory:GiveItem(item, nil, owner:GetPosition())
            EquipReplacementIfAvailable(owner, item, component_name, equipslot)
        end
    end
end

local BROKEN_RESTRICTED_TAG = "durability_dst_broken"

local function RestrictEquipWhileEmpty(inst, component_name)
    local equippable = inst.components.equippable
    if equippable == nil then
        return
    end

    local normal_restricted_tag = equippable.restrictedtag
    inst:AddTag("show_broken_ui")

    -- Both the armor and fueled components update their state before pushing
    -- percentusedchange, so reading the component here is always current.
    local function UpdateRestriction(item)
        if IsEmpty(item, component_name) then
            equippable.restrictedtag = BROKEN_RESTRICTED_TAG
            DebugLog("%s: equip restricted while broken", tostring(item.prefab))
        elseif equippable.restrictedtag == BROKEN_RESTRICTED_TAG then
            equippable.restrictedtag = normal_restricted_tag
            DebugLog("%s: repaired; equip restriction removed", tostring(item.prefab))
        end
    end

    inst:ListenForEvent("percentusedchange", UpdateRestriction)
    UpdateRestriction(inst)
    return UpdateRestriction
end

local function OverrideWhenEmpty(
    inst,
    gate_component_name,
    component_name,
    method_name,
    empty_value
)
    local component = inst.components[component_name]
    if component == nil or component[method_name] == nil then
        return
    end

    local old_method = component[method_name]
    component[method_name] = function(self, ...)
        if IsEmpty(self.inst, gate_component_name) then
            return empty_value
        end
        return old_method(self, ...)
    end
end

local function DisableArmorBenefitsAtZero(inst)
    OverrideWhenEmpty(inst, "armor", "armor", "GetAbsorption", 0)
    OverrideWhenEmpty(inst, "armor", "planardefense", "GetDefense", 0)
    OverrideWhenEmpty(inst, "armor", "damagetyperesist", "GetResist", 1)
    OverrideWhenEmpty(inst, "armor", "damagetyperesist", "GetResistForTag", 1)
    OverrideWhenEmpty(inst, "armor", "waterproofer", "GetEffectiveness", 0)
    OverrideWhenEmpty(inst, "armor", "shadowlevel", "GetCurrentLevel", 0)
end

local function UpdateTagsWhenEmpty(inst, component_name, tags)
    local empty = IsEmpty(inst, component_name)
    for _, tag in ipairs(tags) do
        if empty then
            inst:RemoveTag(tag)
        else
            inst:AddTag(tag)
        end
    end
end

local function WatchTagsWhileEmpty(inst, component_name, tags)
    if tags == nil then
        return
    end

    local function UpdateTags(item)
        UpdateTagsWhenEmpty(item, component_name, tags)
    end

    inst:ListenForEvent("percentusedchange", UpdateTags)
    UpdateTags(inst)
end

local function MakePersistentArmor(inst, disabled_tags, allow_empty_equip)
    if inst._durability_dst_armor_patched then
        return
    end
    if inst.components.armor == nil then
        DebugLogClientSkip(inst.prefab, "armor")
        return
    end

    DebugLog("%s: applying persistent armor patch", tostring(inst.prefab))
    inst._durability_dst_armor_patched = true
    inst._durability_dst_patch = "persistent_armor"

    DisableArmorBenefitsAtZero(inst)

    local armor = inst.components.armor
    local function OnFinished(item)
        DebugLog("%s reached zero durability", tostring(item.prefab))
        UnequipIfEmpty(item, "armor")
    end

    armor:SetKeepOnFinished(true)
    armor:SetOnFinished(OnFinished)

    -- Keep the vanilla condition/event behavior but deliberately omit the
    -- component's final inst:Remove() branch. This is more reliable than only
    -- setting keeponfinished when several equipment mods touch the callbacks.
    armor.SetCondition = function(self, amount)
        if self.indestructible then
            return
        end

        self.condition = math.max(0, math.min(amount, self.maxcondition))
        self.inst:PushEvent("percentusedchange", {
            percent = self:GetPercent(),
        })

        if self.condition <= 0 then
            self.condition = 0
            OnFinished(self.inst)
        end
    end

    WatchTagsWhileEmpty(inst, "armor", disabled_tags)
    if allow_empty_equip then
        inst:AddTag("show_broken_ui")
    else
        RestrictEquipWhileEmpty(inst, "armor")
    end
end

local DREADSTONE_DISABLED_TAGS = {
    armordreadstone = {
        "hardarmor",
        "shadow_item",
        "shadowlevel",
    },
    dreadstonehat = {
        "hardarmor",
        "shadow_item",
        "shadowlevel",
        "waterproofer",
    },
}

local function MakePersistentDreadstoneArmor(inst)
    MakePersistentArmor(inst, DREADSTONE_DISABLED_TAGS[inst.prefab], true)
    if inst._durability_dst_armor_patched then
        inst._durability_dst_patch = "dreadstone"
    end
end

local function MakePersistentSewableItem(inst)
    if inst._durability_dst_sewable_patched then
        return
    end

    local fueled = inst.components.fueled
    if fueled == nil then
        DebugLogClientSkip(inst.prefab, "fueled")
        return
    end

    DebugLog("%s: applying persistent sewable patch", tostring(inst.prefab))
    inst._durability_dst_sewable_patched = true
    inst._durability_dst_patch = "persistent_sewable"

    -- The fueled component never removes its item itself; removal lives in
    -- each prefab's depleted callback, so replacing it is all persistence needs.
    fueled:SetDepletedFn(function(item)
        DebugLog("%s reached zero durability", tostring(item.prefab))
        UnequipIfEmpty(item, "fueled")
    end)

    local update_restriction = RestrictEquipWhileEmpty(inst, "fueled")

    -- Fueled:OnLoad restores fuel without pushing percentusedchange, so the
    -- equip restriction has to be refreshed by hand after loading.
    local old_onload = fueled.OnLoad
    fueled.OnLoad = function(self, data)
        local result = old_onload ~= nil and old_onload(self, data) or nil
        if update_restriction ~= nil then
            update_restriction(inst)
        end
        return result
    end
end

local function SuppressYellowAmulet(inst, owner)
    inst.components.fueled:StopConsuming()
    inst.components.equippable.walkspeedmult = 1

    if inst._light ~= nil then
        if inst._light:IsValid() then
            inst._light:Remove()
        end
        inst._light = nil
    end

    if owner ~= nil then
        if owner.components.bloomer ~= nil then
            owner.components.bloomer:PopBloom(inst)
        else
            owner.AnimState:ClearBloomEffectHandle()
        end
    end

    inst._durability_dst_suppressed = true
end

local function MakePersistentYellowAmulet(inst)
    if inst.components.fueled == nil then
        DebugLogClientSkip("yellowamulet", "fueled")
        return
    end

    DebugLog("yellowamulet: applying persistent fuel patch")
    inst._durability_dst_patch = "yellowamulet"

    local equippable = inst.components.equippable
    local old_onequip = equippable.onequipfn
    local normal_walkspeedmult = equippable.walkspeedmult

    OverrideWhenEmpty(inst, "fueled", "equippable", "GetDapperness", 0)
    OverrideWhenEmpty(inst, "fueled", "shadowlevel", "GetCurrentLevel", 0)

    equippable:SetOnEquip(function(item, owner)
        equippable.walkspeedmult = normal_walkspeedmult
        if old_onequip ~= nil then
            old_onequip(item, owner)
        end
        if IsEmpty(item, "fueled") then
            SuppressYellowAmulet(item, owner)
        else
            item._durability_dst_suppressed = nil
        end
    end)

    -- The amulet stays equipped at zero; only its light, bloom, speed,
    -- dapperness, shadow level and fuel consumption are disabled.
    inst.components.fueled:SetDepletedFn(function(item)
        DebugLog("yellowamulet reached zero fuel; suppressing effects")
        SuppressYellowAmulet(item, GetEquippedOwner(item))
    end)

    -- The vanilla equip handler recreates the light, bloom and fuel burn, so
    -- refuelling while equipped just replays it.
    inst:ListenForEvent("percentusedchange", function(item)
        if item._durability_dst_suppressed
            and not IsEmpty(item, "fueled")
            and item.components.equippable:IsEquipped()
        then
            local owner = GetEquippedOwner(item)
            if owner ~= nil then
                DebugLog("yellowamulet refuelled while equipped; restoring effects")
                item._durability_dst_suppressed = nil
                equippable.walkspeedmult = normal_walkspeedmult
                if old_onequip ~= nil then
                    old_onequip(item, owner)
                end
            end
        end
    end)
end

local function MakeInfiniteThermalStone(inst)
    -- Built-in ItemTile behavior: keep the fueled component for temperature
    -- logic, but do not render its durability percentage in the inventory UI.
    inst:AddTag("hide_percentage")

    if inst.components.fueled == nil then
        DebugLog(
            "heatrock client/preview prefab: hide_percentage tag applied; "
                .. "server fueled component not present"
        )
        return
    end

    DebugLog("heatrock: applying infinite durability patch")
    inst._durability_dst_patch = "infinite_heatrock"

    local fueled = inst.components.fueled
    fueled:InitializeFuelLevel(100)
    fueled:SetDepletedFn(nil)

    -- heatrock.lua spends durability through SetPercent whenever the stone
    -- crosses from an extreme temperature back toward neutral.
    fueled.SetPercent = function() end
    fueled.OnSave = function() return nil end
    fueled.OnLoad = function(self)
        self:InitializeFuelLevel(100)
    end
end

local function MakeBoneHelmFueled(inst)
    if inst.components.armor == nil then
        DebugLogClientSkip("skeletonhat", "armor")
        return
    end

    DebugLog("skeletonhat: applying persistent armor and Nightmare Fuel patch")

    -- The helm is unequipped at zero and blocked from re-equip, so the vanilla
    -- shadowdominance component and equip handlers keep the owner's sanity and
    -- dominance effects correct without extra bookkeeping here.
    MakePersistentArmor(inst)
    inst._durability_dst_patch = "bonehelm"

    local armor = inst.components.armor

    inst:AddComponent("fueled")
    local fueled = inst.components.fueled
    fueled.fueltype = GLOBAL.FUELTYPE.NIGHTMARE
    fueled:InitializeFuelLevel(4 * GLOBAL.TUNING.LARGE_FUEL)
    -- accepting must be set after fueltype; its property watcher applies the
    -- NIGHTMARE_fueled tag that makes the Add Fuel action appear.
    fueled.accepting = true

    -- Armor condition stays the source of truth; fuel mirrors it so the helm
    -- can be repaired with Nightmare Fuel.
    local old_setcondition = armor.SetCondition
    armor.SetCondition = function(self, amount)
        old_setcondition(self, amount)
        fueled.currentfuel = fueled.maxfuel * self:GetPercent()
    end

    fueled:SetTakeFuelItemFn(function(item, fuel_item, fuel_value, doer)
        DebugLog("skeletonhat accepted Nightmare Fuel")
        armor:SetPercent(fueled:GetPercent())
        -- Match the Yellow Amulet's vanilla refuel sound. Playing it from the
        -- doer is reliable while the helm is inside an inventory, including on
        -- dedicated servers; fall back to the item for non-player refuelling.
        if doer ~= nil and doer.SoundEmitter ~= nil then
            doer.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
        elseif item.SoundEmitter ~= nil then
            item.SoundEmitter:PlaySound("dontstarve/common/nightmareAddFuel")
        end
    end)

    fueled.currentfuel = fueled.maxfuel * armor:GetPercent()
end

local function ApplyPatchSafely(prefab, inst, patch_fn)
    local ok, err = GLOBAL.pcall(patch_fn, inst)
    if not ok then
        inst._durability_dst_patch = nil
        inst._durability_dst_patch_error = tostring(err)
        WriteLog("ERROR patching %s: %s", prefab, tostring(err))
    end
end

local function RegisterPrefabPatch(prefab, patch_fn)
    if SETTINGS[prefab] then
        DebugLog("%s setting enabled; registering prefab patch", prefab)
        AddPrefabPostInit(prefab, function(inst)
            DebugLog("%s prefab post-init invoked", prefab)
            ApplyPatchSafely(prefab, inst, patch_fn)
        end)
    else
        DebugLog("%s setting disabled; no prefab patch registered", prefab)
    end
end

local function RegisterCombineRepairAction()
    if not ENABLE_REPAIR_COMBINE then
        return
    end

    local repair_string = GLOBAL.STRINGS.ACTIONS.REPAIR ~= nil
        and GLOBAL.STRINGS.ACTIONS.REPAIR.GENERIC
        or "Repair"

    local action = AddAction(
        "DURABILITY_DST_COMBINE_REPAIR",
        repair_string,
        function(act)
            local target = act.target
            local material = act.invobject
            if target ~= nil
                and target.components ~= nil
                and target.components[COMBINE_REPAIR_COMPONENT] ~= nil
                and material ~= nil
                and material:HasTag(COMBINE_REPAIR_TAG)
            then
                return target.components[COMBINE_REPAIR_COMPONENT]:Repair(
                    act.doer,
                    material
                )
            end
            return false
        end
    )
    action.mount_valid = true
    action.encumbered_valid = true
    action.priority = 2

    local function ComponentActionCombineRepair(inst, doer, target, actions, right)
        if not right
            or target == nil
            or inst == target
            or inst.prefab ~= target.prefab
            or not inst:HasTag(COMBINE_REPAIR_TAG)
            or not target:HasTag(COMBINE_REPAIR_TAG)
        then
            return
        end

        if doer == nil or doer.replica == nil then
            return
        end

        if doer.replica.rider ~= nil and doer.replica.rider:IsRiding() then
            if not (target.replica ~= nil
                and target.replica.inventoryitem ~= nil
                and target.replica.inventoryitem:IsGrandOwner(doer)
            ) then
                return
            end
        elseif doer.replica.inventory ~= nil
            and doer.replica.inventory:IsHeavyLifting()
        then
            return
        end

        table.insert(actions, GLOBAL.ACTIONS.DURABILITY_DST_COMBINE_REPAIR)
    end

    AddComponentAction(
        "USEITEM",
        "inventoryitem",
        ComponentActionCombineRepair
    )
    AddStategraphActionHandler(
        "wilson",
        GLOBAL.ActionHandler(
            GLOBAL.ACTIONS.DURABILITY_DST_COMBINE_REPAIR,
            "dolongaction"
        )
    )
    AddStategraphActionHandler(
        "wilson_client",
        GLOBAL.ActionHandler(
            GLOBAL.ACTIONS.DURABILITY_DST_COMBINE_REPAIR,
            "dolongaction"
        )
    )
end

RegisterPrefabPatch("yellowamulet", MakePersistentYellowAmulet)

RegisterPrefabPatch("eyemaskhat", MakePersistentArmor)
RegisterPrefabPatch("shieldofterror", MakePersistentArmor)

RegisterPrefabPatch("heatrock", MakeInfiniteThermalStone)
RegisterPrefabPatch("skeletonhat", MakeBoneHelmFueled)
RegisterPrefabPatch("armordreadstone", MakePersistentDreadstoneArmor)
RegisterPrefabPatch("dreadstonehat", MakePersistentDreadstoneArmor)

if MODIFY_SEWABLE_ITEMS then
    for prefab in pairs(SEWABLE_ITEMS) do
        AddPrefabPostInit(prefab, function(inst)
            ApplyPatchSafely(prefab, inst, MakePersistentSewableItem)
        end)
    end
end

if MODIFY_ALL_ARMOR then
    AddPrefabPostInitAny(function(inst)
        if IsPatchableRepairableArmor(inst) then
            ApplyPatchSafely(inst.prefab, inst, MakePersistentArmor)
        end
    end)
end

RegisterCombineRepairAction()

if ENABLE_REPAIR_COMBINE then
    AddPrefabPostInitAny(function(inst)
        if IsMasterSim()
            and IsCombineRepairCandidate(inst)
            and inst.components[COMBINE_REPAIR_COMPONENT] == nil
        then
            inst:AddComponent(COMBINE_REPAIR_COMPONENT)
        end
    end)
end

local function CountMatchingInstances(predicate, patched_field)
    local found = 0
    local patched = 0

    for _, inst in pairs(GLOBAL.Ents or {}) do
        if predicate(inst) then
            found = found + 1
            if inst[patched_field] then
                patched = patched + 1
            end
        end
    end

    return found, patched
end

GLOBAL.DURABILITY_DST_DEBUG = function()
    WriteLog("manual status requested; debug_logging=%s", tostring(DEBUG_ENABLED))
    WriteLog(
        "group settings: sewable-items=%s, repairable-armor=%s, repair-combine=%s",
        tostring(MODIFY_SEWABLE_ITEMS),
        tostring(MODIFY_ALL_ARMOR),
        tostring(ENABLE_REPAIR_COMBINE)
    )

    for prefab, enabled in pairs(SETTINGS) do
        local found = 0
        local patched = 0
        local failed = 0
        for _, inst in pairs(GLOBAL.Ents or {}) do
            if inst.prefab == prefab then
                found = found + 1
                if inst._durability_dst_patch ~= nil then
                    patched = patched + 1
                end
                if inst._durability_dst_patch_error ~= nil then
                    failed = failed + 1
                end
            end
        end
        WriteLog(
            "%s: setting=%s, spawned=%d, server-patched=%d, patch-errors=%d",
            prefab,
            tostring(enabled),
            found,
            patched,
            failed
        )
    end

    local sewable_found, sewable_patched = CountMatchingInstances(
        function(inst) return SEWABLE_ITEMS[inst.prefab] end,
        "_durability_dst_sewable_patched"
    )
    local armor_found, armor_patched = CountMatchingInstances(
        IsPatchableRepairableArmor,
        "_durability_dst_armor_patched"
    )

    WriteLog(
        "sewable-items: spawned=%d, server-patched=%d",
        sewable_found,
        sewable_patched
    )
    WriteLog(
        "repairable-armor: spawned=%d, server-patched=%d",
        armor_found,
        armor_patched
    )
end
