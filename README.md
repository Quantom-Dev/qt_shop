# QT Shop - Système de boutiques pour ESX Legacy

## Description
QT Shop est un système complet et personnalisable de boutiques pour votre serveur FiveM utilisant ESX Legacy. Il permet d'ajouter facilement des magasins interactifs avec une interface utilisateur moderne et responsive.

## Caractéristiques
- Interface utilisateur moderne et intuitive
- Système de catégories pour organiser les produits
- Recherche et tri des produits
- Panier d'achat
- Plusieurs méthodes de paiement (espèces/carte bancaire)
- Support pour différents types de magasins (supérettes, magasins d'alcool, quincailleries, etc.)
- Système de remises pour certains métiers
- Blips et marqueurs personnalisables
- Compatibilité avec l'inventaire ESX standard et ox_inventory
- Notifications visuelles lors des achats

## Dépendances
- ESX Legacy
- ox_inventory (optionnel)

## Installation
1. Téléchargez les fichiers et placez-les dans votre dossier `resources`
2. Ajoutez `ensure qt_shop` à votre fichier `server.cfg`
3. Redémarrez votre serveur

## Configuration
Le fichier `config.lua` vous permet de personnaliser entièrement le script:

### Options générales
```lua
Config.Debug = false -- Activer/désactiver le mode debug
Config.UseBlips = true -- Afficher les blips sur la carte
Config.UseMarkers = true -- Afficher les marqueurs au sol
Config.DrawDistance = 10.0 -- Distance d'affichage des marqueurs
Config.UseOxInventory = false -- Utiliser ox_inventory au lieu de l'inventaire ESX standard
Config.MaxItemQuantity = 100 -- Quantité maximale d'un item qu'un joueur peut acheter en une fois
Config.Key = 38 -- Touche E par défaut pour interagir avec les magasins
```

### Remises pour les métiers
Vous pouvez définir des remises pour certains métiers:
```lua
Config.JobDiscounts = {
    police = 0.10, -- 10% de remise pour la police
    ambulance = 0.15, -- 15% de remise pour les ambulanciers
}
```

### Types de magasins
Créez différents types de magasins avec leurs propres articles:
```lua
Config.ShopTypes = {
    general = {
        label = "Supérette",
        blip = {sprite = 52, scale = 0.7, color = 2, shortRange = true},
        items = {"water", "cola", "burger", "donut", "colacherry", "drpepper", "fantaorange", "redbull", "carwash_ticket"}
    },
    -- Ajoutez d'autres types de magasins ici
}
```

### Articles
Définissez tous les articles disponibles dans vos magasins:
```lua
Config.Items = {
    water = {
        label = "Eau",
        price = 7,
        category = "drink",
    },
    -- Ajoutez d'autres articles ici
}
```

### Emplacements des magasins
Configurez l'emplacement de chaque magasin sur la carte:
```lua
Config.Locations = {
    {type = "general", coords = vector3(25.7, -1347.3, 29.49), name = "Supérette 24/7"},
    -- Ajoutez d'autres emplacements ici
}
```

## Utilisation
Les joueurs peuvent interagir avec les magasins en appuyant sur la touche E (par défaut) à proximité d'un magasin. L'interface utilisateur s'ouvrira, permettant aux joueurs de:
1. Parcourir les produits par catégorie
2. Rechercher des produits
3. Trier les produits par nom ou prix
4. Ajouter des produits au panier
5. Modifier les quantités dans le panier
6. Choisir entre payer en espèces ou par carte bancaire

## Commandes administratives
```
/openshop [type] - Ouvre un magasin spécifique (nécessite les permissions admin)
Types disponibles: general, liquor, general2, quincaille, vtt, electrique, masque
```

## Exports côté serveur
```lua
exports['qt_shop']:getShopItems(shopType) -- Récupère tous les articles d'un type de magasin
exports['qt_shop']:getItemPrice(itemName, shopType) -- Récupère le prix d'un article dans un type de magasin
exports['qt_shop']:canPlayerBuyItems(xPlayer, items, paymentMethod) -- Vérifie si un joueur peut acheter des articles
exports['qt_shop']:givePlayerItems(source, items) -- Donne des articles à un joueur
exports['qt_shop']:canPlayerCarryItems(source, items) -- Vérifie si un joueur peut porter des articles
```

## Développement et Support
Pour toute question ou problème concernant ce script, n'hésitez pas à me contacter.

## Licence
Ce script est distribué sous licence privée et ne peut être redistribué sans autorisation.

---

J'espère que vous apprécierez ce système de boutiques pour votre serveur! N'hésitez pas à me faire part de vos commentaires ou suggestions d'amélioration.
