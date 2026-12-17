# Murmure

**Tu parles. Murmure écrit.** — *You speak. Murmure writes.*

Murmure est une app de dictée vocale pour macOS, gratuite, open source et 100 % locale.
Maintiens un raccourci, parle, relâche : le texte s'écrit là où se trouve ton curseur,
dans n'importe quelle app. La transcription tourne sur ton Mac avec
[Whisper](https://github.com/openai/whisper) via [WhisperKit](https://github.com/argmaxinc/WhisperKit).
Aucun compte, aucun serveur, aucune donnée envoyée.

> **English** — Murmure is a free, open-source, fully local voice dictation app for macOS.
> Hold a shortcut, speak, release: your words are typed wherever your cursor is.
> Transcription runs on-device with Whisper (WhisperKit). The app and the website are
> available in English and French.

## Fonctionnalités

- **Raccourci global** : `⌥ Espace` par défaut, modifiable. Maintenir pour parler, ou appuyer
  une fois pour commencer et une fois pour finir. `Échap` annule. Les touches « maintenir »
  seules sont possibles (⌥ droite, ⌘ droite, fn).
- **Français et anglais détectés automatiquement**, sans traduction ; une centaine d'autres
  langues au choix.
- **Micro toujours prêt** : la dictée démarre dès l'appui, la demi-seconde précédente est gardée.
  Choix du micro, volume d'entrée et normalisation automatique.
- **Parakeet Ultra** (recommandé, via [FluidAudio](https://github.com/FluidInference/FluidAudio)) :
  modèle NVIDIA exécuté sur le Neural Engine, texte quasi instantané, ponctuation incluse,
  25 langues européennes détectées automatiquement. ≈ 630 Mo, téléchargé une fois.
- **Modèles Whisper** de Base à Large v3 Turbo, téléchargés une fois, exécutés en local.
- **Collage automatique** avec restauration du presse-papiers.
- **Historique** local, avec recherche.
- Interface en français ou en anglais, selon la langue du Mac.

## Prérequis

- macOS 14 (Sonoma) ou plus récent, Mac avec puce Apple
- Pour compiler : Command Line Tools pour Xcode 16 ou plus (Swift 5.9 minimum)

## Compiler et créer le DMG

```bash
./Scripts/build.sh          # → dist/Murmure.app
./Scripts/make_dmg.sh       # → dist/Murmure-1.0.0.dmg
VERSION=1.1.0 ./Scripts/make_dmg.sh
```

`Scripts/make_signing_cert.sh` crée (une fois) un certificat de signature local : signée avec,
l'app garde ses autorisations macOS (micro, accessibilité) d'une version à l'autre.

## Installer

1. Ouvre le `.dmg` et glisse **Murmure** dans **Applications**.
2. Murmure n'est pas encore notarisé par Apple : au premier lancement, ouvre
   **Réglages Système › Confidentialité et sécurité** et clique sur **Ouvrir quand même**.
3. Dans Murmure, **Réglages › Pour bien démarrer** : autorise le micro et l'accessibilité,
   puis télécharge le modèle vocal recommandé (environ 630 Mo, une seule fois).

## Structure

| Dossier | Contenu |
|---|---|
| `Sources/Murmure` | App SwiftUI (audio, transcription, raccourcis, interface) |
| `Resources` | Info.plist, icône, textes localisés |
| `Scripts` | Build, DMG, icône, certificat de signature local |
| `website` | Site de présentation et de téléchargement (React, Vite, Tailwind, pré-rendu FR / EN) |

## Licence

[MIT](LICENSE) © 2026 mgdlnjp
