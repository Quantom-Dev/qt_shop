local ESX = exports['es_extended']:getSharedObject()

function canPlayerBuyItems(xPlayer, items, paymentMethod)
    if not xPlayer then
        return false, "Joueur non trouvé", 0
    end
    
    local totalPrice = 0
    for _, item in ipairs(items) do
        totalPrice = totalPrice + (item.price * item.quantity)
    end
    
    local discount = 0
    local playerJob = xPlayer.getJob()
    
    if playerJob and Config.JobDiscounts[playerJob.name] then
        discount = Config.JobDiscounts[playerJob.name]
        totalPrice = math.floor(totalPrice * (1 - discount))
    end
    
    local playerMoney = 0
    if paymentMethod == "bank" then
        playerMoney = xPlayer.getAccount('bank').money
    else
        playerMoney = xPlayer.getMoney()
    end
    
    if playerMoney < totalPrice then
        return false, "Fonds insuffisants", totalPrice
    end
    
    return true, "OK", totalPrice
end

function givePlayerItems(source, items)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return false, "Joueur non trouvé"
    end
    
    local allItemsGiven = true
    local failedItems = {}
    
    if Config.UseOxInventory then
        for _, item in ipairs(items) do
            local success, result = pcall(function()
                return exports.ox_inventory:AddItem(source, item.name, item.quantity)
            end)
            
            if not success or not result then
                allItemsGiven = false
                table.insert(failedItems, item.name)
            end
        end
    else
        for _, item in ipairs(items) do
            if not xPlayer.addInventoryItem(item.name, item.quantity) then
                allItemsGiven = false
                table.insert(failedItems, item.name)
            end
        end
    end
    
    if allItemsGiven then
        return true, "Items ajoutés avec succès"
    else
        return false, "Certains items n'ont pas pu être ajoutés à votre inventaire: " .. table.concat(failedItems, ", ")
    end
end

function getItemPrice(itemName, shopType)
    local itemConfig = Config.Items[itemName]
    
    if not itemConfig then
        return nil
    end
    
    if not isItemInShop(itemName, shopType) then
        return nil
    end
    
    return itemConfig.price
end

function getShopItems(shopType)
    local shopConfig = Config.ShopTypes[shopType]
    
    if not shopConfig or not shopConfig.items then
        return {}
    end
    
    local items = {}
    
    for _, itemName in ipairs(shopConfig.items) do
        local itemConfig = Config.Items[itemName]
        
        if itemConfig then
            table.insert(items, {
                name = itemName,
                label = itemConfig.label,
                price = itemConfig.price,
                description = itemConfig.description,
                image = itemConfig.image,
                category = itemConfig.category,
                weight = itemConfig.weight or 0
            })
        end
    end
    
    return items
end

function canPlayerCarryItems(source, items)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return false, "Joueur non trouvé"
    end
    
    if Config.UseOxInventory then
        local success, result = pcall(function()
            return exports.ox_inventory:CanCarryItems(source, convertToOxItems(items))
        end)
        
        if not success then
            return true, "OK (erreur vérification)"
        end
        
        return result, "OK"
    else
        for _, item in ipairs(items) do
            if not xPlayer.canCarryItem(item.name, item.quantity) then
                return false, "Inventaire plein pour " .. item.name
            end
        end
    end
    
    return true, "OK"
end

function isItemInShop(itemName, shopType)
    local shopConfig = Config.ShopTypes[shopType]
    
    if not shopConfig or not shopConfig.items then
        return false
    end
    
    for _, shopItemName in ipairs(shopConfig.items) do
        if shopItemName == itemName then
            return true
        end
    end
    
    return false
end

function convertToOxItems(items)
    local oxItems = {}
    
    for _, item in ipairs(items) do
        table.insert(oxItems, {
            item = item.name,
            count = item.quantity
        })
    end
    
    return oxItems
end

function getAvailableShopTypes()
    local types = {}
    for type, _ in pairs(Config.ShopTypes) do
        table.insert(types, type)
    end
    return table.concat(types, ", ")
end

RegisterNetEvent('qt_shop:server:buyItems')
AddEventHandler('qt_shop:server:buyItems', function(items, shopType, paymentMethod)
    local source = source
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if not xPlayer then
        return
    end
    
    if not Config.ShopTypes[shopType] then
        TriggerClientEvent('qt_shop:client:purchaseResult', source, false, "Type de magasin invalide")
        return
    end
    
    local validItems = {}
    local totalPrice = 0
    local totalWeight = 0
    
    for _, item in ipairs(items) do
        local itemConfig = Config.Items[item.name]
        local isValidShopItem = isItemInShop(item.name, shopType)
        
        if itemConfig and isValidShopItem then
            if itemConfig.price ~= item.price then
                TriggerClientEvent('qt_shop:client:purchaseResult', source, false, "Prix incorrect pour " .. itemConfig.label)
                return
            end
            
            if item.quantity <= 0 or item.quantity > Config.MaxItemQuantity then
                TriggerClientEvent('qt_shop:client:purchaseResult', source, false, "Quantité invalide pour " .. itemConfig.label)
                return
            end
            
            totalPrice = totalPrice + (item.price * item.quantity)
            totalWeight = totalWeight + ((itemConfig.weight or 0) * item.quantity)
            
            table.insert(validItems, {
                name = item.name,
                quantity = item.quantity,
                price = item.price,
                weight = itemConfig.weight or 0
            })
        else
            TriggerClientEvent('qt_shop:client:purchaseResult', source, false, "Item invalide: " .. (item.name or "inconnu"))
            return
        end
    end
    
    if not paymentMethod then
        paymentMethod = "cash"
    end
    
    local canBuy, message, finalPrice = canPlayerBuyItems(xPlayer, validItems, paymentMethod)
    
    if not canBuy then
        TriggerClientEvent('qt_shop:client:purchaseResult', source, false, message)
        return
    end
    
    local canCarryItems = true
    
    if Config.UseOxInventory then
        local success, result = pcall(function()
            return exports.ox_inventory:CanCarryItems(source, convertToOxItems(validItems))
        end)
        
        if not success then

        elseif not result then
            canCarryItems = false
        end
    else
        for _, item in ipairs(validItems) do
            if not xPlayer.canCarryItem(item.name, item.quantity) then
                canCarryItems = false
                break
            end
        end
    end
    
    if not canCarryItems then
        TriggerClientEvent('qt_shop:client:purchaseResult', source, false, "Inventaire plein")
        return
    end
    
    if paymentMethod == "bank" then
        xPlayer.removeAccountMoney('bank', totalPrice)
    else
        xPlayer.removeMoney(totalPrice)
    end
    
    local allItemsGiven = true
    local failedItems = {}
    
    if Config.UseOxInventory then
        for _, item in ipairs(validItems) do
            local success, result = pcall(function()
                return exports.ox_inventory:AddItem(source, item.name, item.quantity)
            end)
            
            if not success or not result then
                allItemsGiven = false
                table.insert(failedItems, item.name)
            end
        end
    else
        for _, item in ipairs(validItems) do
            if not xPlayer.addInventoryItem(item.name, item.quantity) then
                allItemsGiven = false
                table.insert(failedItems, item.name)
            end
        end
    end
    
    if not allItemsGiven then
        local refundAmount = 0
        for _, failedItem in ipairs(failedItems) do
            for _, validItem in ipairs(validItems) do
                if validItem.name == failedItem then
                    refundAmount = refundAmount + (validItem.price * validItem.quantity)
                    break
                end
            end
        end
        
        if refundAmount > 0 then
            if paymentMethod == "bank" then
                xPlayer.addAccountMoney('bank', refundAmount)
            else
                xPlayer.addMoney(refundAmount)
            end
        end
        
        TriggerClientEvent('qt_shop:client:purchaseResult', source, true, "Achat partiellement réussi. Certains items n'ont pas pu être ajoutés à votre inventaire.")
    else        
        TriggerClientEvent('qt_shop:client:purchaseResult', source, true, "Achat effectué avec succès! Total: " .. totalPrice .. Config.UI.currency)
    end
end)

-- Commandes
ESX.RegisterCommand('openshop', 'admin', function(xPlayer, args, showError)
    local shopType = args.type
    
    if not Config.ShopTypes[shopType] then
        showError("Type de magasin invalide. Types disponibles: " .. getAvailableShopTypes())
        return
    end
    
    local playerCoords = xPlayer.getCoords()
    local closestShop = nil
    local closestDist = 1000000
    
    for _, location in pairs(Config.Locations) do
        if location.type == shopType then
            local dist = #(vector3(playerCoords.x, playerCoords.y, playerCoords.z) - location.coords)
            if dist < closestDist then
                closestDist = dist
                closestShop = location
            end
        end
    end
    
    if closestShop then
        TriggerClientEvent('qt_shop:client:openShop', xPlayer.source, closestShop)
    else
        showError("Aucun magasin de ce type trouvé")
    end
end, true, {help = "Ouvrir un shop spécifique", validate = true, arguments = {
    {name = 'type', help = "Type de magasin (general, liquor, general2, quincaille, vtt, electrique, masque )", type = 'string'}
}})

exports('getShopItems', getShopItems)
exports('getItemPrice', getItemPrice)
exports('canPlayerBuyItems', canPlayerBuyItems)
exports('givePlayerItems', givePlayerItems)
exports('canPlayerCarryItems', canPlayerCarryItems)