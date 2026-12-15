LinkLuaModifier("modifier_item_horde_aegis", "items/item_horde_aegis.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_item_horde_aegis_pfx", "items/item_horde_aegis.lua", LUA_MODIFIER_MOTION_NONE)
--------------------------------------------------------------------------------------------------------
item_horde_aegis = item_horde_aegis or class({})

function item_horde_aegis:OnSpellStart()
	local caster = self:GetCaster()
	caster:AddNewModifier(caster, self, "modifier_item_horde_aegis", {
		duration = self:GetSpecialValueFor("disappear_time"),
		reincarnate_time = self:GetSpecialValueFor("reincarnate_time"),
		vision_radius = self:GetSpecialValueFor("vision_radius"),
		disappear_time = self:GetSpecialValueFor("disappear_time")
	})
	caster:AddNewModifier(caster, self, "modifier_item_horde_aegis_pfx", {})
	self:SpendCharge(FrameTime())
	EmitSoundOn("HordeAegis.Consumed", caster)
end

--------------------------------------------------------------------------------------------------------
modifier_item_horde_aegis = modifier_item_horde_aegis or class({})

function modifier_item_horde_aegis:OnCreated( params )
	self.reincarnate_time = params.reincarnate_time
	self.vision_radius = params.vision_radius
	self.disappear_time = params.disappear_time
end

function modifier_item_horde_aegis:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_REINCARNATION,
		MODIFIER_EVENT_ON_DEATH
	}
end

function modifier_item_horde_aegis:GetTexture()
    return "item_aegis"
end

function modifier_item_horde_aegis:GetPriority()
	return 100
end

function modifier_item_horde_aegis:ReincarnateTime()
	return self.reincarnate_time
end

function modifier_item_horde_aegis:OnDeath(params)
	local hUnit = params.unit

	if hUnit ~= self:GetParent() and hUnit:GetCloneSource() ~= self:GetParent() then
		return 0
	end

	if hUnit:IsClone() then hUnit = hUnit:GetCloneSource() end

	EmitSoundOn("HordeAegis.DeathWatch", hUnit)
	local nAegisFX = ParticleManager:CreateParticle("particles/items_fx/aegis_timer.vpcf", PATTACH_ABSORIGIN_FOLLOW, hUnit)
	ParticleManager:SetParticleControl(nAegisFX, 1, Vector(self.reincarnate_time+0.2, 0, 0))
	ParticleManager:ReleaseParticleIndex(nAegisFX)

	AddFOWViewer(hUnit:GetTeamNumber(), hUnit:GetAbsOrigin(), self.vision_radius, self.reincarnate_time, false)

	if IsServer() then
		hUnit:SetTimeUntilRespawn(self.reincarnate_time - FrameTime())
	end
	
	Timers:CreateTimer(FrameTime(), function()
		self:Destroy()
	end)
end

function modifier_item_horde_aegis:IsPurgable() return false end
function modifier_item_horde_aegis:IsPurgeException() return false end
function modifier_item_horde_aegis:RemoveOnDeath() return false end

function modifier_item_horde_aegis:OnDestroy()
	if not IsServer() then return end
	if self:GetParent():IsAlive() then
		self:GetParent():AddNewModifier(self:GetParent(), nil, "modifier_aegis_regen", {duration = 5})
		self:GetParent():EmitSound("Aegis.Expire")
		self:GetParent():RemoveModifierByName("modifier_item_horde_aegis_pfx")
	end
end

--------------------------------------------------------------------------------------------------------
modifier_item_horde_aegis_pfx = modifier_item_horde_aegis_pfx or class({})

function modifier_item_horde_aegis_pfx:IsHidden() return true end
function modifier_item_horde_aegis_pfx:IsPurgable() return false end
function modifier_item_horde_aegis_pfx:IsPurgeException() return false end
function modifier_item_horde_aegis_pfx:RemoveOnDeath() return false end

function modifier_item_horde_aegis_pfx:DeclareFunctions() return {
	MODIFIER_EVENT_ON_RESPAWN,
} end

function modifier_item_horde_aegis_pfx:OnRespawn(keys)
	if not IsServer() then return end

	if keys.unit == self:GetParent() then
		self:PlayEffects()
		self:Destroy()
	end
end

function modifier_item_horde_aegis_pfx:PlayEffects(keys)
	if not IsServer() then return end

	local particle = ParticleManager:CreateParticle("particles/items_fx/aegis_respawn.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:ReleaseParticleIndex(particle)
end