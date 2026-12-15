modifier_event_proxy = class({})

-----------------------------------------------------------------------------

function modifier_event_proxy:IsHidden() 	return true end
function modifier_event_proxy:IsPurgable() 	return false end

-----------------------------------------------------------------------------

function modifier_event_proxy:CheckState()
	return {
		[MODIFIER_STATE_INVISIBLE] = true,
		[MODIFIER_STATE_TRUESIGHT_IMMUNE] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_UNTARGETABLE] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_OUT_OF_GAME] = true,
		[MODIFIER_STATE_STUNNED] = true,
	}
end

-----------------------------------------------------------------------------

function modifier_event_proxy:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_MODIFIER_ADDED,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

-----------------------------------------------------------------------------

function modifier_event_proxy:OnModifierAdded(event)
	AntiGrief:OnModifierGained(event)
end

function modifier_event_proxy:OnTakeDamage(event)
	DPSTracker:DamageFilter(event)
end