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
            if primary and secondary then
                local listOfKnives = getScriptManager():getItemsTag("SharpKnife");
                local string = tostring(listOfKnives)
                local knifeEquipped = primary:getType()
                if string.find(string, knifeEquipped) and ExtractResinBuckets[secondary:getFullType()] and
                isoTree:getSize() >= 5 then
                    -- First time extracting resine from tree
                    if isoTree:getModData().BTWresinExtractedDay == nil then
                        if secondary:getFullType() == "BTW.ResinBucket" then
                            if secondary:getUsedDelta() < 1 then
                                local extractResin = ISContextMenu:addOption(getText("ContextMenu_ExtractResinFromTree"), isoTree, SearchInTreeMenu.ExtractResinFromTree, playerNum);
                            end
                        else
                            local extractResin = ISContextMenu:addOption(getText("ContextMenu_ExtractResinFromTree"), isoTree, SearchInTreeMenu.ExtractResinFromTree, playerNum);
                        end
                    -- Tree was already extracted so a minimum time of 20 days must pass to extract again
                    else
                        if getGametimeTimestamp() - isoTree:getModData().BTWresinExtractedDay > 1728000 then
                            if secondary:getFullType() == "BTW.ResinBucket" then
                                if secondary:getUsedDelta() < 1 then
                                    local extractResin = ISContextMenu:addOption(getText("ContextMenu_ExtractResinFromTree"), isoTree, SearchInTreeMenu.ExtractResinFromTree, playerNum);
                                end
                            else
                                local extractResin = ISContextMenu:addOption(getText("ContextMenu_ExtractResinFromTree"), isoTree, SearchInTreeMenu.ExtractResinFromTree, playerNum);
                            end
                        end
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

function SearchInTreeMenu.ExtractResinFromTree(isoTree, playerNum)
    local player = getSpecificPlayer(playerNum)
    if luautils.walkAdj(player, isoTree:getSquare()) then
        ISTimedActionQueue.add(ExtractResinFromTreeAction:new(player, isoTree, 1500));
    end
end

Events.OnPreFillWorldObjectContextMenu.Add(SearchInTreeMenu.doMenu)