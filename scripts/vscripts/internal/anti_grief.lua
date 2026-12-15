if AntiGrief == nil then AntiGrief = class({}) end

function AntiGrief:Start()
    print("[AntiGrief] Started")
end

function AntiGrief:OnModifierGained(params)
    local hMod = params.added_buff
    local hParent = params.unit
    local sName = hMod:GetName()

    if sName == "modifier_item_shadow_amulet_fade" then
        hMod:SetDuration(4, true)
        return
    end
    
    if vHelpDisabledModifierList[sName] and hMod:GetCaster()  then
        local hAbility = EntIndexToHScript(params.entindex_ability_const)
        local hCaster = hMod:GetCaster()

        if PlayerResource:IsDisableHelpSetForPlayerID(hParent:GetPlayerOwnerID(), hCaster:GetPlayerOwnerID()) then
            if hMod:GetAbility() then
                hMod:GetAbility():EndCooldown()
                hMod:GetAbility():RefundManaCost()
            end

            CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(hCaster:GetPlayerOwnerID()), "send_ability_error", { error = "dota_hud_error_target_has_disable_help" })

            hMod:Destroy()
        end
    end
end

function AntiGrief:OrderFilter(params)
    local nOrder = params["order_type"]
    local hAbility = EntIndexToHScript(params["entindex_ability"])
    local hTarget = EntIndexToHScript(params["entindex_target"])
    local nCasterID = params["issuer_player_id_const"]
    local hCaster = PlayerResource:GetSelectedHeroEntity(nCasterID)
    local vPosition

    if nOrder ~= 6 and nOrder ~= 5 then
        return true
    end

    if ((params["entindex_target"] == 0 or not hTarget) and not params["position_z"]) or not hAbility or params["entindex_ability"] == 0 then
        return true
    end

    if params["position_x"] and params["position_x"] ~= 0 then
        vPosition = Vector(params["position_x"], params["position_y"], params["position_y"])
    else
        vPosition = hTarget:GetAbsOrigin()
    end

    local sAbilityName = hAbility:GetAbilityName()

    if vHelpDisabledAbilityList[sAbilityName] and nOrder == 6 and hTarget:IsRealHero() and PlayerResource:IsDisableHelpSetForPlayerID(hTarget:GetPlayerOwnerID(), nCasterID) then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nCasterID), "send_ability_error", {error = "dota_hud_error_target_has_disable_help"})
        return false
    elseif sAbilityName == "furion_sprout" then
        local hAllies = FindUnitsInRadius(hCaster:GetTeamNumber(), vPosition, nil, 150, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS, 0, false)
        for _, hAlly in pairs(hAllies) do
            if PlayerResource:IsDisableHelpSetForPlayerID(hAlly:GetPlayerOwnerID(), nCasterID) then
                CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nCasterID), "send_ability_error", {error = "dota_hud_error_target_has_disable_help"})
                return false
            end
        end
    end

    return true
end

function AntiGrief:CheckItemHogging(hItem, nID)
    if hItem.PreviousOwners and hItem.PreviousOwners[nID] and hItem.PreviousOwners[nID] > 120 then
        AntiGrief:DropHoggedItem(hItem)
    end
end

function AntiGrief:SetAntiItemHogging(hItem)
    if hItem.PreviousOwners then
        return
    end

    hItem.PreviousOwners = hItem.PreviousOwners or {}

    Timers:CreateTimer(1, function()
        if hItem and not hItem:IsNull() then
            if hItem:GetItemSlot() ~= -1 then
                local nID = hItem:GetParent():GetPlayerOwnerID()
                hItem.PreviousOwners[nID] = hItem.PreviousOwners[nID] or 0
                hItem.PreviousOwners[nID] = hItem.PreviousOwners[nID] + 1

                if hItem.PreviousOwners[nID] > 120 then
                    AntiGrief:DropHoggedItem(hItem)
                end
            end

            return 1
        end
    end)
end

function AntiGrief:DropHoggedItem(hItem)
    local vPosition = Vector(-6830.737305, -6615.844727, 549.840820) + RandomVector(RandomInt(70, 150))
    hItem:GetParent():DropItemAtPositionImmediate(hItem, vPosition)

    Timers:CreateTimer(0.06, function()
        local nArrivalFX = ParticleManager:CreateParticle("particles/econ/items/arc_warden/arc_warden_ti9_immortal/arc_warden_ti9_wraith_spawn_portal.vpcf", PATTACH_WORLDORIGIN, nil)
        ParticleManager:SetParticleControl(nArrivalFX, 0, vPosition)
        ParticleManager:ReleaseParticleIndex(nArrivalFX)
        EmitSoundOnLocationForAllies(vPosition, "NeutralItem.TeleportToStash", hItem:GetParent())
    end)
end


vHelpDisabledModifierList = {
    ["modifier_tiny_toss"] = true,
    ["modifier_earth_spirit_boulder_smash"] = true,
    ["modifier_earth_spirit_geomagnetic_grip"] = true,
    ["modifier_earthspirit_petrify"] = true,
}

vHelpDisabledAbilityList = {
    ["terrorblade_sunder_datadriven"] = true,
    ["pugna_decrepify"] = true,
    ["furion_sprout"] = true,
    ["tiny_toss"] = true,
    ["marci_grapple"] = true,
    ["earth_spirit_boulder_smash"] = true,
    ["earth_spirit_geomagnetic_grip"] = true,
    ["earth_spirit_petrify"] = true,
    ["bane_nightmare"] = true,
    ["phoenix_supernova"] = true,
    ["pudge_dismember"] = true,
    ["rubick_telekinesis"] = true,
    ["snapfire_gobble_up"] = true,
    ["snapfire_firesnap_cookie"] = true,
    ["troll_warlord_battle_trance"] = true,
    ["weaver_time_lapse"] = true,

    ["item_horde_ethereal_blade"] = true,
    ["item_elysian_core"] = true,
}