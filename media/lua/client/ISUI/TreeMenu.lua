SearchInTreeMenu = {};

function SearchInTreeMenu.doMenu(playerNum, ISContextMenu, worldObjects)
    for i,v in ipairs(worldObjects) do
        if instanceof(v, "IsoTree") then
            local isoTree = worldObjects[i];
            local spriteName = isoTree:getSprite():getName();
            print("spriteName: " .. spriteName)
            local player = getSpecificPlayer(playerNum)
            local primary = player:getPrimaryHandItem();
            local listOfKnives = tostring(getScriptManager():getItemsTag("SharpKnife"));
            local listOfAxes = tostring(getScriptManager():getItemsTag("ChopTree"));

            -- Adding context options
            if isoTree:getSize() >= 2 then
                local searchTreeOption = ISContextMenu:addOption(getText("ContextMenu_SearchInTree"), isoTree, SearchInTreeMenu.SearchInTree, playerNum);
            end

            if primary and (string.find(listOfKnives, primary:getType()) or string.find(listOfAxes, primary:getType())) then
                -- First time cutting branches
                if isoTree:getSize() >= 2 and isoTree:getModData().THLBranchWasCut == nil then
                    local cutBranchFromTreeOption = ISContextMenu:addOption(getText("ContextMenu_CutBranchFromTree"), isoTree, SearchInTreeMenu.CutBranchFromTree, playerNum);
                else
                    if isoTree:getSize() >= 4 and getGametimeTimestamp() - isoTree:getModData().THLBranchWasCut > 1296000 then
                        local cutBranchFromTreeOption = ISContextMenu:addOption(getText("ContextMenu_CutBranchFromTree"), isoTree, SearchInTreeMenu.CutBranchFromTree, playerNum);
                    elseif isoTree:getSize() >= 2 and getGametimeTimestamp() - isoTree:getModData().THLBranchWasCut > 2160000 then
                        local cutBranchFromTreeOption = ISContextMenu:addOption(getText("ContextMenu_CutBranchFromTree"), isoTree, SearchInTreeMenu.CutBranchFromTree, playerNum);
                    end
                end
            end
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

function SearchInTreeMenu.CutBranchFromTree(isoTree, playerNum)
    local player = getSpecificPlayer(playerNum)
    if luautils.walkAdj(player, isoTree:getSquare()) then
        ISTimedActionQueue.add(CutBranchFromTreeAction:new(player, isoTree, 50));
    end
end

Events.OnPreFillWorldObjectContextMenu.Add(SearchInTreeMenu.doMenu)