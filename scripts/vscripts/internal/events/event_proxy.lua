EventProxy = EventProxy or {}

function EventProxy:Init()
	if not EventProxy.dummy then
		local dummy = CreateUnitByName("npc_dota_thinker", Vector(0,0,0), false, nil, nil, DOTA_TEAM_NEUTRALS)
		dummy:AddNewModifier(dummy, nil, "modifier_event_proxy", nil)

		EventProxy.dummy = dummy
	end
end

EventProxy:Init()
