LinkLuaModifier( "modifier_horde_high_five_requested", "heroes/hero_cosmetic/horde_high_five", LUA_MODIFIER_MOTION_NONE )

------------------------------------------------------------------------------------------

HIGH_FIVE_FAIL = 0
HIGH_FIVE_SUCCESS = 1

------------------------------------------------------------------------------------------

horde_high_five = class({})

------------------------------------------------------------------------------------------

function horde_high_five:Precache( context )
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_1_overhead.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_2_overhead.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_3_overhead.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_4_overhead.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_5_overhead.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_dt_overhead.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_nemestice_overhead.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_lava_overhead.vpcf", context)

	PrecacheResource("particle", "particles/battlepass/high_five/high_five_1_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_2_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_3_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_4_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_5_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_dt_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_nemestice_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_lava_travel.vpcf", context)

	PrecacheResource("particle", "particles/battlepass/high_five/high_five_6_overhead.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_7_overhead.vpcf", context)
	PrecacheResource("particle", "battlepass/high_five/high_five_8_overhead.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_agh_2021_overhead.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_radiant_tower_overhead.vpcf", context)
	
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_6_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_7_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_8_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_agh_2021_travel.vpcf", context)
	PrecacheResource("particle", "particles/battlepass/high_five/high_five_radiant_tower_travel.vpcf", context)
end

------------------------------------------------------------------------------------------

function horde_high_five:Spawn()
	if IsClient() then return end
	self:SetLevel(1)
end

------------------------------------------------------------------------------------------

function horde_high_five:IsStealable()
	return false
end

------------------------------------------------------------------------------------------

function horde_high_five:IsCosmetic(hEntity)
	return true
end

------------------------------------------------------------------------------------------

function horde_high_five:OnSpellStart()
	local caster = self:GetCaster()
	local request_duration = self:GetSpecialValueFor("request_duration")
	caster:AddNewModifier(caster, self, "modifier_horde_high_five_requested", {duration = request_duration})
end

------------------------------------------------------------------------------------------

function horde_high_five:OnProjectileHit_ExtraData(hTarget, vLocation, extra)
	if not hTarget then
		return 0
	end

	local caster = self:GetCaster()
	if extra.Sound == 1 then
		EmitSoundOnLocationWithCaster(vLocation, "high_five.impact", caster)
		self:ChatHandler(caster:GetPlayerOwnerID(), extra.pid, HIGH_FIVE_SUCCESS)
	end

	self:EndCooldown()
	self:StartCooldown(1)
	return true
end

------------------------------------------------------------------------------------------

function horde_high_five:ChatHandler(p1, p2, ChatType)
	local sFail = "p1 tried to High Five but was left hanging."
	local sSuccess = "p1 and p2 just High Fived."

	local p1Color = HeroSlotColor[p1]
    local p2Color = HeroSlotColor[p2]
    if GameRules.CurrentPlayerColors and GameRules.CurrentPlayerColors[p1] then
        pingerColor = GameRules.CurrentPlayerColors[p1]
    end

	if ChatType == HIGH_FIVE_FAIL then
		local p1Color = HeroSlotColor[p1]
	    if GameRules.CurrentPlayerColors and GameRules.CurrentPlayerColors[p1] then
	        p1Color = GameRules.CurrentPlayerColors[p1]
	    end
		local h1 = PlayerResource:GetPlayer(p1):GetAssignedHero():GetName()
		local sPlayerFail = "<font color='p1Color'>" .. hPlayerNames[p1] .. " (" .. npcToHeroName[h1] .. ")</font>"
		local message = string.gsub(sFail, "p1", sPlayerFail)
		message = string.gsub(message, "p1Color", p1Color)
		GameRules:SendCustomMessage(message, 0, 0)
	else
		local p1Color = HeroSlotColor[p1]
	    local p2Color = HeroSlotColor[p2]
	    if GameRules.CurrentPlayerColors and GameRules.CurrentPlayerColors[p1] then
	        p1Color = GameRules.CurrentPlayerColors[p1]
	        p2Color = GameRules.CurrentPlayerColors[p2]
	    end
		local h1 = PlayerResource:GetPlayer(p1):GetAssignedHero():GetName()
		local h2 = PlayerResource:GetPlayer(p2):GetAssignedHero():GetName()
		local sPlayer1Success = "<font color='p1Color'>" .. hPlayerNames[p1] .. " (" .. npcToHeroName[h1] .. ")</font>"
		local sPlayer2Success = "<font color='p2Color'>" .. hPlayerNames[p2] .. " (" .. npcToHeroName[h2] .. ")</font>"
		local message = string.gsub(string.gsub(sSuccess, "p1", sPlayer1Success), "p2", sPlayer2Success)
		message = string.gsub(message, "p1Color", p1Color)
		message = string.gsub(message, "p2Color", p2Color)
		GameRules:SendCustomMessage(message, 0, 0)
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------

modifier_horde_high_five_requested = class({})

------------------------------------------------------------------------------------------

function modifier_horde_high_five_requested:IsHidden()		return true end
function modifier_horde_high_five_requested:IsPurgable()	return false end

------------------------------------------------------------------------------------------

function modifier_horde_high_five_requested:OnCreated( kv )
	if not IsServer() then return end
	local parent = self:GetParent()
	self.think_interval = self:GetAbility():GetSpecialValueFor("think_interval")
	self.acknowledge_range = self:GetAbility():GetSpecialValueFor("acknowledge_range")
	self.high_five_speed = self:GetAbility():GetSpecialValueFor("high_five_speed")
	self.acknowledged_cooldown = self:GetAbility():GetSpecialValueFor("acknowledged_cooldown")
	self.emittedSound = false
	local overhead = parent.patreonhighFiveOverheadFx or parent.highFiveOverheadFx or "particles/battlepass/high_five/high_five_1_overhead.vpcf"
	self.travelFx = parent.patreonhighFiveTravelFx or parent.highFiveTravelFx or "particles/battlepass/high_five/high_five_1_travel.vpcf"

	local overheadFx = ParticleManager:CreateParticle(overhead, PATTACH_OVERHEAD_FOLLOW, parent)
	self:AddParticle(overheadFx, true, false, -1, false, true)

	self.lProjectile = {
		vSpawnOrigin = nil,
		vVelocity = nil,
		fDistance = nil,
		bDrawsOnMinimap = false,
		bVisibleToEnemies = true,
		EffectName = self.travelFx,
		Ability = self:GetAbility(),
		Source = parent,
		bProvidesVision = false,
		ExtraData = {
			Sound = true,
		}
	}

	self:StartIntervalThink(self.think_interval)
end

------------------------------------------------------------------------------------------

function modifier_horde_high_five_requested:OnIntervalThink()
	if not IsServer() then return end
	if self.high_fived then self:StartIntervalThink(-1) return end
	local parent = self:GetParent()
	local parentOrigin = parent:GetAbsOrigin()
	local allies = FindUnitsInRadius(parent:GetTeamNumber(), parent:GetAbsOrigin(), parent, self.acknowledge_range, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_CLOSEST, false)
	if #allies > 1 then
		for _, ally in pairs(allies) do
			if ally and not ally:IsNull() and IsValidEntity(ally) and ally:IsAlive() and ally ~= parent and ally:HasModifier("modifier_horde_high_five_requested") and ally:FindModifierByName("modifier_horde_high_five_requested").high_fived ~= true then
				ally:FindModifierByName("modifier_horde_high_five_requested").high_fived = true
				self.high_fived = true
				ally:FindModifierByName("modifier_horde_high_five_requested"):HighFive(parent, false, -1)
				self:HighFive(ally, true, ally:GetPlayerOwnerID())
				self:StartIntervalThink(-1)
				return
			end
		end
	end

	if self.emittedSound ~= true then
		self.emittedSound = true
		EmitSoundOn("high_five.cast", parent)
	end
end

------------------------------------------------------------------------------------------

function modifier_horde_high_five_requested:HighFive(ally, sound, pid)
	local parent = self:GetParent()
	local parentOrigin = parent:GetAbsOrigin()
	local allyOrigin = ally:GetAbsOrigin()
	local distance = CalcDistanceToLineSegment2D(parentOrigin, allyOrigin, allyOrigin)

	local velocity = allyOrigin - parentOrigin
	velocity.z = 0
	velocity = self.high_five_speed * (velocity:Normalized())

	self.lProjectile.fDistance = distance / 2
	self.lProjectile.vSpawnOrigin = Vector(parentOrigin.x, parentOrigin.y, parentOrigin.z + 150)
	self.lProjectile.vVelocity = velocity
	self.lProjectile.ExtraData.Sound = sound
	self.lProjectile.ExtraData.pid = pid

	ProjectileManager:CreateLinearProjectile(self.lProjectile)
	self:Destroy()
end

------------------------------------------------------------------------------------------

function modifier_horde_high_five_requested:OnDestroy()
	if not IsServer() then return end
	if not self.high_fived then
		EmitSoundOn("high_five.fail", self:GetParent())
		self:GetAbility():ChatHandler(self:GetParent():GetPlayerOwnerID(), -1, HIGH_FIVE_FAIL)
	end
end

------------------------------------------------------------------------------------------

function modifier_horde_high_five_requested:ShouldUseOverheadOffset()
	return true
end