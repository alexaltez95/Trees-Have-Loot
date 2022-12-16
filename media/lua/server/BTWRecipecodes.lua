function Recipe.GetItemTypes.ChopTree(scriptItems)
    scriptItems:addAll(getScriptManager():getItemsTag("ChopTree"));
end

function Recipe.OnCreate.DismantleAxe(items, result, player)
    player:getInventory():AddItem("BTW.AxeHandleDamaged");
end

function Recipe.OnCreate.DismantleLumberjackAxe(items, result, player)
    player:getInventory():AddItem("BTW.LumberjackAxeHandleDamaged");
end

function Recipe.OnCreate.DismantleHandAxe(items, result, player)
    player:getInventory():AddItem("BTW.HandAxeHandleDamaged");
end

function Recipe.OnCreate.DismantlePickAxe(items, result, player)
    player:getInventory():AddItem("BTW.PickAxeHandleDamaged");
end

function Recipe.OnCreate.Hammer(items, result, player)
    player:getInventory():AddItem("BTW.HammerHandleDamaged");
end

function Recipe.OnCreate.BallPeenHammer(items, result, player)
    player:getInventory():AddItem("BTW.BallPeenHammerHandleDamaged");
end

function Recipe.OnCreate.Shovel2(items, result, player)
    player:getInventory():AddItem("BTW.Shovel2HandleDamaged");
end

function Recipe.OnCreate.SnowShovel(items, result, player)
    player:getInventory():AddItem("BTW.SnowShovelHandleDamaged");
end

function Recipe.OnCreate.CarveBowl(items, result, player)
    player:getInventory():AddItems("UnusableWood", ZombRand(1, 4));
end