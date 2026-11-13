import { ArrowUpRight, Coffee, Heart, ShieldCheck, Sparkles, Wand2 } from 'lucide-react'
import { useEffect, useRef, useState } from 'react'
import { hasKofi, KOFI_URL } from '../config'
import { href } from '../release'
import { Accent, ButtonLink, Container } from './ui'
import { tr } from '../i18n'

const kofiEmbed = `${KOFI_URL.replace(/\/$/, '')}/?hidefeed=true&widget=true&embed=true&preview=true`

/** Full section for the landing page: message on the left, Ko-fi's form on the right. */
export function SupportSection() {
  if (!hasKofi) return null
  const points = [
    { icon: Wand2, title: tr('De nouvelles fonctionnalités', 'New features'), text: tr('Encore plus de précision, de rapidité et de confort au quotidien.', 'Even more accuracy, speed and everyday comfort.') },
    { icon: ShieldCheck, title: tr('Une installation sans avertissement', 'A warning-free install'), text: tr('Une app signée, qui s’installe sans message d’avertissement, et de nouvelles plateformes.', 'A signed app that installs without any warning, and new platforms.') },
    { icon: Sparkles, title: tr('Une app qui reste gratuite', 'An app that stays free'), text: tr('Sans abonnement, sans publicité, sans collecte de données.', 'No subscription, no ads, no data collection.') },
  ]
  return (
    <section id="soutenir" className="scroll-mt-20 border-y border-line bg-surface py-24 sm:py-32">
      <Container className="grid items-start gap-12 lg:grid-cols-[1fr_440px] lg:gap-16">
        <div className="reveal lg:sticky lg:top-28">
          <h2 className="text-[34px] font-semibold leading-[1.08] tracking-[-0.035em] sm:text-[44px]">
            {tr(<>Murmure est <Accent>gratuit</Accent>.</>, <>Murmure is <Accent>free</Accent>.</>)}
          </h2>
          <p className="mt-5 max-w-lg text-[17px] leading-relaxed text-ink-soft">
            {tr(
              'Si Murmure te fait gagner du temps au quotidien, tu peux contribuer à son développement avec un pourboire, du montant de ton choix. Chaque contribution est investie directement dans l’app.',
              'If Murmure saves you time every day, you can support its development with a tip, any amount you like. Every contribution goes straight back into the app.',
            )}
          </p>

          <ul className="mt-9 space-y-5">
            {points.map(({ icon: Icon, title, text }) => (
              <li key={title} className="flex gap-4">
                <span className="inline-flex size-10 shrink-0 items-center justify-center rounded-xl bg-accent/10 text-accent">
                  <Icon className="size-[18px]" strokeWidth={2} />
                </span>
                <span>
                  <span className="block font-semibold tracking-[-0.01em]">{title}</span>
                  <span className="mt-0.5 block text-[14.5px] leading-relaxed text-ink-soft">{text}</span>
                </span>
              </li>
            ))}
          </ul>

          <p className="mt-9 inline-flex items-center gap-2 text-[13.5px] text-ink-mute">
            <Heart className="size-4 fill-accent text-accent" /> {tr('Merci à toutes celles et ceux qui soutiennent le projet.', 'Thank you to everyone who supports the project.')}
          </p>
        </div>

        <KofiEmbed />
      </Container>
    </section>
  )
}

/**
 * Height of Ko-fi's panel at rest (avatar, amount, name, message, button, "Powered by"),
 * measured in a real browser: leaves the same 20 px gap below the form as above it.
 */
const COMPACT_HEIGHT = 582
/** Room for a longer message and Ko-fi's payment step once the visitor starts filling the form. */
const EXPANDED_HEIGHT = 760

/** Ko-fi's official donation panel, framed like the other cards of the site. */
function KofiEmbed() {
  const frame = useRef<HTMLIFrameElement>(null)
  const [expanded, setExpanded] = useState(false)

  // Ko-fi doesn't report its height, but focus moving into the iframe tells us
  // the visitor is filling the form: give it more room.
  useEffect(() => {
    const onBlur = () => {
      window.setTimeout(() => {
        if (document.activeElement === frame.current) setExpanded(true)
      }, 0)
    }
    window.addEventListener('blur', onBlur)
    return () => window.removeEventListener('blur', onBlur)
  }, [])

  return (
    <div className="reveal overflow-hidden rounded-3xl bg-surface ring-1 ring-line shadow-[0_30px_80px_-30px_rgba(120,45,10,.35),0_8px_24px_-12px_rgba(12,11,20,.08)]">
      <div className="flex items-center gap-3 border-b border-line px-6 py-4">
        <span className="flex size-9 items-center justify-center rounded-xl bg-brand text-white shadow-[0_6px_16px_-6px_rgba(226,81,12,.7)]">
          <Coffee className="size-[18px]" strokeWidth={2.2} />
        </span>
        <div>
          <p className="text-[15px] font-semibold tracking-[-0.01em]">{tr('Laisser un pourboire', 'Leave a tip')}</p>
          <p className="text-[12.5px] text-ink-mute">{tr('Paiement unique, par carte ou PayPal.', 'One-time payment, by card or PayPal.')}</p>
        </div>
      </div>
      {/* Ko-fi's panel has its own light grey background: match it and give it room. */}
      <div className="bg-[#f9f9f9] px-3 pt-5 pb-2">
        <iframe
          ref={frame}
          src={kofiEmbed}
          title={tr('Formulaire de pourboire Ko‑fi', 'Ko‑fi tip form')}
          loading="lazy"
          style={{ height: expanded ? EXPANDED_HEIGHT : COMPACT_HEIGHT }}
          className="block w-full border-0 bg-transparent transition-[height] duration-500 ease-out"
        />
      </div>
      <div className="flex flex-wrap items-center justify-between gap-2 border-t border-line px-6 py-3 text-[12px] text-ink-mute">
        <span className="inline-flex items-center gap-1.5"><ShieldCheck className="size-3.5" /> {tr('Paiement sécurisé par Ko‑fi', 'Secure payment by Ko‑fi')}</span>
        <a href={KOFI_URL} target="_blank" rel="noopener noreferrer" className="inline-flex items-center gap-1 font-medium text-ink-soft hover:text-accent">
          {tr('Ouvrir sur Ko‑fi', 'Open on Ko‑fi')} <ArrowUpRight className="size-3.5" />
        </a>
      </div>
    </div>
  )
}

/** Compact card for the download page. */
export function SupportCard() {
  if (!hasKofi) return null
  return (
    <section className="pb-24 sm:pb-28">
      <Container>
        <div className="reveal relative flex flex-col items-start gap-6 overflow-hidden rounded-3xl bg-surface p-7 ring-1 ring-line sm:flex-row sm:items-center sm:p-9">
          <div aria-hidden="true" className="pointer-events-none absolute -right-16 -top-24 size-72 rounded-full bg-[radial-gradient(closest-side,rgba(249,115,22,.16),transparent)]" />
          <span className="relative flex size-12 shrink-0 items-center justify-center rounded-2xl bg-brand text-white shadow-[0_10px_26px_-10px_rgba(226,81,12,.7)]">
            <Coffee className="size-6" strokeWidth={2} />
          </span>
          <div className="relative flex-1">
            <h2 className="text-[19px] font-semibold tracking-[-0.02em]">{tr('Murmure te fait gagner du temps ?', 'Does Murmure save you time?')}</h2>
            <p className="mt-1 max-w-xl text-[14.5px] leading-relaxed text-ink-soft">
              {tr('L’app est gratuite et le restera. Si elle t’est utile, un pourboire aide à financer son développement.', 'The app is free and will stay free. If it’s useful to you, a tip helps fund its development.')}
            </p>
          </div>
          <ButtonLink href={href('#soutenir')} variant="secondary" className="relative">
            {tr('Laisser un pourboire', 'Leave a tip')}
          </ButtonLink>
        </div>
      </Container>
    </section>
  )
}

/** Small nav link. */
export function SupportLink({ className = '' }: { className?: string }) {
  if (!hasKofi) return null
  return (
    <a href={href('#soutenir')} className={className}>
      <Heart className="size-3.5 fill-accent text-accent" /> {tr('Pourboire', 'Tip')}
    </a>
  )
}
