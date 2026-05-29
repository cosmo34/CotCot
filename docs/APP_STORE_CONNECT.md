# Cot Cot — Guide App Store Connect

## 1. Créer l'application

1. Ouvre [App Store Connect](https://appstoreconnect.apple.com)
2. **Mes apps** → **+** → **Nouvelle app**
3. Renseigne :
   - **Plateformes** : iOS
   - **Nom** : Cot Cot
   - **Langue principale** : Français
   - **Bundle ID** : `com.cecilecandau.cotcot`
   - **SKU** : `cotcot-ios-001`
   - **Accès utilisateur** : Accès complet

## 2. Activer Game Center

1. App Store Connect → ton app → **Services** → **Game Center**
2. Active Game Center pour l'app
3. Crée les **leaderboards** et **achievements** listés dans `scripts/gamecenter-config.json`

### Leaderboards à créer

| Identifiant | Nom affiché |
|---|---|
| `cotcot.leaderboard.global` | Classement global |
| `cotcot.leaderboard.circuit.farm-coop` | Poulailler Express |
| `cotcot.leaderboard.circuit.farm-barn` | Grange en folie |
| … | (voir JSON complet) |

Type de score : **Entier**, tri **Décroissant**.

### Achievements à créer

| Identifiant | Nom | Points |
|---|---|---|
| `cotcot.achievement.first_win` | Première victoire | 10 |
| `cotcot.achievement.ten_wins` | Champion de la basse-cour | 25 |
| `cotcot.achievement.golden_chicken` | Poule d'or | 100 |
| … | (voir JSON complet) |

## 3. Certificats & profils (Xcode)

1. Xcode → Target **CotCot** → **Signing & Capabilities**
2. Vérifie **Automatically manage signing**
3. Capability **Game Center** (déjà dans `CotCot.entitlements`)
4. Team : ton équipe développeur

## 4. Métadonnées App Store

| Champ | Valeur suggérée |
|---|---|
| Catégorie | Jeux > Course |
| Sous-titre | Course de poules blocky |
| Description | Cot Cot est un jeu de course arcade… |
| Mots-clés | course,poule,mario kart,multijoueur,famille |
| Orientation | Paysage uniquement |

## 5. Captures d'écran requises

- iPhone 6.7" (1290 × 2796) — paysage
- iPad 13" (2064 × 2752) — paysage

Lance le jeu en simulateur et capture : menu, garage, course, résultats.

## 6. Vérification locale

```bash
cd /Users/cecilecandau/Desktop/BUREAU/APPLI/CotCot
chmod +x scripts/verify-gamecenter.sh
./scripts/verify-gamecenter.sh
xcodebuild -scheme CotCot -destination 'platform=iOS Simulator,name=iPad Pro 13-inch (M5)' build
```

## 7. Soumission TestFlight

1. Xcode → **Product** → **Archive**
2. **Distribute App** → **App Store Connect**
3. App Store Connect → **TestFlight** → ajoute testeurs internes
4. Teste : solo, compétition, multijoueur Game Center, achievements

## 8. Checklist avant review

- [ ] Game Center activé et identifiants créés
- [ ] Icône 1024×1024 dans Assets
- [ ] Politique de confidentialité (URL requise si collecte de données)
- [ ] `ITSAppUsesNonExemptEncryption` = false (déjà dans Info.plist)
- [ ] Test multijoueur sur appareil réel avec 2 comptes Game Center
