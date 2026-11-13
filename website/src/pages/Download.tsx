import {
  AppWindow, ArrowDown, Check, Clock3, Download as DownloadIcon, FolderOpen, Keyboard, Laptop, Mic,
  Monitor, ShieldCheck, Smartphone, TabletSmartphone, Waves,
} from 'lucide-react'
import type { LucideIcon } from 'lucide-react'
import { useEffect, useState } from 'react'
import { CopyButton } from '../components/CopyButton'
import { Footer } from '../components/Footer'
import { LogoMark } from '../components/Logo'
import { Nav } from '../components/Nav'
import { SupportCard } from '../components/Support'
import { Accent, ButtonLink, Container, Eyebrow, Keycap, useReveal } from '../components/ui'
import { tr } from '../i18n'
import { dateLabel, downloadURL, fileName, href, release, sizeLabel } from '../release'

type Platform = 'macos' | 'windows' | 'ios' | 'android'

/** Best guess of the visitor's platform, to highlight the matching card. */
function detectPlatform(): Platform | null {
  const ua = navigator.userAgent
  if (/iPhone|iPad|iPod/.test(ua) || (/Macintosh/.test(ua) && navigator.maxTouchPoints > 1)) return 'ios'
  if (/Android/.test(ua)) return 'android'
  if (/Windows/.test(ua)) return 'windows'
  if (/Macintosh|Mac OS X/.test(ua)) return 'macos'
  return null
}

export function Download() {
  useReveal()
  const [platform, setPlatform] = useState<Platform | null>(null)
  useEffect(() => setPlatform(detectPlatform()), [])

  return (
    <>
      <Nav page="download" />
      <main>
        <Hero platform={platform} />
        <Install />
        <FirstDictation />
        <ReleaseNotes />
        <SupportCard />
      </main>
      <Footer />
    </>
  )
}

/* ------------------------------------------------------------------ Hero */

const getUpcoming = (): { id: Platform; name: string; device: string; icon: LucideIcon; text: string }[] => [
  {
    id: 'windows', name: 'Windows', device: 'PC', icon: Monitor,
    text: tr('La version Windows est en cours de développement, avec la même promesse : un raccourci, ta voix, ton texte.',
      'The Windows version is in development, with the same promise: one shortcut, your voice, your text.'),
  },
  {
    id: 'ios', name: 'iOS', device: tr('iPhone et iPad', 'iPhone and iPad'), icon: Smartphone,
    text: tr('Murmure arrive sur iPhone et iPad. Cette version est en cours de développement.', 'Murmure is coming to iPhone and iPad. This version is in development.'),
  },
  {
    id: 'android', name: 'Android', device: tr('Téléphones et tablettes', 'Phones and tablets'), icon: TabletSmartphone,
    text: tr('Murmure arrive sur Android. Cette version est en cours de développement.', 'Murmure is coming to Android. This version is in development.'),
  },
]

function YourDevice() {
  return (
    <span className="absolute -top-2.5 left-6 rounded-full bg-ink px-2 py-0.5 text-[10.5px] font-semibold text-canvas">
      {tr('Ton appareil', 'Your device')}
    </span>
  )
}

function Hero({ platform }: { platform: Platform | null }) {
  const verify = `shasum -a 256 ~/Downloads/${fileName}`
  return (
    <section className="relative overflow-hidden pt-28 pb-16 sm:pt-32">
      <div aria-hidden="true" className="pointer-events-none absolute inset-0">
        <div className="absolute left-1/2 top-[-14rem] h-[38rem] w-[60rem] -translate-x-1/2 rounded-full bg-[radial-gradient(closest-side,rgba(249,115,22,.22),rgba(226,81,12,.07)_55%,transparent)]" />
      </div>
      <Container className="relative">
        <nav aria-label={tr('Fil d’Ariane', 'Breadcrumb')} className="mb-10 text-center text-[13px] text-ink-mute">
          <ol className="inline-flex items-center gap-2">
            <li><a href={href()} className="hover:text-ink">{tr('Accueil', 'Home')}</a></li>
            <li aria-hidden="true">›</li>
            <li aria-current="page" className="text-ink-soft">{tr('Télécharger', 'Download')}</li>
          </ol>
        </nav>
        <div className="mx-auto max-w-2xl text-center">
          <img
            src={href('icon-256.png')}
            alt={tr('Icône de l’app de dictée Murmure', 'Murmure dictation app icon')}
            width={128}
            height={128}
            fetchPriority="high"
            className="mx-auto size-24 animate-float drop-shadow-[0_24px_40px_rgba(226,81,12,.35)] sm:size-28"
          />
          <h1 className="mt-8 text-[40px] font-semibold leading-[1.05] tracking-[-0.04em] sm:text-[60px]">
            {tr('Télécharger', 'Download')} <Accent>Murmure</Accent>
          </h1>
          <p className="mt-4 text-[17px] text-ink-soft">
            {tr('Choisis ton appareil. Murmure est disponible sur macOS, et arrive bientôt partout ailleurs.', 'Pick your device. Murmure is available on macOS, and coming soon everywhere else.')}
          </p>
        </div>

        {/* Platforms */}
        <div className="mt-14 grid gap-4 md:grid-cols-2 lg:grid-cols-4">
          {/* macOS: available */}
          <div className={`reveal relative flex flex-col rounded-3xl bg-surface p-6 ring-1 shadow-[0_24px_60px_-30px_rgba(120,45,10,.35)] ${
            platform === 'macos' ? 'ring-accent/50' : 'ring-line'}`}>
            {platform === 'macos' && <YourDevice />}
            <div className="flex items-center gap-3">
              <span className="flex size-12 items-center justify-center rounded-2xl bg-brand text-white shadow-[0_10px_24px_-10px_rgba(226,81,12,.7)]">
                <Laptop className="size-6" strokeWidth={2} />
              </span>
              <div>
                <h2 className="text-[22px] font-semibold tracking-[-0.02em]">macOS</h2>
                <p className="text-[13px] text-ink-mute">{tr('Mac avec puce Apple', 'Mac with Apple silicon')}</p>
              </div>
            </div>
            <span className="mt-5 inline-flex w-fit items-center gap-1.5 rounded-full bg-emerald-50 dark:bg-emerald-500/15 dark:text-emerald-300 px-2.5 py-1 text-[12px] font-semibold text-emerald-700 ring-1 ring-emerald-200 dark:ring-emerald-500/30">
              <Check className="size-3.5" strokeWidth={3} /> {tr('Disponible', 'Available')}
            </span>
            <ul className="mt-5 space-y-2 text-[13.5px] text-ink-soft">
              <li className="flex gap-2.5"><Check className="mt-0.5 size-4 shrink-0 text-accent" strokeWidth={2.6} /> macOS {release.minimumMacOS} {tr('ou plus récent', 'or later')}</li>
              <li className="flex gap-2.5"><Check className="mt-0.5 size-4 shrink-0 text-accent" strokeWidth={2.6} /> {tr('Puce Apple M1 ou plus', 'Apple M1 chip or later')}</li>
              <li className="flex gap-2.5"><Check className="mt-0.5 size-4 shrink-0 text-accent" strokeWidth={2.6} /> {sizeLabel()} + {tr('modèle vocal', 'voice model')}</li>
            </ul>
            <div className="mt-auto flex flex-col gap-3 pt-7">
              <ButtonLink href={downloadURL} download={fileName} className="w-full">
                <DownloadIcon className="size-[18px]" strokeWidth={2.2} /> {tr('Télécharger', 'Download')}
              </ButtonLink>
              <a href="#installation" className="inline-flex items-center justify-center gap-1 text-[13.5px] text-ink-soft hover:text-ink">
                {tr('Guide d’installation', 'Installation guide')} <ArrowDown className="size-3.5" />
              </a>
            </div>
            <p className="mt-3 text-center text-[12px] text-ink-mute">Version {release.version} · {dateLabel()}</p>
          </div>

          {/* Coming soon */}
            {getUpcoming().map(({ id, name, device, icon: Icon, text }) => (
              <div key={id} className={`reveal relative rounded-3xl bg-surface/70 p-6 ring-1 ${platform === id ? 'ring-accent/50' : 'ring-line'}`}>
                {platform === id && <YourDevice />}
                <div className="flex items-center gap-3">
                  <span className="flex size-10 items-center justify-center rounded-xl bg-accent/10 text-accent">
                    <Icon className="size-5" strokeWidth={2} />
                  </span>
                  <div>
                    <h2 className="text-[17px] font-semibold tracking-[-0.01em]">{name}</h2>
                    <p className="text-[12.5px] text-ink-mute">{device}</p>
                  </div>
                </div>
                <span className="mt-4 inline-flex items-center gap-1.5 rounded-full bg-amber-50 dark:bg-amber-500/15 dark:text-amber-300 px-2.5 py-1 text-[12px] font-semibold text-amber-700 ring-1 ring-amber-200 dark:ring-amber-500/30">
                  <Clock3 className="size-3.5" strokeWidth={2.4} /> {tr('En cours de développement', 'In development')}
                </span>
                <p className="mt-3 text-[13.5px] leading-relaxed text-ink-soft">{text}</p>
              </div>
            ))}
        </div>

        {/* File details (macOS) */}
        <div className="reveal mx-auto mt-10 max-w-2xl rounded-3xl bg-surface p-2 ring-1 ring-line">
          <p className="px-4 pt-3 pb-2 text-[12px] font-semibold uppercase tracking-[0.12em] text-ink-mute">{tr('Détails du fichier macOS', 'macOS file details')}</p>
          <dl className="grid grid-cols-2 gap-px overflow-hidden rounded-2xl bg-line sm:grid-cols-[1.5fr_1fr_1fr_1fr]">
            {[
              [tr('Fichier', 'File'), fileName],
              [tr('Taille', 'Size'), sizeLabel()],
              ['Version', release.version],
              ['Format', tr('Image disque', 'Disk image')],
            ].map(([k, v]) => (
              <div key={k} className="bg-surface px-4 py-3">
                <dt className="text-[11px] font-semibold uppercase tracking-[0.12em] text-ink-mute">{k}</dt>
                <dd className="mt-1 break-all text-[14px] font-medium">{v}</dd>
              </div>
            ))}
          </dl>
          <div className="mt-2 rounded-2xl bg-canvas p-4">
            <div className="flex items-center justify-between gap-2">
              <p className="flex items-center gap-1.5 text-[11px] font-semibold uppercase tracking-[0.12em] text-ink-mute">
                <ShieldCheck className="size-3.5 text-accent" /> {tr('Empreinte SHA-256', 'SHA-256 checksum')}
              </p>
              <CopyButton value={release.sha256} label={tr('Copier l’empreinte', 'Copy checksum')} />
            </div>
            <p className="break-all font-mono text-[12.5px] leading-relaxed text-ink-soft">{release.sha256}</p>
            <p className="mt-3 text-[12.5px] text-ink-mute">{tr('Pour vérifier le fichier téléchargé, colle cette commande dans le Terminal et compare le résultat :', 'To verify the downloaded file, paste this command into Terminal and compare the result:')}</p>
            <div className="mt-2 flex items-center gap-2 rounded-xl bg-night py-1.5 pl-4 pr-1.5">
              <code className="min-w-0 flex-1 overflow-x-auto whitespace-nowrap font-mono text-[12.5px] text-white/85">{verify}</code>
              <CopyButton value={verify} label={tr('Copier la commande', 'Copy command')} dark />
            </div>
          </div>
        </div>
      </Container>
    </section>
  )
}

/* --------------------------------------------------------------- Install */

function Install() {
  return (
    <section id="installation" className="scroll-mt-20 border-y border-line bg-surface py-24 sm:py-28">
      <Container>
        <div className="reveal mb-12 max-w-2xl">
          <Eyebrow>{tr('Installation sur macOS', 'Installing on macOS')}</Eyebrow>
          <h2 className="text-[34px] font-semibold leading-[1.08] tracking-[-0.035em] sm:text-[44px]">
            {tr(<>Prêt en <Accent>une minute</Accent>.</>, <>Ready in <Accent>one minute</Accent>.</>)}
          </h2>
        </div>

        <ol className="grid gap-4 lg:grid-cols-2">
          <Step n={1} icon={FolderOpen} title={tr('Ouvre le fichier et installe l’app', 'Open the file and install the app')}>
            <p>{tr(
              <>Double-clique sur <b className="font-semibold text-ink">{fileName}</b> dans tes Téléchargements, puis glisse <b className="font-semibold text-ink">Murmure</b> sur le dossier <b className="font-semibold text-ink">Applications</b>.</>,
              <>Double-click <b className="font-semibold text-ink">{fileName}</b> in your Downloads, then drag <b className="font-semibold text-ink">Murmure</b> onto the <b className="font-semibold text-ink">Applications</b> folder.</>,
            )}</p>
            <div className="mt-5 flex items-center justify-center gap-5 rounded-2xl bg-canvas py-6 ring-1 ring-line" aria-hidden="true">
              <LogoMark size={52} />
              <span className="flex items-center gap-1 text-accent">
                <span className="h-px w-10 bg-gradient-to-r from-transparent to-accent" />
                <span className="text-lg">→</span>
              </span>
              <span className="flex size-[52px] items-center justify-center rounded-xl bg-sky-100 text-sky-600 ring-1 ring-sky-200">
                <AppWindow className="size-6" />
              </span>
            </div>
          </Step>

          <Step n={2} icon={ShieldCheck} title={tr('Autorise la première ouverture', 'Allow the first launch')}>
            <p>
              {tr(
                'Murmure n’est pas encore notarisé par Apple. Au premier lancement, macOS affiche donc un message indiquant qu’il n’a pas pu vérifier l’app. C’est normal, et ça n’arrive qu’une fois :',
                'Murmure isn’t notarized by Apple yet. On first launch, macOS shows a message saying it couldn’t verify the app. That’s expected, and it only happens once:',
              )}
            </p>
            <ol className="mt-4 space-y-2.5">
              {tr([
                <>Clique sur <b className="font-semibold text-ink">Terminé</b> (ou OK) pour fermer le message.</>,
                <>Ouvre <b className="font-semibold text-ink">Réglages Système › Confidentialité et sécurité</b>.</>,
                <>Descends jusqu’à la ligne sur Murmure et clique sur <b className="font-semibold text-ink">Ouvrir quand même</b>, puis confirme.</>,
              ], [
                <>Click <b className="font-semibold text-ink">Done</b> (or OK) to close the message.</>,
                <>Open <b className="font-semibold text-ink">System Settings › Privacy & Security</b>.</>,
                <>Scroll to the line about Murmure, click <b className="font-semibold text-ink">Open Anyway</b>, then confirm.</>,
              ]).map((item, i) => (
                <li key={i} className="flex gap-3">
                  <span className="mt-0.5 flex size-5 shrink-0 items-center justify-center rounded-full bg-accent/10 text-[11px] font-semibold text-accent">{i + 1}</span>
                  <span>{item}</span>
                </li>
              ))}
            </ol>
            <p className="mt-4 rounded-xl bg-canvas p-3 text-[13px] ring-1 ring-line">
              {tr(
                <>Sur macOS 14 Sonoma, tu peux aussi faire un clic droit sur Murmure dans Applications, puis choisir <b className="font-semibold text-ink">Ouvrir</b>.</>,
                <>On macOS 14 Sonoma, you can also right-click Murmure in Applications and choose <b className="font-semibold text-ink">Open</b>.</>,
              )}
            </p>
          </Step>

          <Step n={3} icon={Mic} title={tr('Donne les deux autorisations', 'Grant the two permissions')}>
            {tr(<>
              <p>Murmure s’installe dans la barre des menus et ouvre ses réglages. Dans <b className="font-semibold text-ink">Pour bien démarrer</b> :</p>
              <ul className="mt-4 space-y-3">
                <li className="flex gap-3"><Mic className="mt-0.5 size-4 shrink-0 text-accent" /><span><b className="font-semibold text-ink">Micro</b> : clique sur Autoriser, pour que Murmure entende ta voix.</span></li>
                <li className="flex gap-3"><Keyboard className="mt-0.5 size-4 shrink-0 text-accent" /><span><b className="font-semibold text-ink">Accessibilité</b> : active Murmure dans la liste, pour qu’il colle le texte à ta place.</span></li>
              </ul>
            </>, <>
              <p>Murmure settles into the menu bar and opens its settings. In <b className="font-semibold text-ink">Getting started</b>:</p>
              <ul className="mt-4 space-y-3">
                <li className="flex gap-3"><Mic className="mt-0.5 size-4 shrink-0 text-accent" /><span><b className="font-semibold text-ink">Microphone</b>: click Allow, so Murmure can hear you.</span></li>
                <li className="flex gap-3"><Keyboard className="mt-0.5 size-4 shrink-0 text-accent" /><span><b className="font-semibold text-ink">Accessibility</b>: enable Murmure in the list, so it can type the text for you.</span></li>
              </ul>
            </>)}
          </Step>

          <Step n={4} icon={Waves} title={tr('Choisis ton modèle vocal', 'Choose your voice model')}>
            {tr(<>
              <p>Dans <b className="font-semibold text-ink">Modèle vocal</b>, télécharge <b className="font-semibold text-ink">Large v3 Turbo (compressé)</b>, recommandé. Il pèse environ 630 Mo et ne se télécharge qu’une fois.</p>
              <p className="mt-3">La toute première préparation du modèle peut prendre une à trois minutes : macOS l’optimise pour ta puce. Ensuite, il démarre en quelques secondes.</p>
            </>, <>
              <p>In <b className="font-semibold text-ink">Voice model</b>, download <b className="font-semibold text-ink">Large v3 Turbo (compressed)</b>, the recommended one. It’s about 630 MB and only downloads once.</p>
              <p className="mt-3">The very first preparation of the model can take one to three minutes while macOS optimizes it for your chip. After that, it starts in seconds.</p>
            </>)}
          </Step>
        </ol>
      </Container>
    </section>
  )
}

function Step({ n, icon: Icon, title, children }: { n: number; icon: typeof Mic; title: string; children: React.ReactNode }) {
  return (
    <li className="reveal rounded-3xl bg-canvas/60 p-7 ring-1 ring-line">
      <div className="mb-4 flex items-center gap-3">
        <span className="flex size-10 items-center justify-center rounded-xl bg-brand text-white shadow-[0_8px_20px_-8px_rgba(226,81,12,.7)]">
          <Icon className="size-5" strokeWidth={2} />
        </span>
        <span className="text-[12px] font-semibold uppercase tracking-[0.14em] text-ink-mute">{tr('Étape', 'Step')} {n}</span>
      </div>
      <h3 className="text-[19px] font-semibold tracking-[-0.02em]">{title}</h3>
      <div className="mt-2 text-[14.5px] leading-relaxed text-ink-soft">{children}</div>
    </li>
  )
}

/* -------------------------------------------------------- First dictation */

function FirstDictation() {
  return (
    <section className="py-24 sm:py-28">
      <Container>
        <div className="reveal relative overflow-hidden rounded-[32px] bg-night p-8 text-white sm:p-14">
          <div aria-hidden="true" className="pointer-events-none absolute -right-20 -top-20 size-[28rem] rounded-full bg-[radial-gradient(closest-side,rgba(249,115,22,.4),transparent)]" />
          <div className="relative grid items-center gap-10 md:grid-cols-[1.2fr_1fr]">
            <div>
              <Eyebrow dark>{tr('Ta première dictée', 'Your first dictation')}</Eyebrow>
              <h2 className="text-[30px] font-semibold leading-[1.1] tracking-[-0.03em] sm:text-[40px]">
                {tr(<>Place ton curseur, <Accent>puis parle</Accent>.</>, <>Place your cursor, <Accent>then speak</Accent>.</>)}
              </h2>
              <p className="mt-4 max-w-md text-[15.5px] leading-relaxed text-white/60">
                {tr('Ouvre Notes ou n’importe quel champ de texte. Maintiens le raccourci, dis une phrase, relâche : elle s’écrit toute seule.', 'Open Notes or any text field. Hold the shortcut, say a sentence, release: it writes itself.')}
              </p>
            </div>
            <div className="flex flex-col items-start gap-4 rounded-2xl bg-white/[.06] p-6 ring-1 ring-white/10">
              <div className="flex items-center gap-2"><Keycap dark>⌥</Keycap><Keycap dark>{tr('Espace', 'Space')}</Keycap><span className="ml-1 text-[13.5px] text-white/70">{tr('maintenir pour parler', 'hold to talk')}</span></div>
              <div className="flex items-center gap-2"><Keycap dark>{tr('Échap', 'Esc')}</Keycap><span className="ml-1 text-[13.5px] text-white/70">{tr('annuler', 'cancel')}</span></div>
              <p className="text-[13px] leading-relaxed text-white/50">
                {tr('Tu peux aussi appuyer une fois pour commencer et une fois pour finir, ou choisir un autre raccourci dans les réglages.', 'You can also tap once to start and once to finish, or pick another shortcut in the settings.')}
              </p>
            </div>
          </div>
        </div>
      </Container>
    </section>
  )
}

/* --------------------------------------------------------- Release notes */

function ReleaseNotes() {
  const notes = tr([
    'Dictée dans n’importe quelle app, écrite directement à la place du curseur',
    'Transcription locale avec Whisper, ponctuation et majuscules automatiques',
    'Français et anglais reconnus automatiquement, sans traduction, et une centaine d’autres langues au choix',
    'Micro toujours prêt : la dictée démarre dès l’appui, sans couper ta première syllabe',
    'Choix du micro et normalisation automatique du volume',
    'Historique consultable et effaçable, stocké uniquement sur ton ordinateur',
  ], [
    'Dictation in any app, typed right where your cursor is',
    'Local transcription with Whisper, automatic punctuation and capitals',
    'English and French recognized automatically, never translated, plus about a hundred other languages',
    'Always-ready mic: dictation starts the moment you press, without cutting your first word',
    'Microphone selection and automatic volume normalization',
    'Searchable, erasable history, stored only on your computer',
  ])
  return (
    <section className="border-t border-line bg-surface py-24 sm:py-28">
      <Container className="grid gap-10 lg:grid-cols-[1fr_1.6fr]">
        <div className="reveal">
          <Eyebrow>{tr('Nouveautés', 'What’s new')}</Eyebrow>
          <h2 className="text-[30px] font-semibold leading-[1.1] tracking-[-0.03em] sm:text-[38px]">Version {release.version}</h2>
          <p className="mt-3 text-[14.5px] text-ink-mute">{tr('Première version publique', 'First public release')} · {dateLabel()}</p>
        </div>
        <div className="reveal">
          <ul className="space-y-3.5">
            {notes.map((n) => (
              <li key={n} className="flex gap-3 text-[15px] leading-relaxed text-ink-soft">
                <span className="mt-[9px] size-1.5 shrink-0 rounded-full bg-brand" /> {n}
              </li>
            ))}
          </ul>
          <p className="mt-8 rounded-2xl bg-canvas p-4 text-[13.5px] leading-relaxed text-ink-soft ring-1 ring-line">
            {tr('Murmure ne se met pas encore à jour tout seul. Pour une nouvelle version, reviens sur cette page et remplace l’app dans Applications : tes réglages et ton historique sont conservés.', 'Murmure doesn’t update itself yet. For a new version, come back to this page and replace the app in Applications: your settings and history are kept.')}
          </p>
        </div>
      </Container>
    </section>
  )
}
