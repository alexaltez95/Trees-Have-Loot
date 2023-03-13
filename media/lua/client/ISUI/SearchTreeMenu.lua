SearchInTreeMenu = {};

function SearchInTreeMenu.doMenu(playerNum, ISContextMenu, worldObjects)
    for i,v in ipairs(worldObjects) do
        if instanceof(v, "IsoTree") then
            local isoTree = worldObjects[i];
            local player = getSpecificPlayer(playerNum)
            local primary = player:getPrimaryHandItem();
            local secondary = player:getSecondaryHandItem();
            -- Adding context options
            local searchTreeOption = ISContextMenu:addOption(getText("ContextMenu_SearchInTree"), isoTree, SearchInTreeMenu.SearchInTree, playerNum);
        end
        break;
    end
end

function SearchInTreeMenu.SearchInTree(isoTree, playerNum)
    local player = getSpecificPlayer(playerNum)
    if luautils.walkAdj(player, isoTree:getSquare()) then
        ISTimedActionQueue.add(SearchInTreeAction:new(player, isoTree, 150));
    end
end

Events.OnPreFillWorldObjectContextMenu.Add(SearchInTreeMenu.doMenu)