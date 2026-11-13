import { href, release } from '../release'
import { hasKofi } from '../config'
import { Wordmark } from './Logo'
import { Container } from './ui'
import { tr } from '../i18n'

export function Footer() {
  return (
    <footer className="border-t border-line bg-canvas">
      <Container className="flex flex-col gap-8 py-12 sm:flex-row sm:items-start sm:justify-between">
        <div className="max-w-xs">
          <Wordmark />
          <p className="mt-3 text-sm leading-relaxed text-ink-mute">
            {tr('La dictée vocale qui va à l’essentiel. Locale, gratuite, sans compte.', 'Voice dictation, down to the essentials. Local, free, no account.')}
          </p>
        </div>
        <div className="grid grid-cols-2 gap-x-14 gap-y-2 text-sm">
          <p className="mb-1 font-semibold">{tr('Produit', 'Product')}</p>
          <p className="mb-1 font-semibold">{tr('Aide', 'Help')}</p>
          <a className="text-ink-soft hover:text-ink" href={href('#fonctionnalites')}>{tr('Fonctionnalités', 'Features')}</a>
          <a className="text-ink-soft hover:text-ink" href={href('telecharger/#installation')}>Installation</a>
          <a className="text-ink-soft hover:text-ink" href={href('#essentiel')}>{tr('L’essentiel', 'Essentials')}</a>
          <a className="text-ink-soft hover:text-ink" href={href('#faq')}>{tr('Questions fréquentes', 'FAQ')}</a>
          <a className="text-ink-soft hover:text-ink" href={href('telecharger/')}>{tr('Télécharger', 'Download')}</a>
          <a className="text-ink-soft hover:text-ink" href={href('#confidentialite')}>{tr('Confidentialité', 'Privacy')}</a>
          {hasKofi && (
            <a className="text-ink-soft hover:text-ink" href={href('#soutenir')}>{tr('Laisser un pourboire', 'Leave a tip')}</a>
          )}
        </div>
      </Container>
      <Container className="flex flex-col gap-2 border-t border-line py-6 text-xs text-ink-mute sm:flex-row sm:justify-between">
        <p>© {new Date().getFullYear()} Murmure · Version {release.version}</p>
        <p>{tr('Disponible sur macOS · Windows, iOS et Android en préparation', 'Available on macOS · Windows, iOS and Android in development')}</p>
      </Container>
    </footer>
  )
}
