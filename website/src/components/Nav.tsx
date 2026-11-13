import { Download, Menu, X } from 'lucide-react'
import { useEffect, useState } from 'react'
import { href } from '../release'
import { Wordmark } from './Logo'
import { SupportLink } from './Support'
import { ButtonLink, Container } from './ui'
import { getLang, switchLang, tr } from '../i18n'

const getLinks = () => [
  { label: tr('Fonctionnalités', 'Features'), to: '#fonctionnalites' },
  { label: tr('L’essentiel', 'Essentials'), to: '#essentiel' },
  { label: tr('Confidentialité', 'Privacy'), to: '#confidentialite' },
  { label: 'FAQ', to: '#faq' },
]

export function Nav({ page }: { page: 'home' | 'download' }) {
  const [scrolled, setScrolled] = useState(false)
  const [open, setOpen] = useState(false)

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 8)
    onScroll()
    window.addEventListener('scroll', onScroll, { passive: true })
    return () => window.removeEventListener('scroll', onScroll)
  }, [])

  const linkTo = (hash: string) => (page === 'home' ? hash : href(hash))

  return (
    <header
      className={`fixed inset-x-0 top-0 z-50 transition-all duration-300 ${
        scrolled || open ? 'bg-canvas/80 shadow-[0_1px_0_var(--color-line)] backdrop-blur-xl' : ''
      }`}
    >
      <Container className="flex h-16 items-center justify-between">
        <a href={href()} aria-label={tr('Murmure, accueil', 'Murmure, home')}><Wordmark /></a>

        <nav className="hidden items-center gap-1 md:flex" aria-label={tr('Navigation principale', 'Main navigation')}>
          {getLinks().map((l) => (
            <a key={l.to} href={linkTo(l.to)}
               className="rounded-lg px-3 py-2 text-sm text-ink-soft transition-colors hover:bg-ink/[.04] hover:text-ink">
              {l.label}
            </a>
          ))}
        </nav>

        <div className="flex items-center gap-2">
          <LangSwitch className="hidden md:inline-flex" />
          <SupportLink className="hidden items-center gap-1.5 rounded-lg px-3 py-2 text-sm text-ink-soft transition-colors hover:bg-ink/[.04] hover:text-ink lg:inline-flex" />
          {page === 'home' && (
            <ButtonLink href={href('telecharger/')} className="hidden sm:inline-flex">
              <Download className="size-4" strokeWidth={2.2} /> {tr('Télécharger', 'Download')}
            </ButtonLink>
          )}
          <button type="button"
            className="inline-flex size-10 items-center justify-center rounded-lg text-ink-soft hover:bg-ink/[.05] md:hidden"
            onClick={() => setOpen((v) => !v)}
            aria-expanded={open}
            aria-label={open ? tr('Fermer le menu', 'Close menu') : tr('Ouvrir le menu', 'Open menu')}
          >
            {open ? <X className="size-5" /> : <Menu className="size-5" />}
          </button>
        </div>
      </Container>

      {open && (
        <Container className="pb-5 md:hidden">
          <nav className="flex flex-col gap-1" aria-label={tr('Navigation mobile', 'Mobile navigation')}>
            {getLinks().map((l) => (
              <a key={l.to} href={linkTo(l.to)} onClick={() => setOpen(false)}
                 className="rounded-lg px-3 py-3 text-[15px] text-ink-soft hover:bg-ink/[.04] hover:text-ink">
                {l.label}
              </a>
            ))}
            <SupportLink className="flex items-center gap-2 rounded-lg px-3 py-3 text-[15px] text-ink-soft hover:bg-ink/[.04] hover:text-ink" />
            <div className="flex items-center justify-between px-3 py-2 text-[15px] text-ink-soft">
              {tr('Langue', 'Language')}
              <LangSwitch />
            </div>
            <ButtonLink href={href('telecharger/')} className="mt-2">
              <Download className="size-4" strokeWidth={2.2} /> {tr('Télécharger', 'Download')}
            </ButtonLink>
          </nav>
        </Container>
      )}
    </header>
  )
}

/** FR / EN switch: the current language is highlighted, the other one switches. */
function LangSwitch({ className = 'inline-flex' }: { className?: string }) {
  return (
    <div className={`${className} items-center rounded-lg p-0.5 text-[12px] font-semibold ring-1 ring-line`} role="group" aria-label={tr('Langue du site', 'Site language')}>
      {(['fr', 'en'] as const).map((l) => (
        <button type="button"
          key={l}
          onClick={() => l !== getLang() && switchLang(l)}
          aria-pressed={l === getLang()}
          className={`rounded-md px-2 py-1 uppercase transition-colors ${
            l === getLang() ? 'bg-ink text-canvas' : 'text-ink-mute hover:text-ink'
          }`}
        >
          {l}
        </button>
      ))}
    </div>
  )
}
