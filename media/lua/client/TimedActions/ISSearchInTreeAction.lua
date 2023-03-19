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
	elseif isoTree:getSize() > 2 then
		self:setActionAnim("Loot");
		self:setOverrideHandModels(primary, nil);
		player:clearVariable("LootPosition");
		self:setAnimVariable("LootPosition", "");
	end

end

function SearchInTreeAction:stop()
    ISBaseTimedAction.stop(self);
end

function SearchInTreeAction:perform()

    ISBaseTimedAction.perform(self);

	-- Player
	local player = self.character
	local currentEndurance = player:getStats():getEndurance();
	local primary = player:getPrimaryHandItem();

	-- Tree
	local isoTree = self.isoTree
	local spriteName = isoTree:getSprite():getName();

	-- Climate
	local climateManager = getClimateManager();
	local currentTemperature = climateManager:getTemperature();

	-- BIG TREES
	if isoTree:getSize() >= 4 then

		local listOfKnives = tostring(getScriptManager():getItemsTag("SharpKnife"));
		print(listOfKnives)
		local listOfAxes = tostring(getScriptManager():getItemsTag("ChopTree"));
		print(listOfAxes)
		if primary and (string.find(listOfKnives, primary:getType()) or string.find(listOfAxes, primary:getType())) then
			print("Player has one knife of axe")
			return
		end
		print("Code ran after checking if equipped knife or axe")
		-- Very cold (Winter)
		if currentTemperature < 7 then
			local randomNumber = ZombRand(1, #BigWinterTreeLoot);
			local obtainedItem = BigWinterTreeLoot[randomNumber];
			--print("Item: " .. obtainedItem);
			player:getInventory():AddItem(obtainedItem);

			-- Cold (Autumn)
		elseif currentTemperature >= 7 and currentTemperature < 15 then
			local randomNumber = ZombRand(1, #BigAutumnTreeLoot);
			local obtainedItem = BigAutumnTreeLoot[randomNumber];
			--print("Item: " .. obtainedItem);
			player:getInventory():AddItem(obtainedItem);

			-- Slightly hot (Spring)
		elseif currentTemperature >= 15 and currentTemperature < 25 then
			local randomNumber = ZombRand(1, #BigSpringTreeLoot);
			local obtainedItem = BigSpringTreeLoot[randomNumber];
			--print("Item: " .. obtainedItem);
			player:getInventory():AddItem(obtainedItem);

			-- Very hot (Summer)
		elseif currentTemperature >= 25 then
			local randomNumber = ZombRand(1, #BigSummerTreeLoot);
			local obtainedItem = BigSummerTreeLoot[randomNumber];
			--print("Item: " .. obtainedItem);
			player:getInventory():AddItem(obtainedItem);
		end

		-- If no gloves the player may hurt its hands when looting big trees
		local gloves = player:getWornItem("Hands");
		if not gloves then
			if ZombRand(10) == 0 then
				if ZombRand(2) == 0 then
					player:getBodyDamage():getBodyPart(BodyPartType.Hand_L):SetScratchedWeapon(true);
				else
					player:getBodyDamage():getBodyPart(BodyPartType.Hand_R):SetScratchedWeapon(true);
				end
			end
		end

		-- Tire the player when a branch or twigs were found (The player has to pluck the branch or twig from the tree)
		if obtainedItem == "Base.TreeBranch" then
			player:getStats():setEndurance(currentEndurance - 0.05);
		elseif obtainedItem == "Base.Twigs" then
			player:getStats():setEndurance(currentEndurance - 0.03);
		end

	-- SMALL TREES
	elseif isoTree:getSize() > 2 then

		-- Very cold (Winter)
		if currentTemperature < 7 then
			local randomNumber = ZombRand(1, #SmallWinterTreeLoot);
			local obtainedItem = SmallWinterTreeLoot[randomNumber];
			--print("Item: " .. obtainedItem);
			player:getInventory():AddItem(obtainedItem);

			-- Cold (Autumn)
		elseif currentTemperature >= 7 and currentTemperature < 15 then
			local randomNumber = ZombRand(1, #SmallAutumnTreeLoot);
			local obtainedItem = SmallAutumnTreeLoot[randomNumber];
			--print("Item: " .. obtainedItem);
			player:getInventory():AddItem(obtainedItem);

			-- Slightly hot (Spring)
		elseif currentTemperature >= 15 and currentTemperature < 25 then
			local randomNumber = ZombRand(1, #SmallSpringTreeLoot);
			local obtainedItem = SmallSpringTreeLoot[randomNumber];
			--print("Item: " .. obtainedItem);
			player:getInventory():AddItem(obtainedItem);

			-- Very hot (Summer)
		elseif currentTemperature >= 25 then
			local randomNumber = ZombRand(1, #SmallSummerTreeLoot);
			local obtainedItem = SmallSummerTreeLoot[randomNumber];
			--print("Item: " .. obtainedItem);
			player:getInventory():AddItem(obtainedItem);
		end

		-- Tire the player when a branch or twigs were found (The player has to pluck the branch or twig from the tree)
		if obtainedItem == "Base.TreeBranch" then
			player:getStats():setEndurance(currentEndurance - 0.05);
		elseif obtainedItem == "Base.Twigs" then
			player:getStats():setEndurance(currentEndurance - 0.03);
		end
	end

	if player:getStats():getEndurance() < 0 then
		player:getStats():setEndurance(0);
	end

	-- If tree is a pine tree there are chances of pine cones to fall to the floor
	if table.concat(PineTreesDefinitions, ","):find(spriteName) then
		local treeSquare = isoTree:getSquare()
		for i=0, isoTree:getSize(), 1 do
			if ZombRand(30 - player:getPerkLevel(Perks.Strength)) == 0 then
				treeSquare:AddWorldInventoryItem("Base.Pinecone", treeSquare:getX() + ZombRand(0, 10)/10, treeSquare:getY() + ZombRand(0, 10)/10, treeSquare:getZ());
				--print("Spawned a Pine cone")
			end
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