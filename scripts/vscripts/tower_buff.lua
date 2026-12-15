local BUFFED={}; local MEGA={}
local function isTarget(e)
    if not e or e:IsNull() or not e:IsBuilding() then return false end
    local n=e:GetUnitName() or ""
    if n:find("rax") or n:find("ancient") or n:find("fort") or n:find("throne") then return false end
    return true
end
local function buffStats(e)
    local hp=e:GetMaxHealth(); local dmin=e:GetBaseDamageMin(); local dmax=e:GetBaseDamageMax()
    pcall(function() e:SetMaxHealth(math.floor(hp*1.4)); e:SetHealth(math.min(e:GetHealth()*1.4,e:GetMaxHealth())) end)
    pcall(function() e:SetBaseDamageMin(math.floor(dmin*1.4)); e:SetBaseDamageMax(math.floor(dmax*1.4)) end)
    pcall(function() e:SetPhysicalArmorBase(math.floor(e:GetPhysicalArmorValue(false)*1.4)) end)
    pcall(function() e:SetBaseHealthRegen(e:GetHealthRegen()*1.4) end)
end
local function buffHeal(e)
    for i=0,15 do local a=e:GetAbilityByIndex(i)
        if a and not a:IsNull() then local cd=a:GetCooldown(0); local nm=a:GetAbilityName() or ""
            if cd==240 or (nm:find("heal") and cd>100 and cd<=400) then
                e:AddNewModifier(e,nil,"modifier_tower_buff_cdr",{}); return end end end
end
local function addMegaStats(e)
    local n=e:GetUnitName() or ""
    if n:find("hoard_tower_easy") or n:find("mega_tower") then
        if not e:FindAbilityByName("mega_tower_strafe") then
            local ab=e:AddAbility("mega_tower_strafe"); if ab then ab:SetLevel(1) end
        end
    end
end
local function Think()
    for _,e in ipairs(Entities:FindAllByClassname("npc_dota_building")) do
        local idx=e:entindex()
        if not BUFFED[idx] and isTarget(e) then BUFFED[idx]=true; pcall(buffStats,e); pcall(buffHeal,e); pcall(addMegaStats,e)
        elseif not MEGA[idx] then MEGA[idx]=true; pcall(addMegaStats,e) end
    end
    return 1.5
end
local REG=false
local function TryReg() if REG then return end local m=GameRules and GameRules:GetGameModeEntity() if m then REG=true m:SetThink(Think,"tower_buff_think",0.5) end end
TryReg(); ListenToGameEvent("game_rules_state_change",TryReg,nil)
