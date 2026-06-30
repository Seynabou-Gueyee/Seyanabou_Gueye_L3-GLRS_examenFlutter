# BadWallet Consumer

Application mobile Flutter pour la gestion du portefeuille BadWallet.

## Fonctionnalités
- Splash screen BadWallet moderne
- Authentification simulée via numéro de téléphone
- Dashboard avec solde masquable et transactions récentes
- Transferts d’argent via API
- Factures dynamiques avec paiement réel
- Historique complet des opérations
- Structure feature-first prête à être enrichie

## Démarrage

1. Installez Flutter SDK.
2. Exécutez :
   ```bash
   flutter pub get
   flutter run
   ```

## Génération APK

```bash
flutter build apk --release
```

## Icônes de lancement

Si vous souhaitez générer l’icône de l’application :

```bash
flutter pub get
flutter pub run flutter_launcher_icons:main
```

Le fichier APK final se trouve dans :

```bash
build/app/outputs/flutter-apk/app-release.apk
```
