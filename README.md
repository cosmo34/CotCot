# Cot Cot 🐔

Jeu de course de poules pour iOS/iPadOS — style Mario Kart × cartoon × Minecraft.

## Fonctionnalités (v0.1)

- 🏁 Course arcade SpriteKit avec poules et caisses à objets
- 🌍 4 mondes, 8 circuits
- 🐔 6 poules collectionnables avec stats et améliorations
- 🌾 Objets : graine (vitesse), ver (grossissement), œuf, plume, maïs
- 🏆 Mode compétition avec déblocage de circuits
- 👥 Multijoueur Game Center (matchmaking)
- 📊 Classement Game Center

## Prérequis

- Xcode 16+
- iOS 17+
- Compte développeur Apple (Game Center)

## Lancer le projet

```bash
open CotCot.xcodeproj
```

Choisis un simulateur iPhone ou iPad en **mode paysage** et lance `CotCot`.

## Configuration Game Center

1. Crée l'app dans [App Store Connect](https://appstoreconnect.apple.com)
2. Active Game Center
3. Crée le leaderboard `cotcot.leaderboard.global`
4. Bundle ID : `com.cecilecandau.cotcot`

## Structure

```
CotCot/
├── App/           # Entrée, navigation, GameModel
├── Models/        # Poules, circuits, objets, progression
├── ViewModels/    # Logique UI
├── Views/         # SwiftUI
├── Services/      # Catalogues, moteur de course, sauvegarde
├── Managers/      # Game Center
├── Game/          # SpriteKit (RaceScene, nodes)
└── Utilities/     # Thème, extensions
```

## Documentation

- [Game Design Document](docs/GDD.md)

## Licence

Projet privé — Cecile Candau.
