# -*- coding: utf-8 -*-
r"""PATCH BARRACAS v1: niveis (guerreiro 7, mago 20) + creep especial 20% com aura."""
import sys, os, re, shutil
MOD = sys.argv[1]
def rd(p): return open(p, encoding="utf-8", errors="replace").read()
def wr(p,t): open(p,"w",encoding="utf-8").write(t)
def bk(p):
    if os.path.exists(p) and not os.path.exists(p+".bak"): shutil.copy2(p,p+".bak")

print("="*58); print("PATCH BARRACAS v1"); print("="*58)

# 1) barracks_abilities.txt: niveis + auras novas
ba = os.path.join(MOD,"scripts","npc","horde_abilities","barracks_abilities.txt")
t = rd(ba)
t = re.sub(r'("barracks_creep_number".*?"MaxLevel"\s*)"\d+"', r'\g<1>"7"', t, flags=re.S)
t = re.sub(r'("total_creeps"\s*)"[^"]*"', r'\g<1>"7 8 9 10 11 12 13"', t)
t = re.sub(r'("creeps_per_wave"\s*)"[^"]*"', r'\g<1>"5 6 7 8 9 10 11"', t)
t = re.sub(r'("barracks_creep_attributes".*?"MaxLevel"\s*)"\d+"', r'\g<1>"20"', t, flags=re.S)
# auras (idempotente)
if "aura_chief_warrior" not in t:
    t = t.rstrip()
    # fecha a chave raiz e insere antes do ultimo }
    t = re.sub(r'\}\s*$',
        '''    "aura_chief_warrior"
    {
        "ID" "50043"
        "BaseClass" "ability_lua"
        "ScriptFile" "units/friendly_creeps/aura_chief_warrior"
        "AbilityTextureName" "creep_enhancer"
        "AbilityBehavior" "DOTA_ABILITY_BEHAVIOR_PASSIVE"
        "AbilityType" "ABILITY_TYPE_BASIC"
        "MaxLevel" "1"
        "AbilityValues" { "radius" "900" "hp_regen" "3" "armor" "7" }
    }
    "aura_mage_creep"
    {
        "ID" "50044"
        "BaseClass" "ability_lua"
        "ScriptFile" "units/friendly_creeps/aura_mage_creep"
        "AbilityTextureName" "creep_enhancer"
        "AbilityBehavior" "DOTA_ABILITY_BEHAVIOR_PASSIVE"
        "AbilityType" "ABILITY_TYPE_BASIC"
        "MaxLevel" "1"
        "AbilityValues" { "radius" "900" "mana_regen" "3" "magic_resist" "7" }
    }
}''', t)
wr(ba,t); print("[1] barracks_abilities.txt: guerreiro 7, mago 20, +2 auras")

# 2) friendly_creeps_modifiers.txt: creep_enhancer MaxLevel 20 + base unica (anti-trunc)
fm = os.path.join(MOD,"scripts","npc","horde_abilities","friendly_creeps_modifiers.txt")
f = rd(fm)
f = re.sub(r'("creep_enhancer".*?"MaxLevel"\s*)"\d+"', r'\g<1>"20"', f, flags=re.S)
f = re.sub(r'("bonus_damage"\s*)"[^"]*"', r'\g<1>"10"', f)
f = re.sub(r'("bonus_attack_speed"\s*)"[^"]*"', r'\g<1>"8"', f)
f = re.sub(r'("bonus_armor"\s*)"[^"]*"', r'\g<1>"4"', f)
f = re.sub(r'("bonus_magic_res"\s*)"[^"]*"', r'\g<1>"5"', f)
f = re.sub(r'("bonus_health"\s*)"[^"]*"', r'\g<1>"150"', f)
f = re.sub(r'("damage_block"\s*)"[^"]*"', r'\g<1>"10"', f)
wr(fm,f); print("[2] creep_enhancer KV: MaxLevel 20 + base (sem truncar)")

# 3) creep_enhancer.lua: base x nivel
ce = os.path.join(MOD,"scripts","vscripts","units","friendly_creeps","creep_enhancer.lua")
bk(ce); wr(ce, '''if creep_enhancer == nil then creep_enhancer = class({}) end
if modifier_creep_enhancer == nil then modifier_creep_enhancer = class({}) end
function creep_enhancer:GetIntrinsicModifierName() return "modifier_creep_enhancer" end
function modifier_creep_enhancer:IsHidden() return self:GetAbility():GetLevel() < 1 end
function modifier_creep_enhancer:IsPurgable() return false end
function modifier_creep_enhancer:RemoveOnDeath() return false end
function modifier_creep_enhancer:GetAttributes() return MODIFIER_ATTRIBUTE_NONE end
local function calc(self)
    local lvl = self:GetAbility():GetLevel()
    self.nDamage = self:GetAbility():GetSpecialValueFor("bonus_damage") * lvl
    self.nAttackSpeed = self:GetAbility():GetSpecialValueFor("bonus_attack_speed") * lvl
    self.nArmor = self:GetAbility():GetSpecialValueFor("bonus_armor") * lvl
    self.nMagicResistance = self:GetAbility():GetSpecialValueFor("bonus_magic_res") * lvl
    self.nHealth = self:GetAbility():GetSpecialValueFor("bonus_health") * lvl
    self.nBlock = self:GetAbility():GetSpecialValueFor("damage_block") * lvl
end
function modifier_creep_enhancer:OnCreated() if IsServer() then calc(self) self:SetHasCustomTransmitterData(true) end end
function modifier_creep_enhancer:OnRefresh() if IsServer() then calc(self) self:SendBuffRefreshToClients() end end
function modifier_creep_enhancer:AddCustomTransmitterData() return {damage=self.nDamage,attack_speed=self.nAttackSpeed,armor=self.nArmor,magic_res=self.nMagicResistance,hp=self.nHealth,damage_block=self.nBlock} end
function modifier_creep_enhancer:HandleCustomTransmitterData(data) self.nDamage=data.damage self.nAttackSpeed=data.attack_speed self.nArmor=data.armor self.nMagicResistance=data.magic_res self.nHealth=data.hp self.nBlock=data.damage_block end
function modifier_creep_enhancer:DeclareFunctions() return {MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS,MODIFIER_PROPERTY_PHYSICAL_CONSTANT_BLOCK} end
function modifier_creep_enhancer:GetModifierPreAttack_BonusDamage() return self.nDamage end
function modifier_creep_enhancer:GetModifierAttackSpeedBonus_Constant() return self.nAttackSpeed end
function modifier_creep_enhancer:GetModifierPhysicalArmorBonus() return self.nArmor end
function modifier_creep_enhancer:GetModifierMagicalResistanceBonus() return self.nMagicResistance end
function modifier_creep_enhancer:GetModifierExtraHealthBonus() return self.nHealth end
function modifier_creep_enhancer:GetModifierPhysical_ConstantBlock() return self.nBlock end
function modifier_creep_enhancer:GetTexture() return "creep_enhancer" end
'''); print("[3] creep_enhancer.lua: base x nivel")

# 4) aura Lua files
def aura_file(name, child, funcs, getters, tex="creep_enhancer"):
    return f'''if {name} == nil then {name} = class({{}}) end
if modifier_{name} == nil then modifier_{name} = class({{}}) end
if {child} == nil then {child} = class({{}}) end
function {name}:GetIntrinsicModifierName() return "modifier_{name}" end
function modifier_{name}:IsHidden() return true end
function modifier_{name}:IsPurgable() return false end
function modifier_{name}:RemoveOnDeath() return false end
function modifier_{name}:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT end
function modifier_{name}:DeclareFunctions() return {{MODIFIER_PROPERTY_AURA, MODIFIER_PROPERTY_AURA_RADIUS}} end
function modifier_{name}:GetModifierAura() return "{child}" end
function modifier_{name}:GetAuraRadius() return self:GetAbility():GetSpecialValueFor("radius") end
function modifier_{name}:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_{name}:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO | DOTA_UNIT_TARGET_BASIC end
function {child}:IsHidden() return false end
function {child}:IsDebuff() return false end
function {child}:IsPurgable() return false end
function {child}:DeclareFunctions() return {{{funcs}}} end
{getters}
function {child}:GetTexture() return "{tex}" end
'''
fc = os.path.join(MOD,"scripts","vscripts","units","friendly_creeps")
os.makedirs(fc, exist_ok=True)
wr(os.path.join(fc,"aura_chief_warrior.lua"), aura_file(
    "aura_chief_warrior","modifier_aura_chief_warrior_ally",
    "MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT, MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS",
    'function modifier_aura_chief_warrior_ally:GetModifierHealthRegenConstant() return self:GetAbility():GetSpecialValueFor("hp_regen") end\nfunction modifier_aura_chief_warrior_ally:GetModifierPhysicalArmorBonus() return self:GetAbility():GetSpecialValueFor("armor") end'))
wr(os.path.join(fc,"aura_mage_creep.lua"), aura_file(
    "aura_mage_creep","modifier_aura_mage_creep_ally",
    "MODIFIER_PROPERTY_MANA_REGEN_CONSTANT, MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS",
    'function modifier_aura_mage_creep_ally:GetModifierConstantManaRegen() return self:GetAbility():GetSpecialValueFor("mana_regen") end\nfunction modifier_aura_mage_creep_ally:GetModifierMagicalResistanceBonus() return self:GetAbility():GetSpecialValueFor("magic_resist") end'))
print("[4] auras criadas: aura_chief_warrior.lua, aura_mage_creep.lua")

# 5) spawners.lua: 20% creep especial
sp = os.path.join(MOD,"scripts","vscripts","libraries","spawners.lua")
b = rd(sp)
if "[barracas v1]" not in b:
    bk(sp)
    inj = '''    -- [barracas v1] creep especial (20%)
    if meleeLevel > 0 and RandomInt(1,100) <= 20 then
        local hChief = CreateUnitByName(unit, point, true, nil, nil, DOTA_TEAM_GOODGUYS)
        if hChief then
            pcall(function()
                hChief:SetModelScale(hChief:GetModelScale() * 1.5, 0)
                local nm = math.floor(hChief:GetMaxHealth() * 3)
                hChief:SetBaseMaxHealth(nm); hChief:SetMaxHealth(nm); hChief:SetHealth(nm)
                hChief:SetBaseDamageMin(math.floor(hChief:GetBaseDamageMin()*2))
                hChief:SetBaseDamageMax(math.floor(hChief:GetBaseDamageMax()*2))
            end)
            hChief:AddAbility("aura_chief_warrior")
            local a = hChief:FindAbilityByName("aura_chief_warrior"); if a then a:SetLevel(1) end
            hChief.targetWaypoint = waypointEntity
            ExecuteOrderFromTable({UnitIndex=hChief:GetEntityIndex(), OrderType=DOTA_UNIT_ORDER_ATTACK_MOVE, Position=waypoint, Queue=true})
        end
    end
    if rangedLevel > 0 and GameRules:GetDOTATime(false,false) > 420 and RandomInt(1,100) <= 20 then
        local hMage = CreateUnitByName(unit, point, true, nil, nil, DOTA_TEAM_GOODGUYS)
        if hMage then
            pcall(function()
                local nm = math.floor(hMage:GetMaxHealth() * 2)
                hMage:SetBaseMaxHealth(nm); hMage:SetMaxHealth(nm); hMage:SetHealth(nm)
            end)
            hMage:AddAbility("aura_mage_creep")
            local a = hMage:FindAbilityByName("aura_mage_creep"); if a then a:SetLevel(1) end
            hMage.targetWaypoint = waypointEntity
            ExecuteOrderFromTable({UnitIndex=hMage:GetEntityIndex(), OrderType=DOTA_UNIT_ORDER_ATTACK_MOVE, Position=waypoint, Queue=true})
        end
    end
    Spawner:CheckLycanFriends(keys)'''
    b = b.replace("    Spawner:CheckLycanFriends(keys)", inj, 1)
    wr(sp,b); print("[5] spawners.lua: injetado 20% creep especial")
else:
    print("[5] spawners.lua: ja tem [barracas v1] (ok)")

print("="*58); print("DONE barracas v1. Empacote o VPK e teste."); print("="*58)