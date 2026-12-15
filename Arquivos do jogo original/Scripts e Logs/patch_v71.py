# -*- coding: utf-8 -*-
r"""Patch v7.1 (base 'Do zero' + panorama): torres Radiant. Idempotente."""
import sys, os, re, shutil

MOD = sys.argv[1]
def rd(p): return open(p, encoding="utf-8", errors="replace").read()
def wr(p,t): open(p,"w",encoding="utf-8").write(t)
def bk(p):
    if os.path.exists(p) and not os.path.exists(p+".bak"): shutil.copy2(p,p+".bak")

print("="*58); print("PATCH v7.1 - TORRES (base Do zero + panorama)"); print("="*58)

# 1) KV tower_abilities.txt
kv = os.path.join(MOD,"scripts","npc","horde_abilities","tower_abilities.txt")
t = rd(kv)
t = re.sub(r'("tower_radiant_multi_shot".*?"MaxLevel"\s*)"\d+"', r'\g<1>"5"', t, flags=re.S)
t = re.sub(r'("split_count"\s*)"[^"]*"', r'\g<1>"3 6 9 12 15"', t)
t = re.sub(r'("tower_effect_aura".*?"MaxLevel"\s*)"\d+"', r'\g<1>"7"', t, flags=re.S)
t = re.sub(r'("magic_resistance"\s*)"[^"]*"', r'\g<1>"5 10 15 20 25 30 35"', t)
t = re.sub(r'("armor"\s*)"[^"]*"', r'\g<1>"2 4 6 8 10 12 14"', t, count=1)
t = re.sub(r'("truestrike"\s*)"[^"]*"', r'\g<1>"15 30 45 60 75 90 105"', t)
t = re.sub(r'("tower_enhancer".*?"MaxLevel"\s*)"\d+"', r'\g<1>"50"', t, flags=re.S)
t = re.sub(r'("bonus_armor"\s*)"[^"]*"', r'\g<1>"4"', t)
t = re.sub(r'("bonus_health"\s*)"[^"]*"', r'\g<1>"100"', t)
t = re.sub(r'("bonus_health_regen_pct"\s*)"[^"]*"', r'\g<1>"0.1"', t)
t = re.sub(r'("bonus_damage"\s*)"[^"]*"', r'\g<1>"20"', t)
t = re.sub(r'("bonus_attack_speed"\s*)"[^"]*"', r'\g<1>"20"', t)
wr(kv,t); print("[1] KV: multishot 5/15, blessing 7, attributes 50(base)")

# 2) tower_enhancer.lua (OVERWRITE - efeito real = base x nivel)
enh = os.path.join(MOD,"scripts","vscripts","units","towers","tower_enhancer.lua")
bk(enh); wr(enh, '''tower_enhancer = class({})
modifier_tower_enhancer = class({})
function tower_enhancer:GetIntrinsicModifierName() return "modifier_tower_enhancer" end
function modifier_tower_enhancer:IsHidden() if self:GetAbility() then return self:GetAbility():GetLevel() < 1 end end
function modifier_tower_enhancer:IsPurgable() return false end
function modifier_tower_enhancer:RemoveOnDeath() return false end
function modifier_tower_enhancer:GetAttributes() return MODIFIER_ATTRIBUTE_NONE end
local function calc(self)
    local lvl = self:GetAbility():GetLevel()
    self.armor = self:GetAbility():GetSpecialValueFor("bonus_armor") * lvl
    self.hp = self:GetAbility():GetSpecialValueFor("bonus_health") * lvl
    self.hp_regen = self:GetAbility():GetSpecialValueFor("bonus_health_regen_pct") * lvl
    self.damage = self:GetAbility():GetSpecialValueFor("bonus_damage") * lvl
    self.attack_speed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed") * lvl
end
function modifier_tower_enhancer:OnCreated() if not IsServer() then return end calc(self) self:SetHasCustomTransmitterData(true) end
function modifier_tower_enhancer:OnRefresh() if not IsServer() then return end calc(self) self:SetHasCustomTransmitterData(true) end
function modifier_tower_enhancer:AddCustomTransmitterData() return {armor=self.armor,hp=self.hp,hp_regen=self.hp_regen,damage=self.damage,attack_speed=self.attack_speed} end
function modifier_tower_enhancer:HandleCustomTransmitterData(d) self.armor=d.armor self.hp=d.hp self.hp_regen=d.hp_regen self.damage=d.damage self.attack_speed=d.attack_speed end
function modifier_tower_enhancer:DeclareFunctions() return {MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT} end
function modifier_tower_enhancer:GetModifierPhysicalArmorBonus() return self.armor end
function modifier_tower_enhancer:GetModifierExtraHealthBonus() return self.hp end
function modifier_tower_enhancer:GetModifierHealthRegenPercentage() return self.hp_regen end
function modifier_tower_enhancer:GetModifierPreAttack_BonusDamage() return self.damage end
function modifier_tower_enhancer:GetModifierAttackSpeedBonus_Constant() return self.attack_speed end
function modifier_tower_enhancer:GetTexture() return "tower_enhance" end
'''); print("[2] tower_enhancer.lua: base x nivel (sem truncar)")

# 3) building_upgrades.lua (OVERWRITE - sem estoque do multishot)
bu = os.path.join(MOD,"scripts","vscripts","internal","building_upgrades.lua")
bk(bu); wr(bu, '''if BuildingUpgrades == nil then BuildingUpgrades = class({}) end
function BuildingUpgrades:Start()
    CustomGameEventManager:RegisterListener("upgrade_building", Dynamic_Wrap(BuildingUpgrades, 'UpgradeBuilding'))
    print("[BuildingUpgrades] Started")
end
function BuildingUpgrades:UpgradeBuilding(params)
    local nCallerID = params.id
    local sAbilityName = params.ability_name
    local hUnit = EntIndexToHScript(params.ent_idx)
    if not hUnit:HasAbility(sAbilityName) then return 0 end
    local hAbility = hUnit:FindAbilityByName(sAbilityName)
    if hAbility:GetLevel() >= hAbility:GetMaxLevel() then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nCallerID), "building_upgrade_fail", {})
        return 0
    end
    -- [v7] estoque do Multi-Shot REMOVIDO (antes dava "Item esgotado")
    hAbility:UpgradeAbility(true)
    if sAbilityName == "tower_radiant_multi_shot" then
        local modMS = hUnit:FindModifierByName("modifier_tower_radiant_multi_shot")
        if modMS then modMS:ForceRefresh() end
    end
    EmitSoundOn("ui.crafting_mech", hUnit)
    if sAbilityName == "barracks_creep_number" then
        BuildingUpgrades:UpgradeMeleeBarracks(BuildingUpgrades:GetBarracksLane(hUnit:GetName()), hAbility:GetLevel())
    elseif sAbilityName == "barracks_creep_attributes" then
        BuildingUpgrades:UpgradeRangedBarracks(BuildingUpgrades:GetBarracksLane(hUnit:GetName()), hAbility:GetLevel())
    end
    PlayerResource:SpendGold(nCallerID, nHUDUpgradesCost[sAbilityName], DOTA_ModifyGold_PurchaseConsumable)
    GameRules.BuildingsUpgradeCounter[nCallerID] = (GameRules.BuildingsUpgradeCounter[nCallerID] or 0) + nHUDUpgradesCost[sAbilityName]
    CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(nCallerID), "building_upgraded", {})
    CustomGameEventManager:Send_ServerToTeam(DOTA_TEAM_GOODGUYS, "building_upgrade_refresh",  {})
end
function BuildingUpgrades:GetBarracksLane(sName)
    if string.find(sName, "mid") ~= nil then return "mid"
    elseif string.find(sName, "top") ~= nil then return "top"
    elseif string.find(sName, "bot") ~= nil then return "bot" end
    return nil
end
function BuildingUpgrades:UpgradeRangedBarracks(sLane, nLevel)
    if sLane == "top" then _G.GameMode.BarracksTopRangedLvl = nLevel
    elseif sLane == "mid" then _G.GameMode.BarracksMidRangedLvl = nLevel
    elseif sLane == "bot" then _G.GameMode.BarracksBotRangedLvl = nLevel end
end
function BuildingUpgrades:UpgradeMeleeBarracks(sLane, nLevel)
    if sLane == "top" then _G.GameMode.BarracksTopMeleeLvl = nLevel
    elseif sLane == "mid" then _G.GameMode.BarracksMidMeleeLvl = nLevel
    elseif sLane == "bot" then _G.GameMode.BarracksBotMeleeLvl = nLevel end
end
'''); print("[3] building_upgrades.lua: estoque do + REMOVIDO (overwrite seguro)")

# 4) radiant_upgrades.txt: sem ItemStock
ru = os.path.join(MOD,"scripts","npc","horde_upgrades","radiant_upgrades.txt")
r = rd(ru)
for k in ("ItemStockInitial","ItemStockMax","ItemStockTime","ItemInitialStockTime"):
    r = re.sub(r'[ \t]*"'+k+r'"[^\n]*\n', '', r)
wr(ru,r); print("[4] radiant_upgrades.txt: sem ItemStock")

# 5) item_upgrade_*.lua: liberar niveis
for fn,old,new in [("item_upgrade_multishot.lua",r'>\s*3','> 4'),
                   ("item_upgrade_tower_attribute.lua",r'>\s*9','> 49'),
                   ("item_upgrade_blessing.lua",r'>\s*3','> 6')]:
    p = os.path.join(MOD,"scripts","vscripts","items","upgrades",fn)
    if os.path.exists(p):
        c = rd(p); c = re.sub(r'GetLevel\(\)\s*'+old, 'GetLevel() '+new, c); wr(p,c)
        print("[5] "+fn+": -> "+new)
    else:
        print("[5] "+fn+": NAO ENCONTRADO (pulei)")

# 6) tower_buff.lua: +40% predios, cura -30%, Mega Tower Stats na Radiant
tb = os.path.join(MOD,"scripts","vscripts","tower_buff.lua")
wr(tb, '''local BUFFED={}; local MEGA={}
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
'''); print("[6] tower_buff.lua criado (+40%, cura, Mega Tower Stats Radiant)")

# 7) addon_game_mode.lua: require
gm = os.path.join(MOD,"scripts","vscripts","addon_game_mode.lua")
if os.path.exists(gm):
    g = rd(gm)
    if 'require("tower_buff")' not in g:
        bk(gm); wr(gm, g+'\nrequire("tower_buff") -- v7.1\n'); print("[7] addon_game_mode: +require")
    else:
        print("[7] addon_game_mode: require ja existe")
else:
    print("[7] addon_game_mode.lua NAO ENCONTRADO (pulei)")

print("="*58); print("DONE v7.1. Empacote o VPK e teste."); print("="*58)