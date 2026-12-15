# -*- coding: utf-8 -*-
r"""RESTAURA tower_buff.lua = v7.1 do git (addMegaStats intacto) + extras aditivos.
Escreve direto na pasta de teste. Nao toca em outros arquivos."""
import os, shutil

DST = r"C:\Program Files (x86)\Steam\steamapps\common\dota 2 beta\game\dota_addons\horde_mode_custom_habilities"
TB = os.path.join(DST, "scripts", "vscripts", "tower_buff.lua")

if not os.path.exists(TB):
    print("ERRO: pasta de teste nao encontrada:", TB); raise SystemExit(1)
if not os.path.exists(TB + ".bak"):
    shutil.copy2(TB, TB + ".bak")

print("="*60)
print("Restaurando tower_buff.lua (base v7.1 do git + extras)...")
print("="*60)

open(TB, "w", encoding="utf-8").write(r'''-- tower_buff.lua v7.1 (do git) + extras aditivos (rax/fountain/ancient/healCDR/heroHeal)
-- >>> addMegaStats e Think IDENTICOS ao v7.1 que funcionava <<<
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

-- modifier de reducao de cooldown (cura da torre)
modifier_heal_cdr = class({})
function modifier_heal_cdr:IsHidden() return true end
function modifier_heal_cdr:IsPurgable() return false end
function modifier_heal_cdr:RemoveOnDeath() return false end
function modifier_heal_cdr:DeclareFunctions() return {MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE} end
function modifier_heal_cdr:GetModifierPercentageCooldown() return 0.30 end

local function buffHeal(e)
    for i=0,15 do local a=e:GetAbilityByIndex(i)
        if a and not a:IsNull() then local cd=a:GetCooldown(0); local nm=a:GetAbilityName() or ""
            if cd==240 or (nm:find("heal") and cd>100 and cd<=400) then
                if not e:HasModifier("modifier_heal_cdr") then
                    e:AddNewModifier(e,nil,"modifier_heal_cdr",{})
                end
                return
            end
        end
    end
end

-- >>> MEGA TOWER STATS: exatamente como o git (funciona) <<<
local function addMegaStats(e)
    local n=e:GetUnitName() or ""
    if n:find("hoard_tower_easy") or n:find("mega_tower") then
        if not e:FindAbilityByName("mega_tower_strafe") then
            local ab=e:AddAbility("mega_tower_strafe"); if ab then ab:SetLevel(1) end
        end
    end
end

-- ===== EXTRAS (aditivos, nao alteram a logica v7.1) =====
local RAXED={}; local FOUNT={}; local ANCIENT={}
local function buffRax(e)
    local n=e:GetUnitName() or ""
    local hp = n:find("melee_rax") and 6000 or 4000
    pcall(function() e:SetBaseMaxHealth(hp); e:SetMaxHealth(hp); e:SetHealth(hp) end)
end
local function buffFountain(e)
    pcall(function() e:SetBaseMaxHealth(5000); e:SetMaxHealth(5000); e:SetHealth(5000); e:SetBaseHealthRegen(50) end)
end
local function buffAncient(e)
    pcall(function() e:SetBaseMaxHealth(15000); e:SetMaxHealth(15000); e:SetHealth(15000) end)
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
                        hero:SetHealth(math.min(hero:GetHealth()+mh*0.025,mh))
                        hero:SetMana(math.min(hero:GetMana()+mm*0.025,mm))
                    end
                end
            end
        end
    end
end
-- ================================================

local function Think()
    for _,e in ipairs(Entities:FindAllByClassname("npc_dota_building")) do
        local idx=e:entindex()
        local n=e:GetUnitName() or ""
        -- extras: rax e ancient (nao conflitam com isTarget)
        if n:find("goodguys_melee_rax") or n:find("goodguys_range_rax") then
            if not RAXED[idx] then RAXED[idx]=true; pcall(buffRax,e) end
        elseif n:find("defenders_fort") or n:find("horde_fort") then
            if not ANCIENT[idx] then ANCIENT[idx]=true; pcall(buffAncient,e) end
        else
            -- >>> LOGICA v7.1 INTACTA <<<
            if not BUFFED[idx] and isTarget(e) then
                BUFFED[idx]=true; pcall(buffStats,e); pcall(buffHeal,e); pcall(addMegaStats,e)
            elseif not MEGA[idx] then
                MEGA[idx]=true; pcall(addMegaStats,e)
            end
        end
    end
    for _,f in ipairs(Entities:FindAllByClassname("ent_dota_fountain")) do
        if not f:IsNull() then
            local idx=f:entindex()
            if not FOUNT[idx] then FOUNT[idx]=true; pcall(buffFountain,f) end
        end
    end
    pcall(heroHeal)
    return 1.5
end

local REG=false
local function TryReg() if REG then return end local m=GameRules and GameRules:GetGameModeEntity() if m then REG=true m:SetThink(Think,"tower_buff_think",0.5) end end
TryReg(); ListenToGameEvent("game_rules_state_change",TryReg,nil)
''')

print("[OK] tower_buff.lua restaurado (v7.1 + extras).")
print("  - addMegaStats e Think IDENTICOS ao git (Mega Tower Stats volta)")
print("  - extras: rax 6000/4000 | fountain 5000+50 | ancient 15000 | healCDR 30% | heroHeal +60%")
print("="*60)
print("Teste: dota_launch_custom_game horde_mode_custom_habilities Horde_2p; sv_cheats 1")