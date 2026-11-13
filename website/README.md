# Site de Murmure

Site vitrine statique (React, TypeScript, Tailwind CSS) : page d’accueil et page de téléchargement.

## Développer

```bash
npm install
npm run dev        # http://localhost:5173
```

## Publier une version

1. Construis l’app et le DMG à la racine du projet :
   `./Scripts/build.sh && ./Scripts/make_dmg.sh`
2. Construis le site : `npm run build`
   Le script `sync` copie le DMG le plus récent de `../dist` dans `public/downloads/`
   et écrit `src/release.json` (version, taille, empreinte SHA-256, date).
   Le build pré-rend chaque page en français (`/`, `/telecharger/`) et en anglais (`/en/`, `/en/download/`).
3. **Avant la mise en ligne**, indique l’adresse publique du site dans `site.config.json`
   (`"siteUrl": "https://ton-domaine.fr"`) ou via `SITE_URL=https://… npm run build`.
   Sans elle, les balises canonical / hreflang et le `sitemap.xml` ne sont pas générés.
4. Déploie le dossier `dist/` sur n’importe quel hébergement statique
   (GitHub Pages, Netlify, Vercel, Cloudflare Pages…).

Après la mise en ligne : déclare `https://ton-domaine.fr/sitemap.xml` dans Google Search Console
et Bing Webmaster Tools, puis teste les pages avec PageSpeed Insights et le test des résultats enrichis.

Pour un hébergement dans un sous-dossier (ex. GitHub Pages de projet) :
`npx vite build --base=/nom-du-depot/`
