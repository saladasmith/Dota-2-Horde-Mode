require('helpers')
require('internal/web_server')
--require('libraries/wearable')
require('libraries/activity_modifier')
require('libraries/timers')
require('libraries/notifications')
require('libraries/spawners')
require("libraries/vector_targeting")
require('internal/gamemode')
require('internal/events/events')
require('internal/anti_grief')
require('internal/events/event_proxy')
require('internal/end_screen_func')
require('internal/donation/dps_tracker')
require('internal/donation')
require('internal/battlepass')
require('internal/chat_wheel/chat_wheel')
require('internal/dev_commands')
require('internal/confrontation')
require('internal/custom_heroes')
require('internal/vote_kick')
require('internal/building_upgrades')
require('settings')
require('events')
require('itemfunctions')
require('summon')
require('internal/cosmetic_content/cosmetic_content')
require('internal/battlepass/armory_cosmetics')
require("generic/modifier_generic_lifesteal_amp_list")
require("generic/modifier_generic_spell_lifesteal_amp_list")
require("AI/Horde_SpellCasting")
require("libraries/popups_alt")
require('HoardBRS/init')

if IsInToolsMode() then
    require('internal/demo/demo_events')
    require('internal/demo/lm_take_no_damage')
    require('internal/demo/demo_core')
end

bInitiatedModules = bInitiatedModules or false

------------------------------------------------------------------------------------------

if not bInitiatedModules then
    print("INITIALIAZING.......")
    bInitiatedModules = true
    ----------------------------

    Summon:Init()
    WebServer:Start()
    Confrontation:Start()
    DPSTracker:Start()
    Donation:Start()
    Battlepass:Start()
    ChatWheel:Start()
    --Wearable:Init()
    CustomHeroes:Start()
    AntiGrief:Start()
    VoteKick:Start()
    BuildingUpgrades:Start()
    --VoiceEvents:Start()

    if IsInToolsMode() then
        DevCommands:Start()
    end
end