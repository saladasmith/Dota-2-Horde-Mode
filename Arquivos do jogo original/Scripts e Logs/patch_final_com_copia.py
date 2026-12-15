# -*- coding: utf-8 -*-
r"""PATCH FINAL COM CÓPIA: corrige tudo e copia para a pasta de teste. Idempotente."""
import sys, os, re, shutil

MOD = sys.argv[1]
DST = r"C:\Program Files (x86)\Steam\steamapps\common\dota 2 beta\game\dota_addons\horde_mode_custom_habilities"

def rd(p): return open(p, encoding="utf-8", errors="replace").read()
def wr(p,t): open(p,"w",encoding="utf-8").write(t)
def bk(p):
    if os.path.exists(p) and not os.path.exists(p+".bak"): shutil.copy2(p,p+".bak")

def copy_to_dst(rel_path):
    """Copia arquivo do clone para a pasta de teste."""
    src = os.path.join(MOD, rel_path)
    dst = os.path.join(DST, rel_path)
    if not os.path.exists(src):
        print(f"  ⚠ {rel_path}: NÃO EXISTE no clone")
        return False
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copy2(src, dst)
    print(f"  ✓ {rel_path} copiado")
    return True

print("="*60)
print("PATCH FINAL COM CÓPIA")
print("="*60)

# ========================================
# 1. tower_buff.lua v5 (completo)
# ========================================
print("\n[1/6] Gerando tower_buff.lua v5...")
tb = os.path.join(MOD,"scripts","vscripts","tower_buff.lua")
bk(tb)
wr(tb, r'''-- tower_buff.lua v5: Mega Stats + 40% + rax + fountain + healCDR + Ancient HP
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
''')
print("  ✓ tower_buff.lua v5 gerado")

# ========================================
# 2. spawners.lua (tamanho 1.3x)
# ========================================
print("\n[2/6] Ajustando spawners.lua...")
sp = os.path.join(MOD,"scripts","vscripts","libraries","spawners.lua")
b = rd(sp)
bk(sp)
b = re.sub(r'hChief:SetModelScale\(hChief:GetModelScale\(\)\s*\*\s*[\d.]+', 
           'hChief:SetModelScale(hChief:GetModelScale() * 1.3', b)
b = re.sub(r'hMage:SetModelScale\(hMage:GetModelScale\(\)\s*\*\s*[\d.]+', 
           'hMage:SetModelScale(hMage:GetModelScale() * 1.3', b)
wr(sp,b)
print("  ✓ spawners.lua: creeps especiais 1.3x")

# ========================================
# 3. friendly_creeps_modifiers.txt (MaxLevel 20 + base única)
# ========================================
print("\n[3/6] Ajustando friendly_creeps_modifiers.txt...")
fm = os.path.join(MOD,"scripts","npc","horde_abilities","friendly_creeps_modifiers.txt")
f = rd(fm)
bk(fm)
f = re.sub(r'("creep_enhancer".*?"MaxLevel"\s*)"\d+"', r'\g<1>"20"', f, flags=re.S)
f = re.sub(r'("bonus_damage"\s*)"[^"]*"', r'\g<1>"10"', f)
f = re.sub(r'("bonus_attack_speed"\s*)"[^"]*"', r'\g<1>"8"', f)
f = re.sub(r'("bonus_armor"\s*)"[^"]*"', r'\g<1>"4"', f)
f = re.sub(r'("bonus_magic_res"\s*)"[^"]*"', r'\g<1>"5"', f)
f = re.sub(r'("bonus_health"\s*)"[^"]*"', r'\g<1>"150"', f)
f = re.sub(r'("damage_block"\s*)"[^"]*"', r'\g<1>"10"', f)
wr(fm,f)
print("  ✓ creep_enhancer KV: MaxLevel 20 + base única")

# ========================================
# 4. creep_enhancer.lua (base × nível) - CRÍTICO
# ========================================
print("\n[4/6] Ajustando creep_enhancer.lua...")
ce = os.path.join(MOD,"scripts","vscripts","units","friendly_creeps","creep_enhancer.lua")
bk(ce)
wr(ce, '''if creep_enhancer == nil then creep_enhancer = class({}) end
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
''')
print("  ✓ creep_enhancer.lua: base × nível (CRÍTICO)")

# ========================================
# 5. Copiar TODOS os arquivos para a pasta de teste
# ========================================
print("\n[5/6] Copiando arquivos para a pasta de teste...")
files_to_copy = [
    "scripts\\vscripts\\tower_buff.lua",
    "scripts\\vscripts\\libraries\\spawners.lua",
    "scripts\\npc\\horde_abilities\\friendly_creeps_modifiers.txt",
    "scripts\\vscripts\\units\\friendly_creeps\\creep_enhancer.lua",
]
for f in files_to_copy:
    copy_to_dst(f)

# ========================================
# 6. Verificação final
# ========================================
print("\n[6/6] Verificando arquivos na pasta de teste...")
for f in files_to_copy:
    dst_path = os.path.join(DST, f)
    if os.path.exists(dst_path):
        content = rd(dst_path)
        if "creep_enhancer.lua" in f:
            if "* lvl" in content:
                print(f"  ✓ {f}: patchado corretamente (tem '* lvl')")
            else:
                print(f"  ❌ {f}: AINDA É O ORIGINAL (não tem '* lvl')")
        elif "tower_buff.lua" in f:
            if "isAncient" in content and "ANCIENT_HP" in content:
                print(f"  ✓ {f}: v5 completo (tem isAncient e ANCIENT_HP)")
            else:
                print(f"  ❌ {f}: versão incompleta")
        else:
            print(f"  ✓ {f}: existe")
    else:
        print(f"  ❌ {f}: NÃO EXISTE na pasta de teste")

print("\n" + "="*60)
print("DONE. Agora teste no jogo:")
print("  dota_launch_custom_game horde_mode_custom_habilities Horde_2p; sv_cheats 1")
print("="*60)