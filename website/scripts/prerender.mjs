// Pre-renders every page in French and English after `vite build`, and writes the
// SEO files (canonical, hreflang, Open Graph, JSON-LD, sitemap.xml, robots.txt).
//
// The public site address comes from SITE_URL or site.config.json ("siteUrl").
// Without it, pages are still pre-rendered but absolute-URL tags and the sitemap are skipped.
import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const root = dirname(dirname(fileURLToPath(import.meta.url)))
const dist = join(root, 'dist')
const config = JSON.parse(readFileSync(join(root, 'site.config.json'), 'utf8'))
const site = (process.env.SITE_URL || config.siteUrl || '').replace(/\/$/, '')
const release = JSON.parse(readFileSync(join(root, 'src', 'release.json'), 'utf8'))
const { render, faq } = await import(pathToFileURL(join(root, 'dist-ssr', 'entry-server.js')).href)

const paths = {
  home: { fr: '/', en: '/en/' },
  download: { fr: '/telecharger/', en: '/en/download/' },
}

const meta = {
  home: {
    fr: {
      title: 'Murmure · Dictée vocale gratuite et 100 % locale',
      description: 'Maintiens ⌥ Espace, parle, et ton texte s’écrit au curseur. Dictée vocale gratuite, sans compte, transcrite par Whisper sur ton appareil. Disponible sur Mac.',
    },
    en: {
      title: 'Murmure · Free, private voice dictation that runs locally',
      description: 'Hold ⌥ Space, speak, and your words appear at your cursor. Free voice-to-text with no account, transcribed by Whisper on your device. Available on Mac.',
    },
  },
  download: {
    fr: {
      title: 'Télécharger Murmure pour Mac · bientôt Windows, iOS, Android',
      description: `Télécharge Murmure ${release.version} pour macOS ${release.minimumMacOS}+ (puce Apple) : dictée vocale gratuite et locale, installée en une minute. Windows, iOS et Android en préparation.`,
    },
    en: {
      title: 'Download Murmure for Mac · Windows, iOS and Android soon',
      description: `Download Murmure ${release.version} for macOS ${release.minimumMacOS}+ (Apple silicon): free, local voice dictation, installed in a minute. Windows, iOS and Android in development.`,
    },
  },
}

const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;').replace(/>/g, '&gt;')
const abs = (p) => (site ? site + p : p)
const json = (o) => JSON.stringify(o).replace(/</g, '\\u003c')

function structuredData(page, lang) {
  const url = abs(paths[page][lang])
  const home = abs(paths.home[lang])
  const m = meta[page][lang]
  const app = {
    '@type': 'SoftwareApplication',
    '@id': `${abs('/')}#app`,
    name: 'Murmure',
    applicationCategory: 'UtilitiesApplication',
    operatingSystem: `macOS ${release.minimumMacOS} or later (Apple silicon)`,
    softwareVersion: release.version,
    datePublished: release.date,
    fileSize: `${(release.bytes / 1e6).toFixed(1)} MB`,
    downloadUrl: abs(`/${release.file}`),
    image: abs('/icon.png'),
    description: meta.home[lang].description,
    isAccessibleForFree: true,
    offers: { '@type': 'Offer', price: '0', priceCurrency: 'EUR' },
  }
  const graph = [
    { '@type': 'WebSite', '@id': `${abs('/')}#website`, name: 'Murmure', url: abs('/'), inLanguage: ['fr', 'en'] },
    app,
    {
      '@type': 'WebPage', '@id': `${url}#webpage`, url, name: m.title, description: m.description,
      inLanguage: lang, isPartOf: { '@id': `${abs('/')}#website` }, about: { '@id': `${abs('/')}#app` },
      ...(page === 'download' ? { breadcrumb: { '@id': `${url}#breadcrumb` } } : {}),
    },
  ]
  if (page === 'download') {
    graph.push({
      '@type': 'BreadcrumbList', '@id': `${url}#breadcrumb`,
      itemListElement: [
        { '@type': 'ListItem', position: 1, name: lang === 'fr' ? 'Accueil' : 'Home', item: home },
        { '@type': 'ListItem', position: 2, name: lang === 'fr' ? 'Télécharger' : 'Download', item: url },
      ],
    })
  }
  if (page === 'home') {
    graph.push({
      '@type': 'FAQPage', '@id': `${url}#faq`, inLanguage: lang,
      mainEntity: faq(lang).map(({ q, a }) => ({ '@type': 'Question', name: q, acceptedAnswer: { '@type': 'Answer', text: a } })),
    })
  }
  return { '@context': 'https://schema.org', '@graph': graph }
}

function seoHead(page, lang) {
  const m = meta[page][lang]
  const url = abs(paths[page][lang])
  const other = lang === 'fr' ? 'en' : 'fr'
  const lines = [
    `<title>${esc(m.title)}</title>`,
    `<meta name="description" content="${esc(m.description)}" />`,
    `<meta name="robots" content="index, follow, max-image-preview:large" />`,
  ]
  if (site) {
    lines.push(
      `<link rel="canonical" href="${url}" />`,
      `<link rel="alternate" hreflang="fr" href="${abs(paths[page].fr)}" />`,
      `<link rel="alternate" hreflang="en" href="${abs(paths[page].en)}" />`,
      `<link rel="alternate" hreflang="x-default" href="${abs(paths[page].en)}" />`,
    )
  }
  lines.push(
    `<meta property="og:type" content="website" />`,
    `<meta property="og:site_name" content="Murmure" />`,
    `<meta property="og:locale" content="${lang === 'fr' ? 'fr_FR' : 'en_US'}" />`,
    `<meta property="og:locale:alternate" content="${other === 'fr' ? 'fr_FR' : 'en_US'}" />`,
    `<meta property="og:title" content="${esc(m.title)}" />`,
    `<meta property="og:description" content="${esc(m.description)}" />`,
    `<meta property="og:url" content="${url}" />`,
    `<meta property="og:image" content="${abs(`/og/og-${lang}.jpg`)}" />`,
    `<meta property="og:image:width" content="1200" />`,
    `<meta property="og:image:height" content="630" />`,
    `<meta property="og:image:alt" content="${esc(lang === 'fr' ? 'Murmure, la dictée vocale locale' : 'Murmure, local voice dictation')}" />`,
    `<meta name="twitter:card" content="summary_large_image" />`,
    `<meta name="twitter:title" content="${esc(m.title)}" />`,
    `<meta name="twitter:description" content="${esc(m.description)}" />`,
    `<meta name="twitter:image" content="${abs(`/og/og-${lang}.jpg`)}" />`,
    `<script type="application/ld+json">${json(structuredData(page, lang))}</script>`,
  )
  return lines.map((l) => `    ${l}`).join('\n').trimStart()
}

/** Sends visitors (never crawlers) to their language: saved choice first, then browser language. */
function langRedirect(page, lang) {
  const alt = paths[page][lang === 'fr' ? 'en' : 'fr']
  return `<script>
      ;(function () {
        try {
          if (/bot|crawl|spider|slurp|lighthouse|preview|facebookexternalhit|embedly|whatsapp|telegram|discord/i.test(navigator.userAgent)) return
          var saved = null
          try { saved = localStorage.getItem('murmure-lang') } catch (e) {}
          var langs = navigator.languages && navigator.languages.length ? navigator.languages : [navigator.language || '']
          var fr = langs.some(function (l) { return (l || '').toLowerCase().indexOf('fr') === 0 })
          var want = saved === 'fr' || saved === 'en' ? saved : fr ? 'fr' : 'en'
          if (want !== '${lang}') location.replace('${alt}' + location.hash)
        } catch (e) {}
      })()
    </script>`
}

const templates = {
  home: readFileSync(join(dist, 'index.html'), 'utf8'),
  download: readFileSync(join(dist, 'telecharger', 'index.html'), 'utf8'),
}

for (const page of ['home', 'download']) {
  for (const lang of ['fr', 'en']) {
    const html = templates[page]
      .replace('<html lang="fr">', `<html lang="${lang}">`)
      .replace('<!--seo-->', seoHead(page, lang))
      .replace('<!--lang-redirect-->', langRedirect(page, lang))
      .replace('<div id="root"></div>', `<div id="root">${render(page, lang)}</div>`)
    const out = join(dist, paths[page][lang], 'index.html')
    mkdirSync(dirname(out), { recursive: true })
    writeFileSync(out, html)
    console.log(`✓ ${paths[page][lang]}  (${lang})`)
  }
}

// robots.txt and sitemap.xml
const lastmod = release.date
if (site) {
  const urls = Object.values(paths).flatMap((p) => ['fr', 'en'].map((lang) => `  <url>
    <loc>${site}${p[lang]}</loc>
    <lastmod>${lastmod}</lastmod>
    <xhtml:link rel="alternate" hreflang="fr" href="${site}${p.fr}" />
    <xhtml:link rel="alternate" hreflang="en" href="${site}${p.en}" />
    <xhtml:link rel="alternate" hreflang="x-default" href="${site}${p.en}" />
  </url>`))
  writeFileSync(join(dist, 'sitemap.xml'), `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">
${urls.join('\n')}
</urlset>
`)
  writeFileSync(join(dist, 'robots.txt'), `User-agent: *\nAllow: /\n\nSitemap: ${site}/sitemap.xml\n`)
  console.log('✓ sitemap.xml, robots.txt')
} else {
  writeFileSync(join(dist, 'robots.txt'), 'User-agent: *\nAllow: /\n')
  console.warn('⚠︎ SITE_URL non défini : canonical, hreflang et sitemap.xml ont été omis (voir site.config.json).')
}
rmSync(join(root, 'dist-ssr'), { recursive: true, force: true })
