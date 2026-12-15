LinkLuaModifier("modifier_item_tome_of_speed", "items/item_tome_of_speed.lua", LUA_MODIFIER_MOTION_NONE)

-----------------------------------------------------------------------------------------------------------

item_tome_of_speed = class({})

-----------------------------------------------------------------------------------------------------------

function item_tome_of_speed:CastFilterResult()
	local hCaster = self:GetCaster()

    if hCaster:HasModifier("modifier_item_tome_of_speed") and hCaster:GetModifierStackCount("modifier_item_tome_of_speed", hCaster) >= self:GetSpecialValueFor("max_stacks") then
        return UF_FAIL_CUSTOM
    end

    return UF_SUCCESS
end

-----------------------------------------------------------------------------------------------------------

function item_tome_of_speed:GetCustomCastError()
	return "#dota_hud_error_tome_of_speed_max_stacks"
end

-----------------------------------------------------------------------------------------------------------

function item_tome_of_speed:OnSpellStart()
    local hCaster = self:GetCaster()

    hCaster:AddNewModifier(hCaster, self, "modifier_item_tome_of_speed", {duration = -1})

    
    local nConsumedFX = ParticleManager:CreateParticle("particles/items2_fx/butterfly_active.vpcf", PATTACH_ABSORIGIN_FOLLOW, hCaster)
    ParticleManager:SetParticleControlEnt(nConsumedFX, 0, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
    ParticleManager:SetParticleControlEnt(nConsumedFX, 1, hCaster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
    ParticleManager:ReleaseParticleIndex(nConsumedFX)

    EmitSoundOn("DOTA_Item.TomeOfSpeed", hCaster)

    self:SpendCharge(FrameTime())
end

-----------------------------------------------------------------------------------------------------------

modifier_item_tome_of_speed = class({})

-----------------------------------------------------------------------------------------------------------

function modifier_item_tome_of_speed:RemoveOnDeath()            return false end
function modifier_item_tome_of_speed:AllowIllusionDuplicate()   return true end
function modifier_item_tome_of_speed:IsPermanent()              return true end

-----------------------------------------------------------------------------------------------------------

function modifier_item_tome_of_speed:OnCreated(kv)
    local hKV = GetAbilityKeyValuesByName("item_tome_of_speed")

    self.nMoveSpeed = hKV["AbilityValues"]["move_speed"]
    self.nMaxStacks = hKV["AbilityValues"]["max_stacks"]

    if not IsServer() then return end

    if not self:GetAbility() then
        local hOwner = PlayerResource:GetSelectedHeroEntity(self:GetParent():GetPlayerOwnerID())
        hMod = hOwner:FindModifierByName(self:GetName())

        self.nMoveSpeed = hMod.nMoveSpeed
        self.nMaxStacks = hMod.nMaxStacks
        self:SetStackCount(hMod:GetStackCount())
    end

    if self:GetStackCount() > 0 then return end

    self:SetStackCount(1)
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_tome_of_speed:OnRefresh(kv)
    if not IsServer() then return end
    self:SetStackCount(math.min(self:GetStackCount() + 1, self.nMaxStacks or 0))
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_tome_of_speed:DeclareFunctions()
	return {MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT}
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_tome_of_speed:GetModifierMoveSpeedBonus_Constant()
    return self:GetStackCount() * self.nMoveSpeed or 0
end

-----------------------------------------------------------------------------------------------------------

function modifier_item_tome_of_speed:GetTexture()
    return "item_tome_of_speed"
end