--[[
SearchInTreeMenu Module

This module provides context menu options for interacting with trees in the game. 
It allows players to search trees for loot and cut branches from trees using specific tools.

Functions:
    - SearchInTreeMenu.doMenu(playerNum, ISContextMenu, worldObjects)
        Adds context menu options for searching and cutting branches from trees.
        Parameters:
            - playerNum: The player number.
            - ISContextMenu: The context menu object.
            - worldObjects: The list of world objects.

    - table.contains(table, element)
        Helper function to check if a table contains a specific value.
        Parameters:
            - table: The table to search.
            - element: The element to look for.
        Returns:
            - true if the element is found, false otherwise.

    - SearchInTreeMenu.SearchInTree(isoTree, playerNum)
        Initiates the action to search a tree for loot.
        Parameters:
            - isoTree: The tree object.
            - playerNum: The player number.

    - SearchInTreeMenu.CutBranchFromTree(isoTree, playerNum)
        Initiates the action to cut a branch from a tree.
        Parameters:
            - isoTree: The tree object.
            - playerNum: The player number.

Events:
    - OnPreFillWorldObjectContextMenu
        Adds the doMenu function to the context menu event.
--]]
SearchInTreeMenu = {};

--[[
    Function: SearchInTreeMenu.doMenu
    Description: This function adds context menu options for interacting with trees in the game. It checks if the world object is an IsoTree and then adds options to search the tree or cut branches from it based on certain conditions.
    
    Parameters:
        playerNum (number) - The player number.
        ISContextMenu (ISContextMenu) - The context menu object.
        worldObjects (table) - A table of world objects.
    
    Details:
        - If the world object is an IsoTree, it retrieves the tree's sprite name and size.
        - Retrieves the player and their primary hand item.
        - Retrieves and filters items tagged as "SharpKnife" and "ChopTree" to create lists of knives and axes.
        - Adds an option to search the tree if the tree size is >= 2 and it hasn't been looted before or enough time has passed since the last loot.
        - Adds an option to cut a branch from the tree if the tree size is >= 4 and it hasn't been cut before or enough time has passed since the last cut.
        - If the conditions for searching or cutting are not met, the respective options are marked as not available.
--]]
function SearchInTreeMenu.doMenu(playerNum, ISContextMenu, worldObjects)
    for i,v in ipairs(worldObjects) do
        if instanceof(v, "IsoTree") then
            local isoTree = worldObjects[i];
            local spriteName = isoTree:getSprite():getName();
            --print("spriteName: " .. spriteName)
            --print("Tree size: " .. isoTree:getSize())
            local player = getSpecificPlayer(playerNum)
            local primary = player:getPrimaryHandItem();

            -- Retrieve and filter items for listOfKnives
            local allKnives = getScriptManager():getItemsTag("SharpKnife")
            local listOfKnives = {}
            for i = 0, allKnives:size() - 1 do
                local item = allKnives:get(i)
                if item:getName() ~= "SharpedStone" then
                    table.insert(listOfKnives, item:getName())
                end
            end

            -- Retrieve and filter items for listOfAxes
            local allAxes = getScriptManager():getItemsTag("ChopTree")
            local listOfAxes = {}
            for i = 0, allAxes:size() - 1 do
                local item = allAxes:get(i)
                table.insert(listOfAxes, item:getName())
            end

            -- First time looting tree
            if isoTree:getSize() >= 2 and isoTree:getModData().THLDepletedLoot == nil then
                local searchTreeOption = ISContextMenu:addOption(getText("ContextMenu_SearchInTree"), isoTree, SearchInTreeMenu.SearchInTree, playerNum);
                -- Looting after the first time and after the necessary time passed to respawn loot
            elseif isoTree:getSize() >= 2 and getGametimeTimestamp() - isoTree:getModData().THLDepletedLoot > 86400 then
                local searchTreeOption = ISContextMenu:addOption(getText("ContextMenu_SearchInTree"), isoTree, SearchInTreeMenu.SearchInTree, playerNum);
            else
                local searchTreeOption = ISContextMenu:addOption(getText("ContextMenu_SearchInTree"), isoTree, SearchInTreeMenu.SearchInTree, playerNum);
                searchTreeOption.notAvailable = true;
            end

            if primary and (table.contains(listOfKnives, primary:getType()) or table.contains(listOfAxes, primary:getType())) then
                -- First time cutting branches
                if isoTree:getSize() >= 4 and isoTree:getModData().THLBranchWasCut == nil then
                    local cutBranchFromTreeOption = ISContextMenu:addOption(getText("ContextMenu_CutBranchFromTree"), isoTree, SearchInTreeMenu.CutBranchFromTree, playerNum);
                    -- Cutting a branch after the first time and after the necessary time passed to regrow a branch
                elseif isoTree:getSize() >= 4 and getGametimeTimestamp() - isoTree:getModData().THLBranchWasCut > 2592000 then
                    local cutBranchFromTreeOption = ISContextMenu:addOption(getText("ContextMenu_CutBranchFromTree"), isoTree, SearchInTreeMenu.CutBranchFromTree, playerNum);
                else
                    local cutBranchFromTreeOption = ISContextMenu:addOption(getText("ContextMenu_CutBranchFromTree"), isoTree, SearchInTreeMenu.CutBranchFromTree, playerNum);
                    cutBranchFromTreeOption.notAvailable = true;
                end
            end
        end
        break;
    end
end

-- Helper function to check if a table contains a value
function table.contains(table, element)
    for _, value in pairs(table) do
        if value == element then
            return true
        end
    end
    return false
end


--[[
    Description:
    Initiates the action of searching in a tree for loot by the specified player.
    The player will walk to the tree if they are not already adjacent to it.    

    @param isoTree - The tree object to search.
    @param playerNum - The player number performing the search.

    The function retrieves the specific player using the player number, checks if the player is adjacent to the tree,
    and if so, adds a new SearchInTreeAction to the ISTimedActionQueue with a duration of 150.
]]
function SearchInTreeMenu.SearchInTree(isoTree, playerNum)
    local player = getSpecificPlayer(playerNum)
    if luautils.walkAdj(player, isoTree:getSquare()) then
        ISTimedActionQueue.add(SearchInTreeAction:new(player, isoTree, 150));
    end
end

--[[
    Function: SearchInTreeMenu.CutBranchFromTree

    Description:
    Initiates the action of cutting a branch from a tree by the specified player.
    The player will walk to the tree if they are not already adjacent to it.

    @param isoTree - The tree object to search.
    @param playerNum - The player number performing the search.

    The function retrieves the specific player using the player number, checks if the player is adjacent to the tree,
    and if so, adds a new CutBranchFromTree to the ISTimedActionQueue with a duration of 25.
]]
function SearchInTreeMenu.CutBranchFromTree(isoTree, playerNum)
    local player = getSpecificPlayer(playerNum)
    if luautils.walkAdj(player, isoTree:getSquare()) then
        ISTimedActionQueue.add(CutBranchFromTreeAction:new(player, isoTree, 25));
    end
end

Events.OnPreFillWorldObjectContextMenu.Add(SearchInTreeMenu.doMenu)