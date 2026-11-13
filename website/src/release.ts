import { isEn } from './i18n'
import release from './release.json'

export { release }

/**
 * Link inside the site, in the current language. Page paths are written with the
 * French names ("telecharger/", "#faq", "") and mapped to "/en/…" in English;
 * anything else (images, the DMG) is a plain asset path.
 */
export function href(path = '') {
  const base = import.meta.env.BASE_URL
  if (path.startsWith('telecharger/')) return base + (isEn() ? 'en/download/' : 'telecharger/') + path.slice('telecharger/'.length)
  if (path === '' || path.startsWith('#')) return base + (isEn() ? 'en/' : '') + path
  return base + path
}

export const downloadURL = `${import.meta.env.BASE_URL}${release.file}`
export const fileName = release.file.split('/').pop() ?? 'Murmure.dmg'

const locale = () => (isEn() ? 'en-US' : 'fr-FR')

export const sizeLabel = () =>
  `${(release.bytes / 1e6).toLocaleString(locale(), { maximumFractionDigits: 1 })} ${isEn() ? 'MB' : 'Mo'}`

export const dateLabel = () =>
  new Date(`${release.date}T12:00:00Z`).toLocaleDateString(locale(), { day: 'numeric', month: 'long', year: 'numeric' })
