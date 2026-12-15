local ENGLISH_KV = LoadKeyValues("scripts/hero_chat_wheel_english.txt")

function GetEnglishChatWheelTL(id)
    return ENGLISH_KV[id]
end