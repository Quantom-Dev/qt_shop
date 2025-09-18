local ESX = exports['es_extended']:getSharedObject()
local shopOpen = false
local currentShop = nil
local playerLoaded = false
local blips = {}
local isNearShop = false
local currentNearbyShop = nil

function createBlips()
    if not Config.UseBlips then return end
    
    removeBlips()
    
    for k, location in pairs(Config.Locations) do
        local shopType = Config.ShopTypes[location.type]
        if shopType then
            local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
            
            local blipInfo = shopType.blip or Config.Blips
            SetBlipSprite(blip, blipInfo.sprite)
            SetBlipDisplay(blip, 4)
            SetBlipScale(blip, blipInfo.scale)
            SetBlipColour(blip, blipInfo.color)
            SetBlipAsShortRange(blip, blipInfo.shortRange or true)
            
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(location.name or shopType.label)
            EndTextCommandSetBlipName(blip)
            
            table.insert(blips, blip)
        end
    end
end

function removeBlips()
    if not blips then blips = {} end
    
    for i = 1, #blips do
        if DoesBlipExist(blips[i]) then
            RemoveBlip(blips[i])
        end
    end
    blips = {}
end

function displayHelpText(text)
    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

function checkNearbyShops()
    local playerCoords = GetEntityCoords(PlayerPedId())
    local closestDistance = 1000
    local closestShop = nil
    
    for k, location in pairs(Config.Locations) do
        local dist = #(playerCoords - location.coords)
        if dist < closestDistance and dist < Config.DrawDistance then
            closestDistance = dist
            closestShop = location
        end
    end
    
    if closestShop and closestDistance < 2.0 then
        if not isNearShop or currentNearbyShop ~= closestShop then
            isNearShop = true
            currentNearbyShop = closestShop
        end
    else
        isNearShop = false
        currentNearbyShop = nil
    end
end

function openShop(location)
    if shopOpen then return end
    
    local shopType = Config.ShopTypes[location.type]
    if not shopType then
        ESX.ShowNotification("Type de magasin non configuré")
        return
    end
    
    local items = {}
    for _, itemName in ipairs(shopType.items) do
        local itemInfo = Config.Items[itemName]
        if itemInfo then
            table.insert(items, {
                name = itemName,
                label = itemInfo.label,
                price = itemInfo.price,
                description = itemInfo.description,
                image = itemInfo.image,
                category = itemInfo.category
            })
        end
    end
    
    table.sort(items, function(a, b)
        if a.category == b.category then
            return a.label < b.label
        end
        return a.category < b.category
    end)
    
    currentShop = {
        type = location.type,
        name = location.name or shopType.label,
        items = items
    }
    
    SendNUIMessage({
        action = 'openShop',
        shopName = currentShop.name,
        items = items,
        categories = Config.Categories,
        currency = Config.UI.currency,
        maxItems = Config.UI.maxItemsPerPage
    })
    
    SetNuiFocus(true, true)
    shopOpen = true
    
    DisableControlActions()
end

function closeShop()
    if not shopOpen then return end
    
    SendNUIMessage({
        action = 'closeShop'
    })
    
    SetNuiFocus(false, false)
    shopOpen = false
    currentShop = nil
    
    EnableAllControlActions(0)
end

function DisableControlActions()
    CreateThread(function()
        while shopOpen do
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 257, true)
            DisableControlAction(0, 263, true)
            DisableControlAction(0, 45, true)
            DisableControlAction(0, 22, true)
            DisableControlAction(0, 44, true)
            DisableControlAction(0, 37, true)
            DisableControlAction(0, 288, true)
            DisableControlAction(0, 289, true)
            DisableControlAction(0, 170, true)
            DisableControlAction(0, 167, true)
            DisableControlAction(0, 73, true)
            DisableControlAction(2, 199, true)
            
            if IsDisabledControlJustReleased(0, Config.UI.closeKey) then
                closeShop()
            end
            
            Wait(0)
        end
    end)
end

function playAnimation(ped, dict, anim, duration)
    RequestAnimDict(dict)
    
    local timeout = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do
        Wait(10)
    end
    
    if HasAnimDictLoaded(dict) then
        TaskPlayAnim(ped, dict, anim, 8.0, -8.0, duration, 0, 0, false, false, false)
        Wait(duration)
        StopAnimTask(ped, dict, anim, 1.0)
    end
end

function getBlips()
    return blips
end

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    playerLoaded = true
    createBlips()
end)

RegisterNetEvent('esx:onPlayerLogout')
AddEventHandler('esx:onPlayerLogout', function()
    playerLoaded = false
    removeBlips()
end)

CreateThread(function()
    while not ESX do
        Wait(100)
    end
    
    if ESX.GetPlayerData().identifier then
        playerLoaded = true
        createBlips()
    end
end)

-- Thread principal pour vérifier la proximité et afficher le texte d'aide
CreateThread(function()
    while true do
        if playerLoaded then
            checkNearbyShops()
            
            if isNearShop and currentNearbyShop and not shopOpen then
                displayHelpText("Appuyez sur ~INPUT_CONTEXT~ pour accéder au magasin")
                
                if IsControlJustReleased(0, Config.Key) then
                    openShop(currentNearbyShop)
                end
            end
        end
        Wait(0)
    end
end)

-- Thread pour les marqueurs
CreateThread(function()
    while true do
        local sleep = 1000
        
        if playerLoaded and Config.UseMarkers then
            local playerCoords = GetEntityCoords(PlayerPedId())
            
            for k, location in pairs(Config.Locations) do
                local dist = #(playerCoords - location.coords)
                if dist < Config.DrawDistance then
                    sleep = 0
                    DrawMarker(
                        Config.Markers.type,
                        location.coords.x, location.coords.y, location.coords.z - 1.0,
                        0.0, 0.0, 0.0,
                        0.0, 0.0, 0.0,
                        Config.Markers.size.x, Config.Markers.size.y, Config.Markers.size.z,
                        Config.Markers.color.r, Config.Markers.color.g, Config.Markers.color.b, Config.Markers.color.a,
                        false, Config.Markers.rotate, 2, false, nil, nil, false
                    )
                end
            end
        end
        
        Wait(sleep)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        removeBlips()
        if shopOpen then
            closeShop()
        end
    end
end)

if Config.Debug then
    CreateThread(function()
        while true do
            if playerLoaded then
                local playerCoords = GetEntityCoords(PlayerPedId())
                for k, location in pairs(Config.Locations) do
                    local dist = #(playerCoords - location.coords)
                    if dist < 30 then
                        DrawMarker(1, location.coords.x, location.coords.y, location.coords.z - 1.0, 
                            0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 
                            0.5, 0.5, 0.5, 255, 0, 0, 100, 
                            false, true, 2, false, nil, nil, false)
                    end
                end
            end
            Wait(0)
        end
    end)
end

RegisterCommand('closeshop', function()
    if shopOpen then
        closeShop()
    end
end)

RegisterKeyMapping('closeshop', 'Fermer le menu du magasin', 'keyboard', 'ESCAPE')

RegisterNUICallback('close', function(data, cb)
    closeShop()
    cb('ok')
end)

RegisterNUICallback('buyItems', function(data, cb)
    if not currentShop then
        cb({success = false, message = "Aucun magasin sélectionné"})
        return
    end
    
    TriggerServerEvent('qt_shop:server:buyItems', data.items, currentShop.type)
    cb({success = true})
end)

RegisterNUICallback('getItemInfo', function(data, cb)
    local itemInfo = Config.Items[data.item]
    if itemInfo then
        cb({success = true, info = itemInfo})
    else
        cb({success = false, message = "Item non trouvé"})
    end
end)

RegisterNetEvent('qt_shop:client:openShop')
AddEventHandler('qt_shop:client:openShop', function(location)
    openShop(location)
end)

RegisterNetEvent('qt_shop:client:purchaseResult')
AddEventHandler('qt_shop:client:purchaseResult', function(success, message)
    SendNUIMessage({
        action = 'purchaseResult',
        success = success,
        message = message
    })
    
    if success then
        local playerPed = PlayerPedId()
        playAnimation(playerPed, "mp_common", "givetake1_a", 2500)
        ESX.ShowNotification(message)
    else
        ESX.ShowNotification(message)
    end
end)

RegisterNUICallback('getPlayerData', function(data, cb)
    local xPlayer = ESX.GetPlayerData()
    
    local playerData = {
        money = xPlayer.money or 0,
        bank = (xPlayer.accounts and xPlayer.accounts[1] and xPlayer.accounts[1].money) or 0,
        job = (xPlayer.job and xPlayer.job.label) or "Sans emploi",
        inventory = xPlayer.inventory or {}
    }
    
    cb(playerData)
end)

RegisterNUICallback('canPurchaseItems', function(data, cb)
    if not data.items or #data.items == 0 then
        cb({canPurchase = false, message = "Panier vide"})
        return
    end
    
    local totalPrice = 0
    for _, item in ipairs(data.items) do
        totalPrice = totalPrice + (item.price * item.quantity)
    end
    
    local xPlayer = ESX.GetPlayerData()
    local playerMoney = xPlayer.money
    
    if data.method == "bank" then
        for _, account in ipairs(xPlayer.accounts) do
            if account.name == "bank" then
                playerMoney = account.money
                break
            end
        end
    end
    
    if playerMoney >= totalPrice then
        cb({canPurchase = true, totalPrice = totalPrice})
    else
        cb({canPurchase = false, message = "Fonds insuffisants", totalPrice = totalPrice, playerMoney = playerMoney})
    end
end)

RegisterNUICallback('refreshInventory', function(data, cb)
    local xPlayer = ESX.GetPlayerData()
    
    cb({
        inventory = xPlayer.inventory or {}
    })
end)

RegisterNUICallback('checkInventorySpace', function(data, cb)
    local items = data.items
    if not items or #items == 0 then
        cb({canCarry = true})
        return
    end
    
    local xPlayer = ESX.GetPlayerData()
    local currentItems = xPlayer.inventory or {}
    
    if Config.UseOxInventory then
        cb({canCarry = true})
        return
    end
    
    local canCarry = true
    
    for _, item in ipairs(items) do
        local currentItem = nil
        
        for _, invItem in ipairs(currentItems) do
            if invItem.name == item.name then
                currentItem = invItem
                break
            end
        end
    end
    
    cb({canCarry = canCarry})
end)

RegisterNUICallback('playAnimation', function(data, cb)
    local playerPed = PlayerPedId()
    local animDict = data.dict or "mp_common"
    local animName = data.anim or "givetake1_a"
    local duration = data.duration or 2500
    
    playAnimation(playerPed, animDict, animName, duration)
    cb('ok')
end)

RegisterNUICallback('payWithMethod', function(data, cb)
    if not currentShop then
        cb({success = false, message = "Aucun magasin sélectionné"})
        return
    end
    
    if not data.items or #data.items == 0 then
        cb({success = false, message = "Panier vide"})
        return
    end
    
    if not data.method or (data.method ~= "cash" and data.method ~= "bank") then
        data.method = "cash"
    end
    
    TriggerServerEvent('qt_shop:server:buyItems', data.items, currentShop.type, data.method)
    cb({success = true})
end)

RegisterNUICallback('addToCart', function(data, cb)
    local itemInfo = Config.Items[data.item]
    
    if itemInfo then
        cb({success = true, itemInfo = itemInfo})
    else
        cb({success = false, message = "Item non trouvé"})
    end
end)

RegisterNUICallback('removeFromCart', function(data, cb)
    cb({success = true})
end)

RegisterNUICallback('clearCart', function(data, cb)
    cb({success = true})
end)

exports('getBlips', getBlips)