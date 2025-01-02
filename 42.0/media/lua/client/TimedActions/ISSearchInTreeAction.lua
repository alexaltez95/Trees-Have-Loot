--[[
SearchInTreeAction is a class derived from ISBaseTimedAction that allows a player to search for loot in a tree.

Methods:
- isValid(): Checks if the action is valid.
- update(): Updates the player's facing direction and metabolic target while searching.
- start(): Initializes the action, plays sound, and sets animation based on tree size.
- stop(): Stops the action.
- perform(): Executes the action, determines loot based on tree size, temperature, and player's PlantScavenging level, and handles consequences and item display.

Helper Functions:
- getLootTableForTemperature(currentTemperature, treeSize): Returns the appropriate loot table based on the current temperature and tree size.
- addItemToInventory(player, lootTable): Adds a random item from the loot table to the player's inventory.
- handleBigTreeConsequences(player, isoTree, item, currentEndurance): Handles consequences of looting a big tree, such as scratching hands and reducing endurance.
- handleSmallTreeConsequences(player, item, currentEndurance): Handles consequences of looting a small tree, such as reducing endurance.
- isDeadAnimal(item): Checks if the item is a dead animal.
- setItemAge(item): Sets the age of the item to a random value within its freshness range.
- isFruitTree(spriteName): Checks if the tree is a fruit tree.
- handleFruitTree(player, isoTree, currentTemperature): Handles looting a fruit tree, adding fruit to the player's inventory if conditions are met.
- isPineTree(spriteName): Checks if the tree is a pine tree.
- spawnPineCones(player, isoTree): Spawns pine cones around the tree based on the player's Strength level.
- displayObtainedItems(player, item, item2, obtainedItem, obtainedItem2): Displays the obtained items and adds experience points to the player.

Constructor:
- new(player, isoTree, time): Creates a new instance of SearchInTreeAction with the specified player, tree, and time.
--]]
require ("TimedActions/ISBaseTimedAction");

SearchInTreeAction = ISBaseTimedAction:derive("SearchInTreeAction");

function SearchInTreeAction:isValid()
	return true 
end

function SearchInTreeAction:update()
	local player = self.character
	local isoTree = self.isoTree
    player:faceLocation(isoTree:getX(), isoTree:getY())
	player:setMetabolicTarget(Metabolics.LightDomestic);
end



function SearchInTreeAction:start()
	local player = self.character
	local primary = player:getPrimaryHandItem();
	local isoTree = self.isoTree
    player:faceLocation(isoTree:getX(), isoTree:getY())
	isoTree:getSquare():playSound("RemovePlant");
	addSound(player, player:getX(), player:getY(), player:getZ(), 10, 5)
	if isoTree:getSize() >= 4 then
		self:setActionAnim("Loot");
		self:setOverrideHandModels(primary, nil);
		player:clearVariable("LootPosition");
		self:setAnimVariable("LootPosition", "High");
	elseif isoTree:getSize() >= 2 then
		self:setActionAnim("Loot");
		self:setOverrideHandModels(primary, nil);
		player:clearVariable("LootPosition");
		self:setAnimVariable("LootPosition", "");
	end
end


function SearchInTreeAction:stop()
    ISBaseTimedAction.stop(self);
end

--- Perform the action of searching in a tree.
-- This function handles the logic for a player character to search a tree for loot.
-- It takes into account the player's endurance, the size of the tree, and the current temperature.
-- The function also handles different types of trees (fruit trees and pine trees) and their specific loot.
-- If loot is found, it is added to the player's inventory and appropriate consequences are applied.
function SearchInTreeAction:perform()

    ISBaseTimedAction.perform(self);

	-- Player
	local player = self.character
	local currentEndurance = player:getStats():getEndurance();

	-- Tree
	local isoTree = self.isoTree
	local spriteName = isoTree:getSprite():getName();
	--print("isoTree: " .. isoTree:getSize())

	-- Climate
	local climateManager = getClimateManager();
	local currentTemperature = climateManager:getTemperature();

	local obtainedItem = "";
	local item;
	local obtainedItem2 = "";
	local item2;

	local randomNumber = math.max(0, ZombRand(17 - player:getPerkLevel(Perks.PlantScavenging) - isoTree:getSize()))

	if randomNumber == 0 then

		if randomNumber == 0 then
			local lootTable
			if isoTree:getSize() >= 4 then
				lootTable = getLootTableForTemperature(currentTemperature, "Big")
				item = addItemToInventory(player, lootTable)
				handleBigTreeConsequences(player, isoTree, item, currentEndurance)
			elseif isoTree:getSize() >= 2 then
				lootTable = getLootTableForTemperature(currentTemperature, "Small")
				item = addItemToInventory(player, lootTable)
				handleSmallTreeConsequences(player, item, currentEndurance)
			end
		end

		if player:getStats():getEndurance() < 0 then
			player:getStats():setEndurance(0);
		end

		obtainedItem = item:getFullType()	
	end 

	if isDeadAnimal(obtainedItem) then
        setItemAge(item)
    end

	if isFruitTree(spriteName) then
		item2 = handleFruitTree(player, isoTree, currentTemperature)
		obtainedItem2 = item2 and item2:getFullType() or ""
	end

	if isPineTree(spriteName) then
        spawnPineCones(player, isoTree)
    end

	if obtainedItem ~= "" or obtainedItem2 ~= "" then

		displayObtainedItems(player, item, item2, obtainedItem, obtainedItem2)

		if ZombRand(isoTree:getSize()) == 0 then
			isoTree:getModData().THLDepletedLoot = getGametimeTimestamp();
			--print("isoTree:getModData().THLDepletedLoot: " .. isoTree:getModData().THLDepletedLoot)
		end

	end
end

--[[
	Determines the loot table based on the current temperature and tree size.
	
	@param currentTemperature (number) The current temperature.
	@param treeSize (string) The size of the tree, used as a prefix for the loot table name.
	
	@return (table) The appropriate loot table for the given temperature and tree size.
	
	The function returns different loot tables based on the temperature ranges:
	- If the temperature is less than 7, it returns the winter loot table.
	- If the temperature is between 7 and 14, it returns the autumn loot table.
	- If the temperature is between 15 and 24, it returns the spring loot table.
	- If the temperature is 25 or higher, it returns the summer loot table.

	The loot table names are constructed by concatenating the treeSize with the season name (e.g., "BigWinterTreeLoot").
]]
function getLootTableForTemperature(currentTemperature, treeSize)
    if currentTemperature < 7 then
        return _G[treeSize .. "WinterTreeLoot"]
    elseif currentTemperature < 15 then
        return _G[treeSize .. "AutumnTreeLoot"]
    elseif currentTemperature < 25 then
        return _G[treeSize .. "SpringTreeLoot"]
    else
        return _G[treeSize .. "SummerTreeLoot"]
    end
end

--[[
	Retrieves a random item from a given loot table based on their weights.

	@param lootTable (table) - A table containing loot items, where each item is a table with 'item' and 'weight' fields.
	
	@return (any) - The randomly selected item from the loot table.
	
	The function works by first calculating the total weight of all items in the loot table.
	It then generates a random number within the range of the total weight.
	Finally, it iterates through the loot table, summing the weights until the cumulative weight exceeds the random number,
	at which point it returns the corresponding item.
]]
function getRandomItemFromLootTable(lootTable)
    local totalWeight = 0
    for _, loot in ipairs(lootTable) do
        totalWeight = totalWeight + loot.weight
    end

    local randomWeight = ZombRand(totalWeight)
    local cumulativeWeight = 0

    for _, loot in ipairs(lootTable) do
        cumulativeWeight = cumulativeWeight + loot.weight
        if randomWeight < cumulativeWeight then
            return loot.item
        end
    end
end

--[[
	Adds a random item from the provided loot table to the player's inventory.

	@param player - The player object to whom the item will be added.
	@param lootTable - A table containing the possible items to be added to the inventory.
	
	@return The item that was added to the player's inventory.
]]
function addItemToInventory(player, lootTable)
    local obtainedItem = getRandomItemFromLootTable(lootTable)
    return player:getInventory():AddItem(obtainedItem)
end

--[[
	Handles the consequences of searching in a big tree for the player.
	
	@param player - The player performing the action.
	@param isoTree - The tree being searched.
	@param item - The item found in the tree.
	@param currentEndurance - The current endurance level of the player.
	
	Consequences:
	- If the player is not wearing any item on their hands and a random check passes, 
	  the player may get a scratch on either the left or right hand.
	- If the item found is a sapling, the player's endurance is decreased by 0.07.
	- If the item found is twigs, the player's endurance is decreased by 0.03.
]]
function handleBigTreeConsequences(player, isoTree, item, currentEndurance)
    if not player:getWornItem("Hands") and ZombRand(10) == 0 then
        local hand = ZombRand(2) == 0 and BodyPartType.Hand_L or BodyPartType.Hand_R
        player:getBodyDamage():getBodyPart(hand):SetScratchedWeapon(true)
    end
    if item:getFullType() == "Base.Sapling" then
        player:getStats():setEndurance(currentEndurance - 0.07)
    elseif item:getFullType() == "Base.Twigs" then
        player:getStats():setEndurance(currentEndurance - 0.03)
    end
end

--[[
	Handles the consequences of searching in a small tree for the player.
	
	Parameters:
	player (IsoPlayer) - The player performing the action.
	item (InventoryItem) - The item found in the tree.
	currentEndurance (number) - The current endurance level of the player.
	
	Consequences:
	- If the item is a sapling, reduces the player's endurance by 0.07.
	- If the item is twigs, reduces the player's endurance by 0.03.
]]
function handleSmallTreeConsequences(player, item, currentEndurance)
    if item:getFullType() == "Base.Sapling" then
        player:getStats():setEndurance(currentEndurance - 0.07)
    elseif item:getFullType() == "Base.Twigs" then
        player:getStats():setEndurance(currentEndurance - 0.03)
    end
end

--- Checks if the given item is a dead animal.
-- @param item The item to check.
-- @return True if the item is a dead animal (DeadBird, DeadSquirrel, DeadMouse, or DeadRat), false otherwise.
function isDeadAnimal(item)
    return item == "Base.DeadBird" or item == "Base.DeadSquirrel" or item == "Base.DeadMouse" or item == "Base.DeadRat"
end

-- Sets the age of the given item to a random value between a calculated fresh limit and the maximum off age.
-- @param item The item whose age is to be set.
-- The fresh limit is calculated as three-quarters of the item's off age.
-- The item's age is then set to a random float value between this fresh limit and the item's maximum off age.
function setItemAge(item)
    local freshLimit = item:getOffAge() - (item:getOffAge() / 4)
    item:setAge(ZombRandFloat(freshLimit, item:getOffAgeMax()))
end

--[[
	Checks if the given sprite name corresponds to a fruit tree.

	@param spriteName (string) The name of the sprite to check.
	@return (boolean) True if the sprite name is found in the FruitTreesDefinitions table, false otherwise.
]]
function isFruitTree(spriteName)
    return table.concat(FruitTreesDefinitions, ","):find(spriteName)
end

--[[
	Handles the process of finding fruit in a tree based on certain conditions.

	@param player - The player performing the search action.
	@param isoTree - The tree being searched.
	@param currentTemperature - The current temperature in the game.

	@return item2 - The obtained fruit item if conditions are met, otherwise nil.

	Conditions:
	- The tree must have a size of 4 or greater.
	- The current temperature must be greater than 10.
	- The tree must not have added fruit recently (within the last 604800 game time units).
	- The chance of finding fruit is influenced by the player's PlantScavenging perk level, the tree's size, and the current temperature.
	- If fruit is found, it is added to the player's inventory and the tree's recently added fruit timestamp is updated.
--]]
function handleFruitTree(player, isoTree, currentTemperature)
    if not isoTree:getModData().THLRecentlyAddedFruit then
        isoTree:getModData().THLRecentlyAddedFruit = 0
    end
    if isoTree:getSize() >= 4 and currentTemperature > 10 and getGametimeTimestamp() - isoTree:getModData().THLRecentlyAddedFruit > 604800 then
        local randNum = math.max(0, ZombRand(40 - currentTemperature - player:getPerkLevel(Perks.PlantScavenging) - isoTree:getSize()))
        if randNum == 0 then
            local obtainedItem2
            if not isoTree:getModData().THLAssignedFruit then
                obtainedItem2 = FruitsLoot[ZombRand(1, #FruitsLoot)]
                isoTree:getModData().THLAssignedFruit = obtainedItem2
            else
                obtainedItem2 = isoTree:getModData().THLAssignedFruit
            end
            local item2 = player:getInventory():AddItem(obtainedItem2)
            setItemAge(item2)
            if ZombRand(isoTree:getSize()) == 0 then
                isoTree:getModData().THLRecentlyAddedFruit = getGametimeTimestamp()
            end
            return item2
        end
    end
    return nil
end

-- Checks if the given sprite name corresponds to a pine tree.
-- @param spriteName The name of the sprite to check.
-- @return A boolean indicating whether the sprite name is found in the PineTreesDefinitions table.
function isPineTree(spriteName)
    return table.concat(PineTreesDefinitions, ","):find(spriteName)
end

--[[
	Spawns pine cones around a given tree based on the player's strength level.

	@param player   The player performing the action.
	@param isoTree  The tree in which the player is searching for pine cones.

	The function calculates the number of pine cones to spawn based on the size of the tree.
	For each iteration, it checks if a random number (between 0 and 19 minus the player's strength level) is zero.
	If the condition is met, a pine cone is added to the world inventory at a random position around the tree.
]]
function spawnPineCones(player, isoTree)
    local treeSquare = isoTree:getSquare()
    for i = 0, isoTree:getSize() do
        if ZombRand(20 - player:getPerkLevel(Perks.Strength)) == 0 then
            treeSquare:AddWorldInventoryItem("Base.Pinecone", treeSquare:getX() + ZombRand(0, 10) / 10, treeSquare:getY() + ZombRand(0, 10) / 10, treeSquare:getZ())
        end
    end
end

--[[
	Function: displayObtainedItems
	Description: Displays the obtained items and grants XP to the player based on their PlantScavenging perk level.
	Parameters:
		player (IsoPlayer) - The player who obtained the items.
		item (InventoryItem) - The first item obtained.
		item2 (InventoryItem) - The second item obtained.
		obtainedItem (string) - The identifier for the first obtained item.
		obtainedItem2 (string) - The identifier for the second obtained item.
	Returns: None
	Notes:
		- If both items are obtained, both are displayed.
		- If only one item is obtained, only that item is displayed.
		- If the player's PlantScavenging perk level is 10, no XP is granted.
		- If the player's PlantScavenging perk level is less than 10, XP is granted based on the perk level.
		- The obtained items are displayed using HaloTextHelper with a green arrow.
--]]
function displayObtainedItems(player, item, item2, obtainedItem, obtainedItem2)
	if obtainedItem ~= "" and obtainedItem2 ~= "" then
		--print("Obtained both items")
		if player:getPerkLevel(Perks.PlantScavenging) == 10 then
			local textToDisplay = item:getDisplayName() .. ", " .. item2:getDisplayName();
			HaloTextHelper.addTextWithArrow(player, textToDisplay, true, HaloTextHelper.getColorGreen());
		else
			local newXp = ZombRand((player:getPerkLevel(Perks.PlantScavenging) + 1) * ZombRand(5, 10)) / 2
			--print("XP: " .. newXp)
			player:getXp():AddXP(Perks.PlantScavenging, newXp);
			local textToDisplay = item:getDisplayName() .. ", " .. item2:getDisplayName() .. " (" .. getText("IGUI_perks_Foraging") .. ": " .. newXp .. ")";
			HaloTextHelper.addTextWithArrow(player, textToDisplay, true, HaloTextHelper.getColorGreen());
		end
	elseif obtainedItem ~= "" then
		--print("Obtained only first item")
		if player:getPerkLevel(Perks.PlantScavenging) == 10 then
			local textToDisplay = item:getDisplayName();
			HaloTextHelper.addTextWithArrow(player, textToDisplay, true, HaloTextHelper.getColorGreen());
		else
			local newXp = ZombRand((player:getPerkLevel(Perks.PlantScavenging) + 1) * ZombRand(5, 10)) / 2
			--print("XP: " .. newXp)
			player:getXp():AddXP(Perks.PlantScavenging, newXp);
			local textToDisplay = item:getDisplayName() .. " (" .. getText("IGUI_perks_Foraging") .. ": " .. newXp .. ")";
			HaloTextHelper.addTextWithArrow(player, textToDisplay, true, HaloTextHelper.getColorGreen());
		end
	elseif obtainedItem2 ~= "" then
		--print("Obtained only second item")
		if player:getPerkLevel(Perks.PlantScavenging) == 10 then
			local textToDisplay = item2:getDisplayName();
			HaloTextHelper.addTextWithArrow(player, textToDisplay, true, HaloTextHelper.getColorGreen());
		else
			local newXp = ZombRand((player:getPerkLevel(Perks.PlantScavenging) + 1) * ZombRand(5, 10)) / 2
			--print("XP: " .. newXp)
			player:getXp():AddXP(Perks.PlantScavenging, newXp);
			local textToDisplay = item2:getDisplayName() .. " (" .. getText("IGUI_perks_Foraging") .. ": " .. newXp .. ")";
			HaloTextHelper.addTextWithArrow(player, textToDisplay, true, HaloTextHelper.getColorGreen());
		end
	end
end

function SearchInTreeAction:new(player, isoTree, time)
	local o = {};
	setmetatable(o, self);
	self.__index = self;
	o.character = player;
	o.isoTree = isoTree;
	o.stopOnWalk = true;
	o.stopOnRun = true;
	o.maxTime = time;
	return o;
end