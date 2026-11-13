import {
  ArrowRight, AudioLines, Check, Clock3, Cloud, Cpu, Download, History, Keyboard, Languages, Laptop, Lock,
  Minus, MousePointerClick, Plus, Search, ShieldCheck, WifiOff, Zap,
} from 'lucide-react'
import type { ReactNode } from 'react'
import { useState } from 'react'
import { Footer } from '../components/Footer'
import { HeroDemo } from '../components/HeroDemo'
import { LogoMark } from '../components/Logo'
import { Nav } from '../components/Nav'
import { SupportSection } from '../components/Support'
import { Accent, ButtonLink, Container, Keycap, SectionTitle, useReveal } from '../components/ui'
import { tr } from '../i18n'
import { href, release, sizeLabel } from '../release'

export function Home() {
  useReveal()
  return (
    <>
      <Nav page="home" />
      <main>
        <Hero />
        <Pillars />
        <Features />
        <Essentials />
        <Steps />
        <Privacy />
        <Models />
        <SupportSection />
        <Faq />
        <FinalCta />
      </main>
      <Footer />
    </>
  )
}

const spaceKey = () => tr('Espace', 'Space')

/* ------------------------------------------------------------------ Hero */

function Hero() {
  return (
    <section className="relative overflow-hidden pt-32 pb-20 sm:pt-40">
      <div aria-hidden="true" className="pointer-events-none absolute inset-0">
        <div className="absolute left-1/2 top-[-18rem] h-[42rem] w-[70rem] -translate-x-1/2 rounded-full bg-[radial-gradient(closest-side,rgba(249,115,22,.20),rgba(226,81,12,.08)_55%,transparent)]" />
        <div className="absolute right-[-10rem] top-[20rem] h-[26rem] w-[26rem] rounded-full bg-[radial-gradient(closest-side,rgba(251,191,36,.12),transparent)]" />
        <div className="absolute inset-0 bg-[linear-gradient(to_right,var(--color-grid)_1px,transparent_1px),linear-gradient(to_bottom,var(--color-grid)_1px,transparent_1px)] bg-[size:64px_64px] [mask-image:radial-gradient(ellipse_at_top,black_30%,transparent_70%)]" />
      </div>

      <Container className="relative">
        <div className="mx-auto max-w-3xl text-center">
          <a
            href={href('telecharger/')}
            className="mb-7 inline-flex items-center gap-2 rounded-full bg-surface/80 py-1 pl-1 pr-3 text-[13px] text-ink-soft ring-1 ring-line backdrop-blur transition hover:ring-ink/20"
          >
            <span className="rounded-full bg-brand px-2 py-0.5 text-[11px] font-semibold text-white">v{release.version}</span>
            {tr('Disponible sur macOS', 'Available on macOS')}
            <span className="hidden sm:inline">{tr(' · bientôt sur Windows, iOS et Android', ' · coming soon to Windows, iOS and Android')}</span>
            <ArrowRight className="size-3.5" />
          </a>

          <h1 className="text-[44px] font-semibold leading-[1.02] tracking-[-0.045em] sm:text-[72px]">
            {tr(<>Tu parles.<br /><Accent>Murmure</Accent> écrit.</>, <>You speak.<br /><Accent>Murmure</Accent> writes.</>)}
          </h1>

          <p className="mx-auto mt-6 max-w-xl text-[17px] leading-relaxed text-ink-soft sm:text-[19px]">
            {tr(
              <>La dictée vocale la plus simple qui soit. Maintiens <Keycap>⌥</Keycap> <Keycap>{spaceKey()}</Keycap>, parle, et ton texte s’écrit là où se trouve ton curseur. Rien à configurer.</>,
              <>The simplest voice dictation there is. Hold <Keycap>⌥</Keycap> <Keycap>{spaceKey()}</Keycap>, speak, and your words appear right where your cursor is. Nothing to set up.</>,
            )}
          </p>

          <div className="mt-9 flex flex-col items-center justify-center gap-3 sm:flex-row">
            <ButtonLink href={href('telecharger/')} size="lg">
              <Download className="size-[18px]" strokeWidth={2.2} /> {tr('Télécharger Murmure', 'Download Murmure')}
            </ButtonLink>
            <ButtonLink href="#essentiel" variant="secondary" size="lg">
              {tr('Pourquoi Murmure', 'Why Murmure')}
            </ButtonLink>
          </div>
          <p className="mt-4 text-[13px] text-ink-mute">
            {tr('Gratuit · Sans compte · 100 % local', 'Free · No account · 100% local')}
          </p>
        </div>

        <div className="reveal mt-16 sm:mt-20">
          <HeroDemo />
        </div>
      </Container>
    </section>
  )
}

/* --------------------------------------------------------------- Pillars */

function Pillars() {
  const items = [
    { icon: Lock, title: tr('100 % local', '100% local'), text: tr('La transcription se fait sur ton appareil. Aucun compte, aucun abonnement.', 'Transcription happens on your device. No account, no subscription.') },
    { icon: Zap, title: tr('Instantané', 'Instant'), text: tr('Le micro est toujours prêt : la dictée démarre dès l’appui, sans couper ta première syllabe.', 'The mic is always ready: dictation starts the moment you press, without cutting your first word.') },
    { icon: MousePointerClick, title: tr('Partout', 'Everywhere'), text: tr('Mail, messagerie, navigateur, éditeur de code… le texte arrive à la place du curseur.', 'Mail, chat, browser, code editor… your text lands right at the cursor.') },
  ]
  return (
    <section className="border-y border-line bg-surface">
      <Container className="grid divide-y divide-line sm:grid-cols-3 sm:divide-x sm:divide-y-0">
        {items.map(({ icon: Icon, title, text }) => (
          <div key={title} className="reveal flex gap-4 px-2 py-8 sm:px-8 sm:first:pl-0 sm:last:pr-0">
            <Icon className="mt-0.5 size-5 shrink-0 text-accent" strokeWidth={2} />
            <div>
              <h3 className="font-semibold tracking-[-0.01em]">{title}</h3>
              <p className="mt-1 text-[14.5px] leading-relaxed text-ink-soft">{text}</p>
            </div>
          </div>
        ))}
      </Container>
    </section>
  )
}

/* -------------------------------------------------------------- Features */

function Card({ className = '', children }: { className?: string; children: ReactNode }) {
  return (
    <div className={`reveal group relative overflow-hidden rounded-3xl p-7 ring-1 shadow-[0_1px_2px_rgba(12,11,20,.04)] transition-shadow duration-300 hover:shadow-[0_18px_50px_-22px_rgba(120,45,10,.28)] ${className || 'bg-surface ring-line'}`}>
      {children}
    </div>
  )
}

function CardTitle({ icon: Icon, title, text }: { icon: typeof Lock; title: string; text: string }) {
  return (
    <>
      <span className="mb-5 inline-flex size-10 items-center justify-center rounded-xl bg-accent/10 text-accent">
        <Icon className="size-5" strokeWidth={2} />
      </span>
      <h3 className="text-[19px] font-semibold tracking-[-0.02em]">{title}</h3>
      <p className="mt-2 max-w-md text-[14.5px] leading-relaxed text-ink-soft">{text}</p>
    </>
  )
}

function Features() {
  const apps = tr(
    ['Mail', 'Notes', 'Navigateur', 'Messagerie', 'Éditeur de code', 'Documents', 'Tableur', 'Terminal'],
    ['Mail', 'Notes', 'Browser', 'Chat', 'Code editor', 'Documents', 'Spreadsheets', 'Terminal'],
  )
  return (
    <section id="fonctionnalites" className="scroll-mt-20 py-24 sm:py-32">
      <Container>
        <SectionTitle
          eyebrow={tr('Fonctionnalités', 'Features')}
          title={tr(<>Pensé pour disparaître <Accent>derrière tes mots</Accent>.</>, <>Designed to disappear <Accent>behind your words</Accent>.</>)}
          intro={tr(
            'Murmure se fait oublier dans la barre des menus. Pas de fenêtre à ouvrir, pas de texte à recopier : il est là quand tu en as besoin.',
            'Murmure stays quietly in your menu bar. No window to open, no text to copy over: it’s there when you need it.',
          )}
        />

        <div className="grid gap-4 md:grid-cols-6">
          <Card className="bg-surface ring-line md:col-span-4">
            <CardTitle icon={MousePointerClick} title={tr('Écris dans n’importe quelle app', 'Write in any app')}
              text={tr(
                'Le texte est collé directement à l’endroit où clignote ton curseur. Ton presse-papiers est restauré juste après : rien n’est perdu.',
                'Text is pasted right where your cursor blinks. Your clipboard is restored right after: nothing gets lost.',
              )} />
            <div className="mt-7 flex flex-wrap gap-2">
              {apps.map((a, i) => (
                <span key={a}
                  className="rounded-full bg-canvas px-3 py-1.5 text-[13px] text-ink-soft ring-1 ring-line transition-colors group-hover:text-ink"
                  style={{ transitionDelay: `${i * 30}ms` }}>
                  {a}
                </span>
              ))}
            </div>
          </Card>

          <Card className="bg-night text-white ring-white/10 md:col-span-2">
            <div aria-hidden="true" className="absolute -right-16 -top-16 size-56 rounded-full bg-accent/25 blur-3xl" />
            <span className="relative mb-5 inline-flex size-10 items-center justify-center rounded-xl bg-white/10">
              <WifiOff className="size-5" strokeWidth={2} />
            </span>
            <h3 className="relative text-[19px] font-semibold tracking-[-0.02em]">{tr('Fonctionne hors ligne', 'Works offline')}</h3>
            <p className="relative mt-2 text-[14.5px] leading-relaxed text-white/65">
              {tr(
                'Whisper tourne directement sur ton appareil. Une fois le modèle téléchargé, plus besoin d’Internet.',
                'Whisper runs right on your device. Once the model is downloaded, no internet needed.',
              )}
            </p>
          </Card>

          <Card className="bg-surface ring-line md:col-span-2">
            <CardTitle icon={Zap} title={tr('Zéro décalage', 'Zero lag')}
              text={tr(
                'Le micro reste prêt et garde la demi-seconde qui précède l’appui. Tu peux parler en même temps que tu appuies.',
                'The mic stays ready and keeps the half-second before you press. You can start talking as you press.',
              )} />
            <div className="mt-6" aria-hidden="true">
              <div className="flex h-2 overflow-hidden rounded-full bg-canvas ring-1 ring-line">
                <div className="w-[22%] bg-accent/35" />
                <div className="flex-1 bg-brand" />
              </div>
              <div className="mt-2 flex justify-between text-[11px] text-ink-mute">
                <span>{tr('0,5 s gardées', '0.5 s kept')}</span><span>{tr('appui', 'press')}</span><span>{tr('ta phrase', 'your sentence')}</span>
              </div>
            </div>
          </Card>

          <Card className="bg-surface ring-line md:col-span-2">
            <CardTitle icon={Keyboard} title={tr('Maintiens ou appuie', 'Hold or tap')}
              text={tr(
                'Maintiens pour parler, ou appuie une fois pour commencer et une fois pour finir. Échap annule.',
                'Hold to talk, or tap once to start and once to finish. Esc cancels.',
              )} />
            <div className="mt-6 flex flex-wrap items-center gap-2 text-[12px] text-ink-mute">
              <Keycap>⌥</Keycap><Keycap>{spaceKey()}</Keycap>
              <span>{tr('ou', 'or')}</span>
              <Keycap>{tr('⌥ droite', 'Right ⌥')}</Keycap>
              <span>{tr('ou', 'or')}</span>
              <Keycap>fn</Keycap>
            </div>
          </Card>

          <Card className="bg-surface ring-line md:col-span-2">
            <CardTitle icon={History} title={tr('Historique complet', 'Full history')}
              text={tr(
                'Retrouve, copie ou supprime chaque dictée. Recherche instantanée, transcription brute à côté du texte final.',
                'Find, copy or delete any dictation. Instant search, with the raw transcript next to the final text.',
              )} />
            <div className="mt-6 space-y-2" aria-hidden="true">
              <div className="flex items-center gap-2 rounded-lg bg-canvas px-3 py-2 text-[12px] text-ink-mute ring-1 ring-line">
                <Search className="size-3.5" /> {tr('Rechercher dans tes dictées', 'Search your dictations')}
              </div>
              {tr(['Tu peux me renvoyer le fichier…', 'Bonjour Claire, la réunion…'], ['Could you resend the file…', 'Hi Claire, the meeting…']).map((t) => (
                <div key={t} className="truncate rounded-lg px-3 py-1.5 text-[12.5px] text-ink-soft">{t}</div>
              ))}
            </div>
          </Card>

          <Card className="bg-surface ring-line md:col-span-3">
            <CardTitle icon={Cpu} title={tr('Précis dès la première phrase', 'Accurate from the first sentence')}
              text={tr(
                'Murmure s’appuie sur Whisper, l’un des meilleurs modèles de reconnaissance vocale. Ponctuation et majuscules sont ajoutées automatiquement.',
                'Murmure is built on Whisper, one of the best speech recognition models. Punctuation and capitals are added automatically.',
              )} />
          </Card>
          <Card className="bg-surface ring-line md:col-span-3">
            <CardTitle icon={Languages} title={tr('Dans ta langue', 'In your language')}
              text={tr(
                'Tu parles français ? C’est écrit en français. Tu passes à l’anglais ? C’est écrit en anglais, sans traduction. Et une centaine d’autres langues au choix.',
                'Speaking English? It’s written in English. Switching to French? It’s written in French, never translated. And about a hundred other languages to choose from.',
              )} />
          </Card>
        </div>
      </Container>
    </section>
  )
}

/* ------------------------------------------------------------ Essentials */

function Essentials() {
  const does = tr(
    [
      'Transcrit ta voix avec précision, sur ton ordinateur',
      'Ajoute la ponctuation et les majuscules tout seul',
      'Écrit le texte directement là où se trouve ton curseur',
      'Démarre à l’instant où tu appuies sur le raccourci',
    ],
    [
      'Transcribes your voice accurately, on your computer',
      'Adds punctuation and capitals on its own',
      'Types the text right where your cursor is',
      'Starts the instant you press the shortcut',
    ],
  )
  const never = tr(
    [
      'Créer un compte ou te connecter',
      'Choisir un mode avant de parler',
      'Configurer une IA ou une clé API',
      'Payer un abonnement',
      'Copier-coller le texte toi-même',
    ],
    [
      'Create an account or sign in',
      'Pick a mode before speaking',
      'Set up an AI or an API key',
      'Pay for a subscription',
      'Copy and paste the text yourself',
    ],
  )
  return (
    <section id="essentiel" className="scroll-mt-20 border-y border-line bg-surface py-24 sm:py-32">
      <Container>
        <SectionTitle
          eyebrow={tr('L’essentiel', 'The essentials')}
          title={tr(<>Moins de réglages. <Accent>Plus de mots.</Accent></>, <>Fewer settings. <Accent>More words.</Accent></>)}
          intro={tr(
            'Murmure fait une seule chose, et la fait bien : transformer ta voix en texte. Tu l’installes, tu choisis ta langue une fois, et tu dictes. Le reste disparaît.',
            'Murmure does one thing, and does it well: turning your voice into text. Install it, pick your language once, and dictate. Everything else fades away.',
          )}
        />

        <div className="reveal grid gap-4 md:grid-cols-2">
          <div className="rounded-3xl bg-canvas p-7 ring-1 ring-line sm:p-9">
            <p className="mb-6 flex items-center gap-2 text-[15px] font-semibold tracking-[-0.01em]">
              <span className="flex size-8 items-center justify-center rounded-lg bg-brand text-white"><Check className="size-4" strokeWidth={3} /></span>
              {tr('Ce que fait Murmure', 'What Murmure does')}
            </p>
            <ul className="space-y-4">
              {does.map((d) => (
                <li key={d} className="flex gap-3 text-[15px] leading-relaxed">
                  <Check className="mt-1 size-4 shrink-0 text-accent" strokeWidth={2.6} /> {d}
                </li>
              ))}
            </ul>
          </div>

          <div className="rounded-3xl bg-surface p-7 ring-1 ring-line sm:p-9">
            <p className="mb-6 flex items-center gap-2 text-[15px] font-semibold tracking-[-0.01em]">
              <span className="flex size-8 items-center justify-center rounded-lg bg-ink/[.06] text-ink-soft"><Minus className="size-4" strokeWidth={3} /></span>
              {tr('Ce que tu n’auras jamais à faire', 'What you’ll never have to do')}
            </p>
            <ul className="space-y-4">
              {never.map((n) => (
                <li key={n} className="flex gap-3 text-[15px] leading-relaxed text-ink-soft">
                  <Minus className="mt-1 size-4 shrink-0 text-ink-mute" strokeWidth={2.6} />
                  <span className="decoration-ink/25 decoration-1 line-through">{n}</span>
                </li>
              ))}
            </ul>
          </div>
        </div>

        <p className="reveal mt-8 text-center text-[14px] text-ink-mute">
          {tr('Un raccourci. Ta voix. Ton texte. ', 'One shortcut. Your voice. Your text. ')}
          <span className="text-ink-soft">{tr('C’est tout.', 'That’s it.')}</span>
        </p>
      </Container>
    </section>
  )
}

/* ----------------------------------------------------------------- Steps */

function Steps() {
  const steps = [
    {
      n: '01', title: tr('Installe Murmure', 'Install Murmure'),
      text: tr(
        'Glisse l’app dans Applications, autorise le micro et l’accessibilité, puis télécharge le modèle vocal, une seule fois.',
        'Drag the app to Applications, allow microphone and accessibility access, then download the voice model, just once.',
      ),
    },
    {
      n: '02', title: tr('Place ton curseur et parle', 'Place your cursor and speak'),
      text: tr(
        'Dans n’importe quel champ de texte, maintiens ⌥ Espace et parle naturellement. Une petite barre t’indique que Murmure écoute.',
        'In any text field, hold ⌥ Space and speak naturally. A small bar shows you Murmure is listening.',
      ),
    },
    {
      n: '03', title: tr('Relâche, c’est écrit', 'Release, it’s written'),
      text: tr(
        'Le texte apparaît en quelques secondes, ponctué, à l’endroit de ton curseur. Échap annule à tout moment.',
        'Your text appears within seconds, punctuated, right at your cursor. Esc cancels at any time.',
      ),
    },
  ]
  return (
    <section id="comment" className="scroll-mt-20 py-24 sm:py-32">
      <Container>
        <SectionTitle eyebrow={tr('Comment ça marche', 'How it works')}
          title={tr(<>Trois gestes, <Accent>pas plus</Accent>.</>, <>Three steps, <Accent>that’s all</Accent>.</>)} />
        <ol className="grid gap-4 md:grid-cols-3">
          {steps.map((s) => (
            <li key={s.n} className="reveal relative rounded-3xl bg-surface p-7 ring-1 ring-line">
              <span className="font-display text-[44px] italic leading-none text-gradient">{s.n}</span>
              <h3 className="mt-5 text-[18px] font-semibold tracking-[-0.02em]">{s.title}</h3>
              <p className="mt-2 text-[14.5px] leading-relaxed text-ink-soft">{s.text}</p>
            </li>
          ))}
        </ol>
      </Container>
    </section>
  )
}

/* --------------------------------------------------------------- Privacy */

function Privacy() {
  const flow = [
    { icon: AudioLines, label: tr('Ta voix', 'Your voice'), sub: tr('Micro', 'Microphone') },
    { icon: Laptop, label: 'Whisper', sub: tr('Sur ton ordinateur', 'On your computer') },
    { icon: MousePointerClick, label: tr('Ton texte', 'Your text'), sub: tr('Collé dans l’app active', 'Pasted into the active app') },
  ]
  const points = [
    {
      icon: Lock, title: tr('Transcription sur l’appareil', 'On-device transcription'),
      text: tr('L’audio est transcrit par Whisper sur ton appareil. Il n’est jamais envoyé à un serveur.', 'Audio is transcribed by Whisper on your device. It is never sent to a server.'),
    },
    {
      icon: History, title: tr('Historique local', 'Local history'),
      text: tr('Tes dictées sont stockées uniquement sur ton ordinateur, et tu peux tout effacer en un clic.', 'Your dictations are stored only on your computer, and you can erase everything in one click.'),
    },
    {
      icon: ShieldCheck, title: tr('Aucun compte, aucun suivi', 'No account, no tracking'),
      text: tr('Pas d’inscription, pas de statistiques d’usage envoyées. Murmure ne sait rien de toi.', 'No sign-up, no usage analytics sent. Murmure knows nothing about you.'),
    },
    {
      icon: Cloud, title: tr('Hors ligne après installation', 'Offline after setup'),
      text: tr('Murmure ne se connecte que pour télécharger le modèle vocal. Ensuite, il fonctionne sans Internet.', 'Murmure only goes online to download the voice model. After that, it works without internet.'),
    },
  ]
  return (
    <section id="confidentialite" className="relative scroll-mt-20 overflow-hidden bg-night py-24 text-white sm:py-32">
      <div aria-hidden="true" className="pointer-events-none absolute inset-0">
        <div className="absolute left-1/2 top-0 h-[30rem] w-[60rem] -translate-x-1/2 rounded-full bg-[radial-gradient(closest-side,rgba(249,115,22,.28),transparent)]" />
        <div className="grain absolute inset-0 opacity-[.06] mix-blend-overlay" />
      </div>
      <Container className="relative">
        <SectionTitle dark eyebrow={tr('Confidentialité', 'Privacy')}
          title={tr(<>Ta voix <Accent>reste chez toi</Accent>.</>, <>Your voice <Accent>stays with you</Accent>.</>)}
          intro={tr(
            'Ta voix est transcrite sur ton ordinateur, et nulle part ailleurs. Aucun serveur, aucun compte, aucune IA en ligne entre toi et ton texte.',
            'Your voice is transcribed on your computer, and nowhere else. No server, no account, no online AI between you and your text.',
          )} />

        <div className="reveal mb-14 grid gap-3 sm:grid-cols-3">
          {flow.map(({ icon: Icon, label, sub }, i) => (
            <div key={label} className="relative flex items-center gap-3 rounded-2xl bg-white/[.05] p-4 ring-1 ring-white/10 sm:flex-col sm:items-start">
              <span className="inline-flex size-10 items-center justify-center rounded-xl bg-white/10">
                <Icon className="size-5" strokeWidth={2} />
              </span>
              <span>
                <span className="block text-[15px] font-semibold">{label}</span>
                <span className="block text-[12.5px] text-white/55">{sub}</span>
              </span>
              {i < flow.length - 1 && (
                <span className="absolute -right-[11px] top-1/2 z-10 hidden size-5 -translate-y-1/2 items-center justify-center rounded-full bg-night ring-1 ring-white/15 sm:flex">
                  <ArrowRight className="size-3 text-white/60" />
                </span>
              )}
            </div>
          ))}
        </div>

        <div className="grid gap-x-10 gap-y-8 sm:grid-cols-2">
          {points.map(({ icon: Icon, title, text }) => (
            <div key={title} className="reveal flex gap-4">
              <Icon className="mt-0.5 size-5 shrink-0 text-accent" strokeWidth={2} />
              <div>
                <h3 className="font-semibold">{title}</h3>
                <p className="mt-1 text-[14.5px] leading-relaxed text-white/60">{text}</p>
              </div>
            </div>
          ))}
        </div>
      </Container>
    </section>
  )
}

/* ---------------------------------------------------------------- Models */

function Dots({ n }: { n: number }) {
  return (
    <span className="inline-flex gap-1" role="img" aria-label={tr(`${n} sur 5`, `${n} out of 5`)}>
      {Array.from({ length: 5 }, (_, i) => (
        <span key={i} className={`h-1.5 w-4 rounded-full ${i < n ? 'bg-brand' : 'bg-line'}`} />
      ))}
    </span>
  )
}

function Models() {
  const rows = [
    { name: 'Base', size: tr('≈ 140 Mo', '≈ 140 MB'), note: tr('Ultra rapide, précision correcte', 'Ultra fast, decent accuracy'), speed: 5, accuracy: 2 },
    { name: 'Small', size: tr('≈ 480 Mo', '≈ 480 MB'), note: tr('Bon compromis pour les configurations modestes', 'A good balance for modest hardware'), speed: 4, accuracy: 3 },
    { name: tr('Large v3 Turbo (compressé)', 'Large v3 Turbo (compressed)'), size: tr('≈ 630 Mo', '≈ 630 MB'), note: tr('Très précis, rapide', 'Very accurate, fast'), speed: 4, accuracy: 4, recommended: true },
    { name: 'Large v3 Turbo', size: tr('≈ 1,6 Go', '≈ 1.6 GB'), note: tr('Précision maximale', 'Maximum accuracy'), speed: 3, accuracy: 5 },
  ]
  return (
    <section className="py-24 sm:py-32">
      <Container>
        <SectionTitle eyebrow={tr('Modèles vocaux', 'Voice models')}
          title={tr(<>La précision <Accent>que tu choisis</Accent>.</>, <>The accuracy <Accent>you choose</Accent>.</>)}
          intro={tr(
            'Tous les modèles tournent en local et reconnaissent une centaine de langues. Tu peux en changer à tout moment.',
            'Every model runs locally and recognizes about a hundred languages. You can switch at any time.',
          )} />
        <div className="reveal overflow-hidden rounded-3xl bg-surface ring-1 ring-line">
          <div className="hidden grid-cols-[1.6fr_.7fr_.8fr_.8fr] gap-4 border-b border-line px-7 py-3 text-[11px] font-semibold uppercase tracking-[0.14em] text-ink-mute md:grid">
            <span>{tr('Modèle', 'Model')}</span><span>{tr('Taille', 'Size')}</span><span>{tr('Vitesse', 'Speed')}</span><span>{tr('Précision', 'Accuracy')}</span>
          </div>
          {rows.map((r) => (
            <div key={r.name} className={`grid gap-3 border-b border-line px-7 py-5 last:border-b-0 md:grid-cols-[1.6fr_.7fr_.8fr_.8fr] md:items-center md:gap-4 ${r.recommended ? 'bg-accent/[.04]' : ''}`}>
              <div>
                <p className="flex flex-wrap items-center gap-2 font-semibold tracking-[-0.01em]">
                  {r.name}
                  {r.recommended && <span className="rounded-full bg-brand px-2 py-0.5 text-[10.5px] font-semibold text-white">{tr('Recommandé', 'Recommended')}</span>}
                </p>
                <p className="mt-0.5 text-[13.5px] text-ink-soft">{r.note}</p>
              </div>
              <p className="text-[14px] tabular-nums text-ink-soft"><span className="text-ink-mute md:hidden">{tr('Taille : ', 'Size: ')}</span>{r.size}</p>
              <p className="flex items-center gap-3 md:block"><span className="w-16 text-[12px] text-ink-mute md:hidden">{tr('Vitesse', 'Speed')}</span><Dots n={r.speed} /></p>
              <p className="flex items-center gap-3 md:block"><span className="w-16 text-[12px] text-ink-mute md:hidden">{tr('Précision', 'Accuracy')}</span><Dots n={r.accuracy} /></p>
            </div>
          ))}
        </div>
      </Container>
    </section>
  )
}

/* ------------------------------------------------------------------- FAQ */

const installLink = (label: string) => (
  <a className="font-medium text-accent underline-offset-2 hover:underline" href={href('telecharger/#installation')}>{label}</a>
)

export const getFaqs = (): { q: string; a: ReactNode }[] => tr(
  [
    { q: 'Murmure est-il gratuit ?', a: 'Oui. Murmure est gratuit, sans compte, sans abonnement et sans publicité. Si l’app t’est utile, tu peux laisser un pourboire, mais rien ne t’y oblige.' },
    { q: 'Faut-il une connexion Internet ?', a: 'Seulement pour télécharger le modèle vocal la première fois. Ensuite, la dictée fonctionne entièrement hors ligne.' },
    { q: 'Sur quels appareils fonctionne Murmure ?', a: `Murmure est disponible sur Mac avec puce Apple (M1 ou plus récent) et macOS ${release.minimumMacOS} ou plus récent. Les versions Windows, iOS et Android sont en cours de développement.` },
    { q: 'Quelles langues sont reconnues ?', a: 'Par défaut, Murmure reconnaît automatiquement le français et l’anglais : chaque dictée est écrite dans la langue où tu parles, sans jamais être traduite. Whisper reconnaît aussi une centaine d’autres langues, à choisir dans les réglages.' },
    { q: 'Pourquoi n’y a-t-il pas de modes ni d’IA de réécriture ?', a: 'Par choix. Chaque option ajoute une décision avant de parler. Murmure écrit exactement ce que tu dis, ponctuation comprise, pour rester instantané, fiable et entièrement local.' },
    { q: 'Pourquoi mon Mac affiche un avertissement à l’ouverture ?', a: <>Murmure n’est pas encore notarisé par Apple : macOS demande donc une confirmation la première fois. La marche à suivre prend dix secondes et elle est détaillée sur la {installLink('page de téléchargement')}.</> },
    { q: 'Quelles autorisations Murmure demande-t-il ?', a: 'Le micro, pour entendre ta voix, et l’accessibilité, pour écrire le texte dans l’app active. Tout se règle depuis Réglages › Pour bien démarrer.' },
    { q: 'Comment mettre à jour ou désinstaller Murmure ?', a: 'Pour mettre à jour, télécharge la nouvelle version et remplace l’app dans Applications : tes réglages sont conservés. Pour désinstaller, mets l’app à la corbeille, puis supprime le dossier ~/Library/Application Support/Murmure si tu veux aussi effacer tes données.' },
  ],
  [
    { q: 'Is Murmure free?', a: 'Yes. Murmure is free, with no account, no subscription and no ads. If you find it useful, you can leave a tip, but there’s no obligation.' },
    { q: 'Do I need an internet connection?', a: 'Only to download the voice model the first time. After that, dictation works entirely offline.' },
    { q: 'Which devices does Murmure run on?', a: `Murmure is available on Macs with Apple silicon (M1 or later) running macOS ${release.minimumMacOS} or later. Windows, iOS and Android versions are in development.` },
    { q: 'Which languages are supported?', a: 'By default, Murmure automatically recognizes English and French: each dictation is written in the language you speak, never translated. Whisper also recognizes about a hundred other languages, selectable in the settings.' },
    { q: 'Why are there no modes or AI rewriting?', a: 'By design. Every option adds a decision before you speak. Murmure writes exactly what you say, punctuation included, so it stays instant, reliable and fully local.' },
    { q: 'Why does my Mac show a warning when opening it?', a: <>Murmure isn’t notarized by Apple yet, so macOS asks for confirmation the first time. It takes ten seconds, and the steps are on the {installLink('download page')}.</> },
    { q: 'Which permissions does Murmure need?', a: 'The microphone, to hear your voice, and Accessibility, to type the text into the active app. Both are granted from Settings › Getting started in the app.' },
    { q: 'How do I update or uninstall Murmure?', a: 'To update, download the new version and replace the app in Applications: your settings are kept. To uninstall, move the app to the Trash, then delete ~/Library/Application Support/Murmure if you also want to erase your data.' },
  ],
)

function Faq() {
  const [open, setOpen] = useState<number | null>(0)
  const faqs = getFaqs()
  return (
    <section id="faq" className="scroll-mt-20 py-24 sm:py-32">
      <Container className="grid gap-4 lg:grid-cols-[1fr_1.6fr] lg:gap-12">
        <SectionTitle eyebrow="FAQ" title={tr(<>Questions <Accent>fréquentes</Accent>.</>, <>Frequently asked <Accent>questions</Accent>.</>)} />
        <div className="reveal divide-y divide-line border-y border-line">
          {faqs.map((f, i) => {
            const isOpen = open === i
            return (
              <div key={f.q}>
                <button type="button"
                  className="flex w-full items-center justify-between gap-6 py-5 text-left text-[16px] font-medium tracking-[-0.01em] transition-colors hover:text-accent"
                  id={`faq-q-${i}`}
                  aria-expanded={isOpen}
                  aria-controls={`faq-${i}`}
                  onClick={() => setOpen(isOpen ? null : i)}
                >
                  {f.q}
                  <Plus className={`size-4 shrink-0 transition-transform duration-300 ${isOpen ? 'rotate-45 text-accent' : 'text-ink-mute'}`} />
                </button>
                <div id={`faq-${i}`} role="region" aria-labelledby={`faq-q-${i}`}
                  className={`grid transition-all duration-300 ease-out ${isOpen ? 'grid-rows-[1fr] opacity-100' : 'grid-rows-[0fr] opacity-0'}`}>
                  <div className="overflow-hidden">
                    <p className="pb-5 pr-8 text-[15px] leading-relaxed text-ink-soft">{f.a}</p>
                  </div>
                </div>
              </div>
            )
          })}
        </div>
      </Container>
    </section>
  )
}

/* -------------------------------------------------------------- Final CTA */

function FinalCta() {
  return (
    <section className="py-24 sm:py-32">
      <Container>
        <div className="reveal relative overflow-hidden rounded-[32px] bg-night px-6 py-16 text-center text-white sm:px-16 sm:py-24">
          <div aria-hidden="true" className="pointer-events-none absolute inset-0">
            <div className="absolute left-1/2 top-1/2 h-[36rem] w-[36rem] -translate-x-1/2 -translate-y-1/2 rounded-full bg-[radial-gradient(closest-side,rgba(249,115,22,.45),rgba(226,81,12,.15)_60%,transparent)]" />
            <div className="grain absolute inset-0 opacity-[.07] mix-blend-overlay" />
          </div>
          <div className="relative">
            <LogoMark size={72} className="mx-auto animate-float drop-shadow-[0_18px_40px_rgba(226,81,12,.6)]" />
            <h2 className="mx-auto mt-8 max-w-2xl text-[34px] font-semibold leading-[1.08] tracking-[-0.035em] sm:text-[52px]">
              {tr(<>Arrête de taper. <Accent>Commence à parler.</Accent></>, <>Stop typing. <Accent>Start talking.</Accent></>)}
            </h2>
            <p className="mx-auto mt-5 max-w-md text-[16px] leading-relaxed text-white/60">
              {tr('Installe Murmure en une minute. Ta première dictée suit juste après.', 'Install Murmure in a minute. Your first dictation comes right after.')}
            </p>
            <div className="mt-9 flex flex-col items-center justify-center gap-3 sm:flex-row">
              <ButtonLink href={href('telecharger/')} size="lg">
                <Download className="size-[18px]" strokeWidth={2.2} /> {tr('Télécharger Murmure', 'Download Murmure')}
              </ButtonLink>
              <span className="inline-flex items-center gap-2 text-[13px] text-white/50">
                <Clock3 className="size-3.5" /> v{release.version} · {sizeLabel()}
              </span>
            </div>
          </div>
        </div>
      </Container>
    </section>
  )
}
