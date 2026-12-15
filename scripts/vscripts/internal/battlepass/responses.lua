--[[ Available triggers:
* OnMoveOrder
* OnAttackOrder
* OnBuyback
* OnDeath
* OnSpawn
* OnFirstSpawn
* OnTakeDamage
* OnHeroKill
* OnCreepKill
* OnCreepDeny
* OnAbilityCast
* OnArcaneRune
* OnDoubleDamageRune
* OnBountyRune
* OnHasteRune
* OnIllusionRune
* OnInvisibilityRune
* OnRegenRune
* OnFirstBlood
* OnItemPurchased
* OnItemPickup
* OnVictory
* OnDefeat
]]

LinkLuaModifier("modifier_responses", "scripts/vscripts/internal/battlepass/responses.lua", LUA_MODIFIER_MOTION_NONE)
require("internal/battlepass/voices/axe_voice_responses")

-----------------------------------------------------------------------------------------------------------------------

local VO_DEFAULT_COOLDOWN = 6


if VoiceEvents == nil then
    VoiceEvents = class({})
end

function VoiceEvents:Start()
    if not VoiceEvents.started then
        VoiceEvents.started = true
    end

    VoiceEvents.responses = {}

    -- Create dummy with response modifier to hook to events
    local dummy = CreateUnitByName('npc_dota_thinker', Vector(0,0,0), false, nil, nil, DOTA_TEAM_GOODGUYS)
    local modifier = dummy:AddNewModifier(nil, nil, "modifier_responses", {})

    -- Hook up event handler
    modifier.FireOutput = function(outputName, data) self:FireOutput(outputName, data) end

    -- Listen for unit spawns
    ListenToGameEvent("npc_spawned", function(context, event) self:FireOutput('OnUnitSpawn', event) end, self)
    ListenToGameEvent("dota_rune_activated_server", function(context, event) self:FireOutput('OnRunePickup', event) end, self)
    ListenToGameEvent("dota_item_purchased", function(context, event) self:FireOutput('OnItemPurchased', event) end, self)
    ListenToGameEvent("dota_item_picked_up", function(context, event) self:FireOutput('OnItemPickup', event) end, self)
    ListenToGameEvent("game_rules_state_change", function(context, event) self:FireOutput('OnGameRulesStateChange', event) end, self)
    
end

-- Wrap events in dynamic_wraps
function VoiceEvents:FireOutput(outputName, data)
    if VoiceEvents[outputName] ~= nil then
        Dynamic_Wrap(VoiceEvents, outputName)(self, data)
    end
end

function VoiceEvents:RegisterUnit(unitName, configFile)
    -- Load unit config
    VoiceEvents.responses[unitName] = configFile
end

function VoiceEvents:PlayTrigger(responses, response_rules, unit)
    local lastCast = response_rules.lastCast or 0
    local cooldown = response_rules.Cooldown or VO_DEFAULT_COOLDOWN
    local allChat = response_rules.Global or false
    local delay = response_rules.Delay or 0

    --Prevents overlap
    local priorityCooldown = 1.5 + delay

    local lastSound = responses.lastSound or 0
    local lastCooldown = responses.Cooldown or 0 

    local global = true
    if response_rules.Global ~= nil then
        global = response_rules.Global
    end

    if response_rules.DefaultVoices == nil then return end

    -- Check cooldown
    local gameTime = GameRules:GetGameTime()
    if gameTime - lastSound < lastCooldown and priority == 0 then
        return
    end

    if gameTime - lastSound < priorityCooldown and priority < 2 then
        return
    end

    if gameTime - lastCast < cooldown then
        return
    end

    responses.lastSound = gameTime
    if cooldown > VO_DEFAULT_COOLDOWN then
        responses.Cooldown = VO_DEFAULT_COOLDOWN
    else
        responses.Cooldown = cooldown
    end
    response_rules.lastCast = gameTime

    -- Get total weight of sounds
    local total_weight = response_rules.total_weight
    if total_weight == nil then
        response_rules.total_weight = 0
        for sound, weight in pairs(response_rules.Sounds) do
            response_rules.total_weight = response_rules.total_weight + weight
        end
        total_weight = response_rules.total_weight
    end

    -- Selected a sound by weight
    local selection = RandomInt(1, total_weight)
    local count = 0
    for soundName, weight in pairs(response_rules.Sounds) do
        count = count + weight
        if count >= selection then
            return Timers:CreateTimer(delay, function () self:PlaySound(soundName, unit, allChat, global) end)
        end
    end
end

function VoiceEvents:TriggerSound(triggerName, unit, responses)
    local response_rules = responses[triggerName]
    if response_rules ~= nil then
        self:PlayTrigger(responses, response_rules, unit)
    end
end

function VoiceEvents:TriggerSoundSpecial(triggerName, special, unit, responses)
    local response_rules = responses[triggerName]
    if response_rules ~= nil then
        if response_rules[special] then
            self:PlayTrigger(responses, response_rules[special], unit)
        end
    end
end

function VoiceEvents:PlaySound(soundName, unit, allChat, global)
    --print("Playing sound", soundName, allChat, global, unit)
    if not IsServer() then return end
   
    if allChat then
        EmitSoundOn(soundName,unit)
    else
        local playerID = unit:GetPlayerOwnerID()
        local player = PlayerResource:GetPlayer(playerID)
        if playerID >= 0 and player then
            EmitSoundOnClient(soundName, player)
        end
    end
end
--================================================================================
-- EVENT HANDLERS
--================================================================================
function VoiceEvents:OnOrder(order)
    local unitResponses = VoiceEvents.responses[order.unit:GetUnitName()]
    if unitResponses ~= nil then
        -- Move order
        if order.order_type == DOTA_UNIT_ORDER_MOVE_TO_POSITION
          or order.order_type == DOTA_UNIT_ORDER_MOVE_TO_TARGET
          or order.order_type == DOTA_UNIT_ORDER_ATTACK_MOVE then
            self:TriggerSound("OnMoveOrder", order.unit, unitResponses)
        end

        -- Attack order
        if order.order_type == DOTA_UNIT_ORDER_ATTACK_TARGET then
            self:TriggerSound("OnAttackOrder", order.unit, unitResponses)
        end

        -- Buyback
        if order.order_type == DOTA_UNIT_ORDER_BUYBACK then
            self:TriggerSound("OnBuyback", order.unit, unitResponses)
        end
    end
end

function VoiceEvents:OnUnitDeath(event)
    -- Unit death
    local unitResponses = VoiceEvents.responses[event.unit:GetUnitName()]
    if unitResponses ~= nil and not event.unit:IsIllusion() then
        if event.unit:IsReincarnating() then 
            self:TriggerSound("OnReincarnate", event.unit, unitResponses)
        else
            self:TriggerSound("OnDeath", event.unit, unitResponses)
        end
    end

    -- Unit kill
    if event.attacker then
        unitResponses = VoiceEvents.responses[event.attacker:GetUnitName()]
        if unitResponses ~= nil then
            if event.unit:IsRealHero() then
                if GetTeamHeroKills(DOTA_TEAM_GOODGUYS) + GetTeamHeroKills(DOTA_TEAM_BADGUYS) == 1 then
                    self:TriggerSound("OnFirstBlood", event.attacker, unitResponses)
                else
                    self:TriggerSound("OnHeroKill", event.attacker, unitResponses)
                end
            else
                if event.unit:GetTeam() == event.attacker:GetTeam() then
                    self:TriggerSound("OnCreepDeny", event.attacker, unitResponses)
                else
                    self:TriggerSound("OnCreepKill", event.attacker, unitResponses)
                end
            end
        end
    end
end

function VoiceEvents:OnUnitSpawn(event)
    local unit = EntIndexToHScript(event.entindex)
    local unitResponses = VoiceEvents.responses[unit:GetUnitName()]

    if unitResponses ~= nil and not unit:IsIllusion() then
        -- Check first spawn or not
        if unit._responseFirstSpawn then
            self:TriggerSound("OnSpawn", unit, unitResponses)
        else
            self:TriggerSound("OnFirstSpawn", unit, unitResponses)
            unit._responseFirstSpawn = true
        end
    end
end

function VoiceEvents:OnTakeDamage(event)
    local unitResponses = VoiceEvents.responses[event.unit:GetUnitName()]
    if unitResponses ~= nil and not event.unit:IsIllusion() then
        -- Only trigger on hero or tower damage
        local attacker = event.attacker
        if attacker and attacker ~= event.unit then
            if attacker:IsHero() or attacker:IsTower() then
                self:TriggerSound("OnTakeDamage", event.unit, unitResponses)
            end
        end
    end
end

function VoiceEvents:OnAbilityExecuted(event)
    local unitResponses = VoiceEvents.responses[event.unit:GetUnitName()]
    if unitResponses ~= nil then
        self:TriggerSoundSpecial("OnAbilityCast", event.ability:GetAbilityName(), event.unit, unitResponses)
    end
end

function VoiceEvents:OnRunePickup(event)
    local unit = PlayerResource:GetSelectedHeroEntity(event.PlayerID)
    local unitResponses = VoiceEvents.responses[unit:GetUnitName()]
    if unitResponses then
        if event.rune == DOTA_RUNE_DOUBLEDAMAGE then
            self:TriggerSound("OnDoubleDamageRune", unit, unitResponses)
        elseif event.rune == DOTA_RUNE_HASTE then
            self:TriggerSound("OnHasteRune", unit, unitResponses)
        elseif event.rune == DOTA_RUNE_ILLUSION then
            self:TriggerSound("OnIllusionRune", unit, unitResponses)
        elseif event.rune == DOTA_RUNE_INVISIBILITY then
            self:TriggerSound("OnInvisibilityRune", unit, unitResponses)
        elseif event.rune == DOTA_RUNE_REGENERATION then
            self:TriggerSound("OnRegenRune", unit, unitResponses)
        elseif event.rune == DOTA_RUNE_BOUNTY then
            self:TriggerSound("OnBountyRune", unit, unitResponses)
        elseif event.rune == DOTA_RUNE_ARCANE  then
            self:TriggerSound("OnArcaneRune", unit, unitResponses)
        end
    end
end

function VoiceEvents:OnItemPurchased(event)
    local hero = PlayerResource:GetSelectedHeroEntity(event.PlayerID)
    local unitResponses = VoiceEvents.responses[hero:GetUnitName()]
    if unitResponses then
        self:TriggerSoundSpecial("OnItemPurchased", event.itemname, hero, unitResponses)
    end
end


function VoiceEvents:OnItemPickup(event)
    local hero = PlayerResource:GetSelectedHeroEntity(event.PlayerID)
    local item = EntIndexToHScript(event.ItemEntityIndex)
    local unitResponses = VoiceEvents.responses[hero:GetUnitName()]
    if unitResponses then
        if item:GetPurchaser() == hero then
            self:TriggerSoundSpecial("OnItemPickup", event.itemname, hero, unitResponses)
        end
    end
end

function VoiceEvents:OnGameRulesStateChange()
    local state = GameRules:State_Get()

    if state >= DOTA_GAMERULES_STATE_POST_GAME then
        -- Figure out winner
        local winner = DOTA_TEAM_GOODGUYS
        local ancients = Entities:FindAllByClassname("npc_dota_fort")
        if ancients[1] then
            winner = ancients[1]:GetTeam()
        end

        -- Loop over heroes
        local heroes = HeroList:GetAllHeroes()
        for _, hero in pairs(heroes) do
            -- Check if unit has responses
            local responses = VoiceEvents.responses[hero:GetUnitName()]
            if responses then
                -- Figure out win or loss
                if hero:GetTeam() == winner then
                    self:TriggerSound("OnVictory", hero, responses)
                else
                    self:TriggerSound("OnDefeat", hero, responses)
                end
            end
        end
    end
end

---------------------------------------------------------------------------------------------------------
---------------------------------------------------------------------------------------------------------

modifier_responses = class({})

---------------------------------------------------------------------------------------------------------

function modifier_responses:IsHidden() return false end
function modifier_responses:IsPurgable() return false end
function modifier_responses:IsPermanent() return true end

---------------------------------------------------------------------------------------------------------

function modifier_responses:CheckState()
    return {
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_UNSELECTABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true
    }
end

---------------------------------------------------------------------------------------------------------

function modifier_responses:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ORDER,
        MODIFIER_EVENT_ON_DEATH,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_EVENT_ON_ABILITY_EXECUTED
    }
end

---------------------------------------------------------------------------------------------------------

function modifier_responses:OnOrder(event) self.FireOutput('OnOrder', event) end
function modifier_responses:OnDeath(event) self.FireOutput('OnUnitDeath', event) end
function modifier_responses:OnTakeDamage(event) self.FireOutput('OnTakeDamage', event) end
function modifier_responses:OnAbilityExecuted(event) self.FireOutput('OnAbilityExecuted', event) end