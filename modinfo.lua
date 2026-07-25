name = "Durability & Repair"
description = [[
Repairable equipment is unequipped at zero durability and waits for repair,
except Yellow Amulet, which stays equipped but inert. Non-repairable armor
breaks normally. Optional Dreadstone support keeps broken pieces equippable
for self-repair without protection. Matching items can be combined to merge
durability, and Thermal Stones no longer wear out.
]]
author = "k0za1ak"
version = "1.3.5"
icon_atlas = "modicon.xml"
icon = "modicon.tex"

api_version = 10
dst_compatible = true
dont_starve_compatible = false
reign_of_giants_compatible = false
shipwrecked_compatible = false

all_clients_require_mod = true
client_only_mod = false

server_filter_tags = {
    "items",
    "tweaks",
}

local function ToggleOption(name, label, hover, default)
    return {
        name = name,
        label = label,
        hover = hover,
        options = {
            { description = "Enabled", data = true },
            { description = "Disabled", data = false },
        },
        default = default,
    }
end

configuration_options = {
    ToggleOption(
        "enable_repair_combine",
        "Repair Combine",
        "Use one matching item on another to merge their remaining durability.",
        true
    ),
    ToggleOption(
        "enable_sewable_items",
        "Modify Sewable Items",
        "Keep sewable wearables at zero and block equipping until repaired.",
        true
    ),
    ToggleOption(
        "enable_all_armor",
        "Modify Repairable Armor",
        "Only keep repairable armor at zero; non-repairable armor breaks normally.",
        true
    ),
    ToggleOption(
        "enable_yellowamulet",
        "Modify Yellow Amulet",
        "Keep it equipped at zero fuel but disable its effects until refueled.",
        true
    ),
    ToggleOption(
        "enable_eyemaskhat",
        "Modify Eye Mask",
        "Keep it at zero durability and block equipping until repaired.",
        true
    ),
    ToggleOption(
        "enable_shieldofterror",
        "Modify Shield of Terror",
        "Keep it at zero durability and block equipping until repaired.",
        true
    ),
    ToggleOption(
        "enable_skeletonhat",
        "Modify Bone Helm",
        "Keep it at zero, block equipping and accept Nightmare Fuel repairs.",
        true
    ),
    ToggleOption(
        "enable_dreadstone",
        "Modify Dreadstone Equipment",
        "Keep Armor and Helm at zero, allow broken equipping for self-repair, and disable protection until repaired.",
        false
    ),
    ToggleOption(
        "enable_heatrock",
        "Infinite Thermal Stone",
        "Remove Thermal Stone wear and hide its durability percentage.",
        true
    ),
    ToggleOption(
        "debug_logging",
        "Debug Logging",
        "Write patch and item-event diagnostics to client/server logs.",
        false
    ),
}
