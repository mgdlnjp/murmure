import { StrictMode } from 'react'
import { hydrateRoot } from 'react-dom/client'
import { initLang } from './i18n'
import { Download } from './pages/Download'
import './styles.css'

// The page is pre-rendered (see scripts/prerender.mjs): React takes over the existing HTML.
initLang(document.documentElement.lang === 'en' ? 'en' : 'fr')
hydrateRoot(document.getElementById('root')!, <StrictMode><Download /></StrictMode>)
