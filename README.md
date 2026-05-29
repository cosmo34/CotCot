# Cot Cot 🐔

Jeu de course de poules pour iOS/iPadOS — style Mario Kart × cartoon × Minecraft.

## Fonctionnalités (v0.2)

- 🏁 Course arcade SpriteKit avec poules voxel et caisses à objets
- 🌍 4 mondes thématiques, 8 circuits blocky
- 🐔 6 poules collectionnables avec stats et améliorations
- 🌾 Objets : graine, ver, œuf, plume, maïs
- 🏆 Mode compétition avec déblocage de circuits
- 👥 **Multijoueur temps réel** via GKMatch (sync positions 10 Hz)
- 📊 Game Center : 9 leaderboards + 9 achievements
- 🔊 Audio procédural par monde et effets d'objets
- 🎨 Icône et graphismes style cartoon × Minecraft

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
- [Guide App Store Connect](docs/APP_STORE_CONNECT.md)
- [Config Game Center](scripts/gamecenter-config.json)

## Licence

Projet privé — Cecile Candau.
