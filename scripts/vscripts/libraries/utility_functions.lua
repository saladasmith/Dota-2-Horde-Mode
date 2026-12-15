--[[ Utility Functions ]]
function PrintTable(t, indent)
    if type(t) ~= "table" then
        return
    end

    if not indent then
        indent = ""
    end

    for k, v in pairs(t) do
        if type(v) == "table" then
            if (v ~= t) then
                print(indent .. tostring(k) .. ":\n" .. indent .. "{")
                PrintTable(v, indent .. "  ")
                print(indent .. "}")
            end
        else
            print(indent .. tostring(k) .. ":" .. tostring(v))
        end
    end
end