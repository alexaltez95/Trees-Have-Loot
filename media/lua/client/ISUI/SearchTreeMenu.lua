SearchInTreeMenu = {};

function SearchInTreeMenu.doMenu(player, ISContextMenu, worldObjects)
    for i,v in ipairs(worldObjects) do
        if instanceof(v, "IsoTree") then
            local isoTree = worldObjects[i];
            print(isoTree:getSize())
            local searchTreeOption = ISContextMenu:addOption(getText("ContextMenu_SearchInTree"), isoTree, SearchInTreeMenu.OnCreate, player);
        end
        break;
    end
end

function SearchInTreeMenu.OnCreate(isoTree, playerNum)
    local player = getSpecificPlayer(playerNum)
    if luautils.walkAdj(player, isoTree:getSquare()) then
        ISTimedActionQueue.add(SearchInTreeAction:new(player, isoTree, 150));
    end
end

Events.OnPreFillWorldObjectContextMenu.Add(SearchInTreeMenu.doMenu)