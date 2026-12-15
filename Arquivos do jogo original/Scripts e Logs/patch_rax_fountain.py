# -*- coding: utf-8 -*-
r"""PATCH rax+fountain v2: HP das barracas Radiant + regen extra na fountain (Lua). Idempotente."""
import sys, os, shutil
MOD = sys.argv[1]
def wr(p,t): open(p,"w",encoding="utf-8").write(t)
def bk(p):
    if os.path.exists(p) and not os.path.exists(p+".bak"): shutil.copy2(p,p+".bak")

print("="*56); print("PATCH rax + fountain (Lua)"); print("="*56)

tb = os.path.join(MOD,"scripts","vscripts","tower_buff.lua")
bk(tb)
wr(tb, r'''-- tower_buff.lua v2: +40% predios, HP das rax, Mega Stats, regen extra na fountain
local HP_RAX_MELEE  = 8000   -- << ajuste aqui o HP da barraca de GUERREIROS
local HP_RAX_RANGED = 6000   -- << ajuste aqui o HP da barraca de MAGOS
local FOUNTAIN_HP_S = 3      -- << % do HP max por segundo extra na fountain
local FOUNTAIN_MANA_S = 3    -- << % da mana max por segundo extra na fountain

local BUFFED={}; local RAXED={}; local MEGA={}
local function isBuilding(e) return e and not e:IsNull() and e:IsBuilding() end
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
local function buffStats(e)
    local hp=e:GetMaxHealth(); local dmin=e:GetBaseDamageMin(); local dmax=e:GetBaseDamageMax()
    pcall(function() e:SetBaseMaxHealth(math.floor(hp*1.4)); e:SetMaxHealth(math.floor(hp*1.4)); e:SetHealth(math.min(e:GetHealth()*1.4,e:GetMaxHealth())) end)
    pcall(function() e:SetBaseDamageMin(math.floor(dmin*1.4)); e:SetBaseDamageMax(math.floor(dmax*1.4)) end)
    pcall(function() e:SetBaseHealthRegen(e:GetHealthRegen()*1.4) end)
end
local function buffRax(e,kind)
    local hp = (kind=="melee") and HP_RAX_MELEE or HP_RAX_RANGED
    pcall(function() e:SetBaseMaxHealth(hp); e:SetMaxHealth(hp); e:SetHealth(hp) end)
end
local function addMegaStats(e)
    local n=name(e)
    if n:find("hoard_tower_easy") or n:find("mega_tower") then
        if not e:FindAbilityByName("mega_tower_strafe") then
            local ab=e:AddAbility("mega_tower_strafe"); if ab then ab:SetLevel(1) end
        end
    end
end
local function Think()
    for _,e in ipairs(Entities:FindAllByClassname("npc_dota_building")) do
        local idx=e:entindex()
        local rax=isRax(e)
        if rax then
            if not RAXED[idx] then RAXED[idx]=true; pcall(buffRax,e,rax) end
        elseif isTower(e) then
            if not BUFFED[idx] then BUFFED[idx]=true; pcall(buffStats,e); pcall(addMegaStats,e)
            elseif not MEGA[idx] then MEGA[idx]=true; pcall(addMegaStats,e) end
        end
    end
    -- regen extra na fountain (cura de heroi e mana alem do padrao da engine)
    for f=0,1 do
        local fountains=Entities:FindAllByClassname("ent_dota_fountain")
        for _,ft in ipairs(fountains) do
            if not ft:IsNull() then
                local fp=ft:GetAbsOrigin()
                for h=0,DOTA_MAX_TEAM_PLAYERS-1 do
                    local hero=PlayerResource:GetSelectedHeroEntity(h)
                    if hero and IsValidEntity(hero) and hero:GetTeamNumber()==DOTA_TEAM_GOODGUYS then
                        if (hero:GetAbsOrigin()-fp):Length2D() < 1200 then
                            local mh=hero:GetMaxHealth(); local mm=hero:GetMaxMana()
                            local nh=math.min(hero:GetHealth()+mh*FOUNTAIN_HP_S*0.5, mh)
                            local nm=math.min(hero:GetMana()+mm*FOUNTAIN_MANA_S*0.5, mm)
                            hero:SetHealth(nh); hero:SetMana(nm)
                        end
                    end
                end
            end
        end
    end
    return 0.5
end
local REG=false
local function TryReg() if REG then return end local m=GameRules and GameRules:GetGameModeEntity() if m then REG=true m:SetThink(Think,"tower_buff_think",0.5) end end
TryReg(); ListenToGameEvent("game_rules_state_change",TryReg,nil)
'''); print("[OK] tower_buff.lua v2: rax HP + fountain heal + (mantem +40%/Mega)")

print("="*56); print("DONE. Copie tower_buff.lua p/ dota_addons e teste."); print("="*56)