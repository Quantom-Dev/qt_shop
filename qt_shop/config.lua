Config = {}

Config.Debug = false -- Activer/désactiver le mode debug
Config.UseBlips = true -- Afficher les blips sur la carte
Config.UseMarkers = true -- Afficher les marqueurs au sol
Config.DrawDistance = 10.0 -- Distance d'affichage des marqueurs
Config.UseOxInventory = false -- Utiliser ox_inventory au lieu de l'inventaire ESX standard
Config.MaxItemQuantity = 100 -- Quantité maximale d'un item qu'un joueur peut acheter en une fois
Config.Key = 38 -- Touche E par défaut pour interagir avec les magasins

Config.Markers = {
    type = 23, -- Type de marqueur
    size = {x = 0.5, y = 0.5, z = 0.5}, -- Taille du marqueur
    color = {r = 139, g = 139, b = 139, a = 100}, -- Couleur du marqueur (RGBA)
    rotate = false -- Rotation du marqueur
}

Config.Blips = {
    sprite = 52,
    scale = 0.7,
    color = 2,
    shortRange = true
}

Config.UI = {
    currency = "$",
    maxItemsPerPage = 12,
    closeKey = 177
}

Config.Categories = {
    mask = {label = "Masque"},
    food = {label = "Nourriture"},
    drink = {label = "Boissons"},
    alcohol = {label = "Alcool"},
    quincail = {label = "Quincaillerie"},
    elec = {label = "Boutique Electronique"},
    velo = {label = "Magasin de Vélo"},
    misc = {label = "Divers"}
}

Config.JobDiscounts = {
    police = 0.10,
    ambulance = 0.15,
}

Config.ShopTypes = {
    general = {
        label = "Supérette",
        blip = {sprite = 52, scale = 0.7, color = 2, shortRange = true},
        items = {"water", "cola", "burger", "donut", "colacherry", "drpepper", "fantaorange", "redbull", "carwash_ticket"}
    },
    general2 = {
        label = "LTD",
        blip = {sprite = 628, scale = 0.7, color = 29, shortRange = true},
        items = {"water", "cola", "burger", "donut", "colacherry", "drpepper", "fantaorange", "redbull", "carwash_ticket"}
    },
    quincaille = {
        label = "Quincaillerie",
        blip = {sprite = 566, scale = 0.7, color = 24, shortRange = true},
        items = {"purplelight", "fertilizer", "flowerpot", "distilledwater","empty_bag"}
    },
    vtt = {
        label = "Magasin Vélo",
        blip = {sprite = 280, scale = 0.7, color = 27, shortRange = true},
        items = {"bmx", "cruiser", "fixter", "scorcher", "tribike", "tribike2", "tribike3"}
    },
    electrique = {
        label = "Boutique Electronique",
        blip = {sprite = 459, scale = 0.7, color = 24, shortRange = true},
        items = {"camera", "sdcard", "radio", "vending_machine_large_combo", "vending_machine_small_snack", "vending_machine_medium_drink"}
    },
    liquor = {
        label = "Magasin d'alcool",
        blip = {sprite = 93, scale = 0.7, color = 5, shortRange = true},
        items = {"ambeer", "beer", "corona", "housered", "jack_daniels", "pisswaser1", "pisswaser2", "pisswaser3", "schnapps", "stronzo_beer", "vodka", "cervenaflasa", "bielaflasa", "ruzovaflasa"}
    },
    masque = {
        label = "Magasin de masque",
        blip = {sprite = 362, scale = 0.7, color = 50, shortRange = true},
        items = {"mask_cochon", "mask_crane", "mask_singe", "mask_hokey", "mask_singe2", "mask_orc", "mask_noel", "mask_hokeybleu", "mask_hokeynoir", "mask_cagoule", "mask_bandananoir", "mask_clown", "mask_mortr" }
    }
}

Config.Items = {
-----------------------------------------------------------------------------------------------------
--------------------------------------------- Nourritures -------------------------------------------
-----------------------------------------------------------------------------------------------------
    burger = {
        label = "Burger",
        price = 10,
        category = "food",
    },
    donut = {
        label = "Donut",
        price = 15,
        category = "food",
    },
    
-----------------------------------------------------------------------------------------------------
--------------------------------------------- Boissons ----------------------------------------------
-----------------------------------------------------------------------------------------------------
    water = {
        label = "Eau",
        price = 7,
        category = "drink",
    },
    cola = {
        label = "eCola",
        price = 12,
        category = "drink",
    },
    colacherry = {
        label = "ecola Cherry",
        price = 15,
        category = "drink",
    },
    drpepper = {
        label = "eCola Pepper",
        price = 14,
        category = "drink",
    },
    fantaorange = {
        label = "Fanta orange",
        price = 13,
        category = "drink",
    },
    redbull = {
        label = "RedBull",
        price = 17,
        category = "drink",
    },
-----------------------------------------------------------------------------------------------------
--------------------------------------------- Alcool ------------------------------------------------
-----------------------------------------------------------------------------------------------------
    beer = {
        label = "Bière",
        price = 25,
        category = "alcohol",
    },
    ambeer = {
        label = "Am'Bière",
        price = 25,
        category = "alcohol",
    },
    corona = {
        label = "Corona",
        price = 30,
        category = "alcohol",
    },
    housered = {
        label = "Housered",
        price = 25,
        category = "alcohol",
    },
    jack_daniels = {
        label = "Jack Daniels",
        price = 50,
        category = "alcohol",
    },
    pisswaser1 = {
        label = "Pisswaser brune",
        price = 20,
        category = "alcohol",
    },
    pisswaser2 = {
        label = "Pisswaser blanche",
        price = 24,
        category = "alcohol",
    },
    pisswaser3 = {
        label = "Pisswaser noire",
        price = 30,
        category = "alcohol",
    },
    schnapps = {
        label = "Schnapps",
        price = 95,
        category = "alcohol",
    },
    stronzo_beer = {
        label = "Stronzo Bière",
        price = 20,
        category = "alcohol",
    },
    vodka = {
        label = "Vodka",
        price = 52,
        category = "alcohol",
    },
    cervenaflasa = {
        label = "Vin rouge",
        price = 60,
        category = "alcohol",
    },
    bielaflasa = {
        label = "Vin blanc",
        price = 55,
        category = "alcohol",
    },
    ruzovaflasa = {
        label = "Vin rosé",
        price = 63,
        category = "alcohol",
    },
-----------------------------------------------------------------------------------------------------
--------------------------------------------- Divers ------------------------------------------------
-----------------------------------------------------------------------------------------------------

    carwash_ticket = {
        label = "Ticket de Carwash",
        price = 10,
        category = "misc",
    },

-----------------------------------------------------------------------------------------------------
--------------------------------------------- Quincaille --------------------------------------------
-----------------------------------------------------------------------------------------------------

            purplelight = {
            label = "Lumière violette",
            price = 150,
            category = "quincail",
        },
            fertilizer = {
                label = "Fertilisant",
                price = 50,
                category = "quincail",
            },
            flowerpot = {
                label = "Pot de Fleurs",
                price = 25,
                category = "quincail",
            },
            distilledwater = {
                label = "Bidon D\'eau purrifier",
                price = 10,
                category = "quincail",
            },
            empty_bag = {
                label = "Pochon vide",
                price = 10,
                category = "quincail",
            },

-----------------------------------------------------------------------------------------------------
--------------------------------------------- Electrique --------------------------------------------
-----------------------------------------------------------------------------------------------------

        camera = {
        label = "appareil photo",
        price = 750,
        category = "elec",
    },
        sdcard = {
        label = "carte sd",
        price = 500,
        category = "elec",
    },
        radio = {
        label = "Radio",
        price = 1500,
        category = "elec",
    },
    vending_machine_large_combo = {
        label = "Grand Distributeur",
        price = 150,
        category = "elec",
    },
    vending_machine_medium_drink = {
        label = "Distributeur Soda",
        price = 150,
        category = "elec",
    },
    vending_machine_small_snack = {
        label = "Distributeur Snack",
        price = 150,
        category = "elec",
    },

-----------------------------------------------------------------------------------------------------
--------------------------------------------- Vélo --------------------------------------------------
-----------------------------------------------------------------------------------------------------

            bmx = {
            label = "BMX",
            price = 150,
            category = "velo",
        },
            cruiser = {
                label = "Cruiser",
                price = 10,
                category = "velo",
            },
            fixter = {
                label = "Vélo de course",
                price = 50,
                category = "velo",
            },
            scorcher = {
                label = "VTT",
                price = 25,
                category = "velo",
            },
            tribike = {
                label = "Vélo de triathlon",
                price = 50,
                category = "velo",
            },
            tribike2 = {
                label = "Vélo de triathlon endurance",
                price = 25,
                category = "velo",
            },
            tribike3 = {
                label = "Vélo de triathlon pro",
                price = 25,
                category = "velo",
            },

-----------------------------------------------------------------------------------------------------
------------------------------------------- Masque --------------------------------------------------
-----------------------------------------------------------------------------------------------------

            mask_cochon = {
                label = "Masque cochon",
                price = 25,
                category = "mask",
            },
            mask_crane = {
                label = "Masque de crane",
                price = 25,
                category = "mask",
            },
            mask_singe = {
                label = "Masque de singe",
                price = 25,
                category = "mask",
            },
            mask_hokey = {
                label = "Masque de hokey",
                price = 25,
                category = "mask",
            },
            mask_singe2 = {
                label = "Masque de singe",
                price = 25,
                category = "mask",
            },
            mask_orc = {
                label = "Masque d'orc",
                price = 25,
                category = "mask",
            },
            mask_noel = {
                label = "Masque de noel",
                price = 25,
                category = "mask",
            },
            mask_hokeybleu = {
                label = "Masque de hokey bleu",
                price = 25,
                category = "mask",
            },
            mask_hokeynoir = {
                label = "Masque de hokey noir",
                price = 25,
                category = "mask",
            },
            mask_cagoule = {
                label = "Masque de hokey noir",
                price = 25,
                category = "mask",
            },
            mask_bandananoir = {
                label = "Bandana Noir",
                price = 25,
                category = "mask",
            },
            mask_clown = {
                label = "Masque de clown",
                price = 25,
                category = "mask",
            },
            mask_mortr = {
                label = "Masque de sicario",
                price = 25,
                category = "mask",
            },
            

}

Config.Locations = {
    -- Supérettes
    {type = "general", coords = vector3(25.7, -1347.3, 29.49), name = "Supérette 24/7"},
    {type = "general", coords = vector3(373.8, 325.8, 103.5), name = "Supérette 24/7"},
    {type = "general", coords = vector3(2557.4, 382.2, 108.6), name = "Supérette 24/7"},
    {type = "general", coords = vector3(-3038.9, 585.9, 7.9), name = "Supérette 24/7"},
    {type = "general", coords = vector3(-3241.9, 1001.4, 12.8), name = "Supérette 24/7"},
    {type = "general", coords = vector3(547.4, 2671.7, 42.1), name = "Supérette 24/7"},
    {type = "general", coords = vector3(1961.4, 3740.6, 32.3), name = "Supérette 24/7"},
    {type = "general", coords = vector3(2678.9, 3280.6, 55.2), name = "Supérette 24/7"},
    {type = "general", coords = vector3(1729.2, 6414.1, 35.0), name = "Supérette 24/7"},
    {type = "general", coords = vector3(-1204.74, -1459.55, 4.37), name = "Truth Organic"},
    -- LTD
    {type = "general2", coords = vector3(-48.31, -1757.29, 29.42), name = "LTD"},
    {type = "general2", coords = vector3(-707.41, -914.13, 19.22), name = "LTD"},
    {type = "general2", coords = vector3(1163.24, -323.6, 69.2), name = "LTD"},
    {type = "general2", coords = vector3(-1820.8, 792.64, 138.12), name = "LTD"},     
    -- Quincaille
    {type = "quincaille", coords = vector3(2735.55, 3485.83, 55.7), name = "You Tool"},
    -- Boutique Electrique
    {type = "electrique", coords = vector3(-1232.28, -1442.03, 4.37), name = "Digital Den"},
    -- Velo
    {type = "vtt", coords = vector3(-1203.96, -1512.94, 4.37), name = "Pro Bike"},
    -- Magasin Masque
    {type = "masque", coords = vector3(-1263.98, -1426.01, 4.37), name = "Magasin de Masque"},      
    -- Magasins d'alcool
    {type = "liquor", coords = vector3(-1208.46, -1508.08, 4.37), name = "Brewery"},
    {type = "liquor", coords = vector3(1135.8, -982.2, 46.4), name = "Rob's Liquor"},
    {type = "liquor", coords = vector3(-1222.9, -906.9, 12.3), name = "Rob's Liquor"},
    {type = "liquor", coords = vector3(-1487.5, -379.1, 40.1), name = "Rob's Liquor"},
    {type = "liquor", coords = vector3(-2968.2, 390.9, 15.0), name = "Rob's Liquor"},
    {type = "liquor", coords = vector3(1166.0, 2708.9, 38.1), name = "Rob's Liquor"}
}