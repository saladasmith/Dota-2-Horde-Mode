# -*- coding: utf-8 -*-
r"""FIX MEGA TOWER RADIANT: adiciona mega_tower_strafe em TODAS as torres de ataque dos Radiantes."""
import os, shutil

DST = r"C:\Program Files (x86)\Steam\steamapps\common\dota 2 beta\game\dota_addons\horde_mode_custom_habilities"
TB = os.path.join(DST, "scripts", "vscripts", "tower_buff.lua")

if not os.path.exists(TB):
    print("ERRO: pasta de teste nao encontrada:", TB)
    raise SystemExit(1)

if not os.path.exists(TB + ".bak"):
    shutil.copy2(TB, TB + ".bak")

print("="*60)
print("Escrevendo tower_buff.lua com MEGA TOWER STATS para Radiant...")
print("="*60)

open(TB, "w", encoding="utf-8").write(r'''-- tower_buff.lua: adiciona mega_tower_strafe em TODAS as torres de ataque (Radiant e Dire)
local BUFFED = {}
local MEGA = {}

local function isTarget(e)
    if not e or e:IsNull() or not e:IsBuilding() then return false end
    local n = e:GetUnitName() or ""
    -- Exclui apenas rax, ancient, fort, throne
    if n:find("rax") or n:find("ancient") or n:find("fort") or n:find("throne") then return false end
    return true
end

local function buffStats(e)
    local hp = e:GetMaxHealth()
    local dmin = e:GetBaseDamageMin()
    local dmax = e:GetBaseDamageMax()
    pcall(function() e:SetMaxHealth(math.floor(hp * 1.4)); e:SetHealth(math.min(e:GetHealth() * 1.4, e:GetMaxHealth())) end)
    pcall(function() e:SetBaseDamageMin(math.floor(dmin * 1.4)); e:SetBaseDamageMax(math.floor(dmax * 1.4)) end)
    pcall(function() e:SetPhysicalArmorBase(math.floor(e:GetPhysicalArmorValue(false) * 1.4)) end)
    pcall(function() e:SetBaseHealthRegen(e:GetHealthRegen() * 1.4) end)
end

-- DEBUG: imprimir nome de todas as torres
local DEBUGGED = {}
local function debugTowerName(e)
    local idx = e:entindex()
    if not DEBUGGED[idx] then
        DEBUGGED[idx] = true
        local n = e:GetUnitName() or "DESCONHECIDO"
        print("[TOWER_DEBUG] Torre detectada: " .. n .. " (index " .. idx .. ")")
    end
end

local function addMegaStats(e)
    local n = e:GetUnitName() or ""
    print("[MEGA_STATS] Verificando torre: " .. n)
    -- Adiciona em TODAS as torres que nao sao rax/ancient/fort/throne
    if not e:FindAbilityByName("mega_tower_strafe") then
        print("[MEGA_STATS] Adicionando mega_tower_strafe em: " .. n)
        local ab = e:AddAbility("mega_tower_strafe")
        if ab then
            ab:SetLevel(1)
            print("[MEGA_STATS] mega_tower_strafe adicionado com sucesso em: " .. n)
        else
            print("[MEGA_STATS] ERRO: nao foi possivel adicionar mega_tower_strafe em: " .. n)
        end
    else
        print("[MEGA_STATS] mega_tower_strafe ja existe em: " .. n)
    end
end

local function Think()
    for _, e in ipairs(Entities:FindAllByClassname("npc_dota_building")) do
        local idx = e:entindex()
        debugTowerName(e)
        if isTarget(e) then
            if not BUFFED[idx] then
                BUFFED[idx] = true
                pcall(buffStats, e)
                pcall(addMegaStats, e)
            elseif not MEGA[idx] then
                MEGA[idx] = true
                pcall(addMegaStats, e)
            end
        end
    end
    return 1.5
end

local REG = false
local function TryReg()
    if REG then return end
    local m = GameRules and GameRules:GetGameModeEntity()
    if m then
        REG = true
        m:SetThink(Think, "tower_buff_think", 0.5)
        print("[TOWER_BUFF] Think registrado com sucesso!")
    end
end

TryReg()
ListenToGameEvent("game_rules_state_change", TryReg, nil)
print("[TOWER_BUFF] Script carregado!")
''')

print("[OK] tower_buff.lua escrito com MEGA TOWER STATS para todas as torres")
print("     Abra o console do Dota e procure por [MEGA_STATS] e [TOWER_DEBUG]")
print("="*60)
print("Teste: dota_launch_custom_game horde_mode_custom_habilities Horde_2p; sv_cheats 1")