-- WaffleScold Addon for World of Warcraft
-- Check party members' neck and ring slots for missing gems

print("WaffleScold loaded! Use /waffle to check gems for all party members.")

-- Function to count gems in an item link
local function CountGems(itemLink)
    if not itemLink then return 0 end
    
    local gemCount = 0
    local itemString = string.match(itemLink, "item:([^|]+)")

    if itemString then
        local parts = {}
        for part in string.gmatch(itemString, "([^:]+)") do
            table.insert(parts, part)
        end
        
        -- Check positions 2, 3, and 4 for gem IDs
        for i = 2, math.min(4, #parts) do
            local gemId = tonumber(parts[i])
            if gemId and gemId >= 100000 then
                gemCount = gemCount + 1
            end
        end
    end
    
    return gemCount
end

-- Function to check party members' gems
local function CheckPartyGems()
    local playersToCheck = {}
    local isInParty = false
    
    -- Check if we have party members
    for i = 1, 4 do
        local unit = "party" .. i

        if UnitExists(unit) then
            isInParty = true
            local name = UnitName(unit)
            if name then
                table.insert(playersToCheck, {unit = unit, name = name})
            end
        end
    end
    
    -- Always add yourself to the check
    table.insert(playersToCheck, {unit = "player", name = UnitName("player")})

    -- Check each player's neck and rings
    for _, player in ipairs(playersToCheck) do
        -- Check neck slot (slot 2)
        local neckLink = GetInventoryItemLink(player.unit, 2)

        if neckLink then
            local neckGems = CountGems(neckLink)

            if neckGems < 2 then
                if isInParty then
                    SendChatMessage(player.name .. " doesn't have gems for their neck.", "PARTY")
                else
                    print(player.name .. " doesn't have gems for their neck.")
                end
            end
        end
        
        -- Check ring slot 1 (slot 11)
        local ring1Link = GetInventoryItemLink(player.unit, 11)

        if ring1Link then
            local ring1Gems = CountGems(ring1Link)

            if ring1Gems < 2 then
                if isInParty then
                    SendChatMessage(player.name .. " doesn't have gems for ring 1.", "PARTY")
                else
                    print(player.name .. " doesn't have gems for ring 1.")
                end
            end
        end
        
        -- Check ring slot 2 (slot 12)
        local ring2Link = GetInventoryItemLink(player.unit, 12)

        if ring2Link then
            local ring2Gems = CountGems(ring2Link)

            if ring2Gems < 2 then
                if isInParty then
                    SendChatMessage(player.name .. " doesn't have gems for ring 2.", "PARTY")
                else
                    print(player.name .. " doesn't have gems for ring 2.")
                end
            end
        end
    end
    
    -- Check if we found any issues for positive feedback
    local foundIssues = false

    for _, player in ipairs(playersToCheck) do
        local neckLink = GetInventoryItemLink(player.unit, 2)
        if neckLink and CountGems(neckLink) < 2 then foundIssues = true break end
        
        local ring1Link = GetInventoryItemLink(player.unit, 11)
        if ring1Link and CountGems(ring1Link) < 2 then foundIssues = true break end
        
        local ring2Link = GetInventoryItemLink(player.unit, 12)
        if ring2Link and CountGems(ring2Link) < 2 then foundIssues = true break end
    end
    
    if not foundIssues then
        if isInParty then
            SendChatMessage("Waffle is proud - everyone has their gems!", "PARTY")
        else
            print("Waffle approves - you have all your gems!")
        end
    end
end

-- Slash command handler
local function SlashCommandHandler(msg)
    CheckPartyGems()
end

-- Register slash commands
SLASH_WAFFLESCOLD1 = "/waffle"
SlashCmdList["WAFFLESCOLD"] = SlashCommandHandler