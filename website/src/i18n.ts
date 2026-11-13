/**
 * Site language, decided by the URL: French at "/" and "/telecharger/",
 * English at "/en/" and "/en/download/". Each page is pre-rendered in both
 * languages; an inline script in <head> sends visitors (not crawlers) to their
 * language on first visit, and the FR / EN switch remembers their choice.
 */
export type Lang = 'fr' | 'en'

export const LANG_KEY = 'murmure-lang'

let current: Lang = 'fr'

/** Called before rendering (pre-render at build time, hydration in the browser). */
export function initLang(lang: Lang) {
  current = lang
}

export const getLang = (): Lang => current
export const isEn = () => current === 'en'

/** Picks the string for the current language. */
export function tr<T>(fr: T, en: T): T {
  return current === 'en' ? en : fr
}

/** Path of the same page in the other language. */
export function counterpartPath(pathname: string, target: Lang): string {
  const base = import.meta.env.BASE_URL
  const rel = pathname.startsWith(base) ? pathname.slice(base.length) : pathname.replace(/^\//, '')
  const isDownload = /^(en\/download|telecharger)(\/|$)/.test(rel)
  if (target === 'en') return base + (isDownload ? 'en/download/' : 'en/')
  return base + (isDownload ? 'telecharger/' : '')
}

/** FR / EN switch: remember the choice and open the same page in that language. */
export function switchLang(target: Lang) {
  try { localStorage.setItem(LANG_KEY, target) } catch { /* storage unavailable */ }
  location.href = counterpartPath(location.pathname, target) + location.hash
}
