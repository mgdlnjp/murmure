/**
 * Lien de ta page Ko-fi (ex. "https://ko-fi.com/tonpseudo").
 * Vide = les blocs « Soutenir » sont masqués partout sur le site.
 * Peut aussi être fourni au build : VITE_KOFI_URL=https://ko-fi.com/... npm run build
 */
const KOFI_URL_DEFAULT = 'https://ko-fi.com/mgdlnjp'

export const KOFI_URL: string = (import.meta.env.VITE_KOFI_URL as string | undefined)?.trim() || KOFI_URL_DEFAULT
export const hasKofi = /^https:\/\/ko-fi\.com\/[\w-]+\/?$/i.test(KOFI_URL)
