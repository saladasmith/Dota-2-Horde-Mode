require("internal/cosmetic_content/cosmetic_info")

------------------------------------------------------------------------------------------------

CosmeticContent = CosmeticContent or class({})

------------------------------------------------------------------------------------------------

function CosmeticContent:Setup()
    if COSMETIC_CONTENT_ACTIVATED then return end
    COSMETIC_CONTENT_ACTIVATED = true

    self.EquippedSprays = {
        [0] = "ayaya",
        [1] = "ayaya",
        [2] = "ayaya",
        [3] = "ayaya",
        [4] = "ayaya",
    }

    self.EquippedSpraySounds = {
        [0] = "#dota_chatwheel_label_ayaya",
        [1] = "#dota_chatwheel_label_ayaya",
        [2] = "#dota_chatwheel_label_ayaya",
        [3] = "#dota_chatwheel_label_ayaya",
        [4] = "#dota_chatwheel_label_ayaya",
    }

    self.PlayerAvailableSprays = {}
    self.PlayerAvailableSounds = {}

    CosmeticContent:AddSpray(0, "ayaya")
    CosmeticContent:AddSpray(0, "pepehands_pepe")
    CosmeticContent:AddSpray(0, "anya")

    CosmeticContent:AddSound(0, "#dota_chatwheel_label_ayaya")
    CosmeticContent:AddSound(0, "#dota_chatwheel_label_Ephey_voice")

    CustomGameEventManager:RegisterListener("CosmeticContent:RequestVoiceLinePacks", Dynamic_Wrap(self, 'VoiceLinesRequested'))
    CustomGameEventManager:RegisterListener("CosmeticContent:EquipSpray", Dynamic_Wrap(self, 'EquipSpray'))
    CustomGameEventManager:RegisterListener("CosmeticContent:UpdateVoiceLines", Dynamic_Wrap(self, 'UpdateVoiceLines'))
end

------------------------------------------------------------------------------------------------

function CosmeticContent:VoiceLinesRequested(event)
    local player_id = event.PlayerID

    CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(player_id), "CosmeticContent:SetupLines", {data = {TI_2021, TI_2022, TI_2023, SPRAY_LINES}})
end

------------------------------------------------------------------------------------------------

function CosmeticContent:EquipSpray(event)
    local player_id = event.PlayerID
    local spray_id = event.spray_id

    if CosmeticContent:PlayerOwnsSpray(spray_id, player_id) then
        CosmeticContent:EquipSprayForPlayer(spray_id, player_id)
    else
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(player_id), "send_ability_error", {error = "You do not own this Spray"})
    end
end

------------------------------------------------------------------------------------------------

function CosmeticContent:UpdateVoiceLines(event)
    local player_id = event.PlayerID

    if PlayerResource:IsValidPlayerID(player_id) and event.active_lines then
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(player_id), "ChatWheel:UpdateAlllFavorites", {active_lines = event.active_lines})
        CosmeticContent:EquipSpraySound(player_id, event.active_lines["9"]["0"])
    end
end

------------------------------------------------------------------------------------------------

function CosmeticContent:EquipSpraySound(player_id, sound_id)
    if CosmeticContent:PlayerOwnsSound(sound_id, player_id) then
        CosmeticContent:EquipSpraySoundForPlayer(sound_id, player_id)
    else
        CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(player_id), "send_ability_error", {error = "You do not own this Voice Line"})
    end
end

------------------------------------------------------------------------------------------------

function CosmeticContent:EquipSprayForPlayer(spray_id, player_id)
    self.EquippedSprays[player_id] = spray_id
end

------------------------------------------------------------------------------------------------

function CosmeticContent:EquipSpraySoundForPlayer(sound_id, player_id)
    self.EquippedSpraySounds[player_id] = sound_id
end

------------------------------------------------------------------------------------------------

function CosmeticContent:PlayerOwnsSpray(spray_id, player_id)
    return self.PlayerAvailableSprays[player_id] and self.PlayerAvailableSprays[player_id][spray_id]
end

------------------------------------------------------------------------------------------------

function CosmeticContent:PlayerOwnsSound(sound_id, player_id)
    return self.PlayerAvailableSprays[player_id] and self.PlayerAvailableSprays[player_id][sound_id]
end

------------------------------------------------------------------------------------------------

function CosmeticContent:GetSprayParticleForPlayer(player_id)
    return SPRAY_LIST[self.EquippedSprays[player_id]]
end

------------------------------------------------------------------------------------------------

function CosmeticContent:GetSpraySoundForPlayer(player_id)
    return VOICE_LINES_LIST[self.EquippedSpraySounds[player_id]]
end

------------------------------------------------------------------------------------------------

function CosmeticContent:AddSpray(player_id, spray_id)
    self.PlayerAvailableSprays[player_id] = self.PlayerAvailableSprays[player_id] or {}
    self.PlayerAvailableSprays[player_id][spray_id] = true
end

------------------------------------------------------------------------------------------------

function CosmeticContent:AddSound(player_id, sound_id)
    self.PlayerAvailableSounds[player_id] = self.PlayerAvailableSounds[player_id] or {}
    self.PlayerAvailableSprays[player_id][sound_id] = true
end

------------------------------------------------------------------------------------------------

CosmeticContent:Setup()