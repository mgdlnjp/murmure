import { StrictMode } from 'react'
import { renderToStaticMarkup, renderToString } from 'react-dom/server'
import type { Lang } from './i18n'
import { initLang } from './i18n'
import { Download } from './pages/Download'
import { getFaqs, Home } from './pages/Home'

export type Page = 'home' | 'download'

/** Renders a page to HTML at build time, so crawlers and visitors get the full content immediately. */
export function render(page: Page, lang: Lang): string {
  initLang(lang)
  return renderToString(<StrictMode>{page === 'home' ? <Home /> : <Download />}</StrictMode>)
}

/** FAQ as plain text, for the FAQPage structured data (same content as the visible FAQ). */
export function faq(lang: Lang): { q: string; a: string }[] {
  initLang(lang)
  return getFaqs().map(({ q, a }) => ({
    q,
    a: typeof a === 'string' ? a : renderToStaticMarkup(<>{a}</>).replace(/<[^>]+>/g, ''),
  }))
}
