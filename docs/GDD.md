# Cot Cot — Game Design Document

## Concept

**Cot Cot** est un jeu de course arcade sur iOS/iPadOS où des poules s'affrontent sur des circuits blocky. Le gameplay s'inspire de Mario Kart : objets, boosts, mondes thématiques, progression et multijoueur Game Center.

## Direction artistique

- **Cartoon** : poules expressives, UI arrondie et colorée
- **Minecraft** : pistes en blocs, textures voxel simplifiées
- **Mario Kart** : caisses à objets, positions en course, trophées

## Modes de jeu

| Mode | Description |
|------|-------------|
| Course libre | Entraînement sur circuits débloqués |
| Compétition | Gagne des trophées → débloque circuits et mondes |
| Multijoueur | Matchmaking Game Center (2–4 joueurs) |

## Mondes & circuits

1. **Ferme Pixel** — Poulailler Express, Grange en folie
2. **Forêt Blocky** — Ring des champignons, Rivière tortueuse
3. **Montagne Cube** — Glacier glissant, Pic du Coq
4. **Désert Voxel** — Oasis pixel, Dunes infernales

## Poules collectionnables

| Poule | Rareté | Spécialité |
|-------|--------|------------|
| Coco | Commune | Équilibrée (starter) |
| Pepper | Rare | Vitesse max |
| Berta | Rare | Poids / ver prolongé |
| Flash | Épique | Accélération |
| Pixel | Épique | Style blocky |
| Dorée | Légendaire | Chance sur objets |

## Objets

- 🌾 **Graine** — boost vitesse
- 🪱 **Ver** — grossissement temporaire
- 🥚 **Œuf** — projectile
- 🪶 **Plume** — bouclier
- 🌽 **Maïs** — aimant à objets

## Progression

- Pièces 🪙 gagnées en course
- Plumes 🪶 via compétitions
- Améliorations de stats au garage (10 niveaux max)
- Déblocage de circuits via trophées compétition

## Game Center

- Leaderboard global : `cotcot.leaderboard.global`
- Matchmaking multijoueur
- Achievements (à configurer dans App Store Connect)

## Stack technique

- SwiftUI (menus)
- SpriteKit (course top-down blocky)
- GameKit (Game Center)
- MVVM + Services + Managers
