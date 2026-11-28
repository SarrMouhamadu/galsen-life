# Galsen Life V2 — Unreal Engine 5 (Full iOS : Metal 3)

Architecture C++ / UE 5.5 dédiée **100 % iOS (iPhone & iPad, Apple Silicon + Metal 3)** pour un photoréalisme maximal à **60 FPS**.

## Pipeline graphique Full iOS
- **Mobile Deferred Shading (`r.Mobile.ShadingPath=1`) + Mobile HDR** : permet de nombreuses lumières dynamiques simultanées (phares des voitures, lampadaires de Dakar, enseignes la nuit, reflets humides d'hivernage) avec d'excellentes performances sur GPU Apple.
- **Textures PBR 2K natives (ASTC)** : `import_galsen_assets.py` conserve les matériaux 2K (`Concrete049`, `Asphalt033`, `Road012A`).
- **Profils iPhone / iPhone Pro** (`Config/DefaultDeviceProfiles.ini`) : qualité haute dès l'iPhone 12/13/14 (`60 FPS`) et qualité maximale (`Shadow 2048`, `MSAA 4x`, `ScaleFactor 1.5–1.6`) sur **iPhone 15 Pro / 16 Pro**.
- **Signature & App Store prêts** (`Config/DefaultEngine.ini`) : `BundleIdentifier=com.mouhamadousarr.galsenlife`, `IOSTeamID=ZGS6PT6427`, `MinimumiOSVersion=IOS_15`, orientation Paysage, Game Center activé, et uniquement `NSMicrophoneUsageDescription` (sans permissions caméra/galerie inutilisées).

## Pré-requis sur ton Mac (Apple M4)
1. **Espace disque** : ~60 Go libres (ou SSD externe USB-C).
2. Installer **Epic Games Launcher → Unreal Engine 5.5** (cocher uniquement **iOS** dans les cibles pour économiser de l'espace disque).
3. **Xcode** (déjà installé sur ce Mac) gère automatiquement la compilation C++ et le déploiement sur ton iPhone / TestFlight.

## Démarrage rapide (3 étapes)
1. Double-cliquer sur `GalsenLifeV2.uproject` → compiler le module `GalsenLife`.
2. Dans UE5 Editor : **Tools → Execute Python Script…** → `GalsenLifeV2_UE5/Scripts/import_galsen_assets.py` (importe les 15 véhicules `.glb`, 4 HDRI 2K `.exr`, 3 matériaux PBR 2K et `dakar_plateau.geojson`).
3. Dans UE5 : activer **Settings → Preview Rendering Level → iOS Metal** puis brancher ton iPhone en USB et cliquer sur **Platforms → iOS → Quick Launch**.
