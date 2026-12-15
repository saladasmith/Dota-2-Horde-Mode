-- tower_buff.lua v5: Mega Stats + 40% + rax + fountain + healCDR + Ancient HP
local HP_RAX_MELEE   = 6000
local HP_RAX_RANGED  = 4000
local HP_FOUNTAIN    = 5000
local FOUNTAIN_REGEN = 50
local HEAL_CDR_PCT   = 30
local HERO_HP_S      = 5
local HERO_MANA_S    = 5
local ANCIENT_HP     = 15000

modifier_heal_cdr = class({})
function modifier_heal_cdr:IsHidden() return true end
function modifier_heal_cdr:IsPurgable() return false end
function modifier_heal_cdr:RemoveOnDeath() return false end
function modifier_heal_cdr:DeclareFunctions() return {MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE} end
function modifier_heal_cdr:GetModifierPercentageCooldown() return HEAL_CDR_PCT/100 end

local RAXED={}; local BUFFED={}; local MEGA={}; local FOUNT={}; local HEALER={}; local ANCIENT={}
local function name(e) return e:GetUnitName() or "" end
local function isRax(e)
    local n=name(e)
    if n:find("goodguys_melee_rax") then return "melee" end
    if n:find("goodguys_range_rax")  then return "ranged" end
    return nil
end
local function isTower(e)
    local n=name(e)
    if n:find("rax") or n:find("ancient") or n:find("fort") or n:find("throne") then return false end
    return true
end
local function isAncient(e)
    local n=name(e)
    return n:find("defenders_fort") or n:find("horde_fort")
end
local function buffStats(e)
    local hp=e:GetMaxHealth(); local dmin=e:GetBaseDamageMin(); local dmax=e:GetBaseDamageMax()
    pcall(function() e:SetBaseMaxHealth(math.floor(hp*1.4)); e:SetMaxHealth(math.floor(hp*1.4)); e:SetHealth(math.min(e:GetHealth()*1.4,e:GetMaxHealth())) end)
    pcall(function() e:SetBaseDamageMin(math.floor(dmin*1.4)); e:SetBaseDamageMax(math.floor(dmax*1.4)) end)
    pcall(function() e:SetPhysicalArmorBase(math.floor(e:GetPhysicalArmorValue(false)*1.4)) end)
    pcall(function() e:SetBaseHealthRegen(e:GetHealthRegen()*1.4) end)
end
local function buffRax(e,kind)
    local hp=(kind=="melee") and HP_RAX_MELEE or HP_RAX_RANGED
    pcall(function() e:SetBaseMaxHealth(hp); e:SetMaxHealth(hp); e:SetHealth(hp) end)
end
local function buffFountain(e)
    pcall(function() e:SetBaseMaxHealth(HP_FOUNTAIN); e:SetMaxHealth(HP_FOUNTAIN); e:SetHealth(HP_FOUNTAIN); e:SetBaseHealthRegen(FOUNTAIN_REGEN) end)
end
local function buffAncient(e)
    pcall(function() e:SetBaseMaxHealth(ANCIENT_HP); e:SetMaxHealth(ANCIENT_HP); e:SetHealth(ANCIENT_HP) end)
end
local function addMegaStats(e)
    local n=name(e)
    if n:find("hoard_tower_easy") or n:find("mega_tower") then
        if not e:FindAbilityByName("mega_tower_strafe") then
            local ab=e:AddAbility("mega_tower_strafe"); if ab then ab:SetLevel(1) end
        end
    end
end
local function tryHealCDR(e)
    for i=0,15 do
        local a=e:GetAbilityByIndex(i)
        if a and not a:IsNull() then
            local cd=a:GetCooldown(1)
            if cd and cd>=230 and cd<=250 then
                if not e:HasModifier("modifier_heal_cdr") then e:AddNewModifier(e,nil,"modifier_heal_cdr",{}) end
                return
            end
        end
    end
end
local function heroHeal()
    for _,ft in ipairs(Entities:FindAllByClassname("ent_dota_fountain")) do
        if not ft:IsNull() then
            local fp=ft:GetAbsOrigin()
            for h=0,DOTA_MAX_TEAM_PLAYERS-1 do
                local hero=PlayerResource:GetSelectedHeroEntity(h)
                if hero and IsValidEntity(hero) and hero:GetTeamNumber()==DOTA_TEAM_GOODGUYS then
                    if (hero:GetAbsOrigin()-fp):Length2D()<1200 then
                        local mh=hero:GetMaxHealth(); local mm=hero:GetMaxMana()
                        hero:SetHealth(math.min(hero:GetHealth()+mh*HERO_HP_S*0.5,mh))
                        hero:SetMana(math.min(hero:GetMana()+mm*HERO_MANA_S*0.5,mm))
                    end
                end
            end
        end
    end
end
local function Think()
    for _,e in ipairs(Entities:FindAllByClassname("npc_dota_building")) do
        local idx=e:entindex()
        local rax=isRax(e)
        if rax then
            if not RAXED[idx] then RAXED[idx]=true; pcall(buffRax,e,rax) end
        elseif isAncient(e) then
            if not ANCIENT[idx] then ANCIENT[idx]=true; pcall(buffAncient,e) end
        elseif isTower(e) then
            if not BUFFED[idx] then BUFFED[idx]=true; pcall(buffStats,e) end
            if not HEALER[idx] then HEALER[idx]=true; pcall(tryHealCDR,e) end
            if not MEGA[idx] then MEGA[idx]=true; pcall(addMegaStats,e) end
        end
    end
    for _,f in ipairs(Entities:FindAllByClassname("ent_dota_fountain")) do
        if not f:IsNull() then
            local idx=f:entindex()
            if not FOUNT[idx] then FOUNT[idx]=true; pcall(buffFountain,f) end
        end
    end
    pcall(heroHeal)
    return 1.0
end
local REG=false
local function TryReg() if REG then return end local m=GameRules and GameRules:GetGameModeEntity() if m then REG=true m:SetThink(Think,"tower_buff_think",1.0) end end
TryReg(); ListenToGameEvent("game_rules_state_change",TryReg,nil)
