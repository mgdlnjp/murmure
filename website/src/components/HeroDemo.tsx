import { Check, X } from 'lucide-react'
import { useCallback, useEffect, useRef, useState } from 'react'
import { getScenes } from '../examples'
import { tr } from '../i18n'
import { Keycap } from './ui'

type Phase = 'idle' | 'press' | 'listening' | 'processing' | 'typing' | 'done'

const BARS = 26
const reduceMotion = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches

/**
 * A faithful replay of a Murmure dictation in different apps: shortcut →
 * listening bar → transcription → text typed at the cursor.
 */
export function HeroDemo() {
  const scenes = getScenes()
  const [index, setIndex] = useState(0)
  const [phase, setPhase] = useState<Phase>('idle')
  const [heard, setHeard] = useState('')
  const [typed, setTyped] = useState('')
  const [seconds, setSeconds] = useState(0)
  const [visible, setVisible] = useState(true)
  const timers = useRef<number[]>([])
  const root = useRef<HTMLDivElement>(null)
  const scene = scenes[index]

  const clear = () => { timers.current.forEach(clearTimeout); timers.current = [] }
  const at = (ms: number, fn: () => void) => { timers.current.push(window.setTimeout(fn, ms)) }

  const play = useCallback((i: number) => {
    clear()
    const s = scenes[i]
    setIndex(i)
    setHeard(''); setTyped(''); setSeconds(0)

    if (reduceMotion()) { setHeard(s.spoken); setTyped(s.written); setPhase('done'); return }

    setPhase('idle')
    let t = 700
    at(t, () => setPhase('press')); t += 450
    at(t, () => setPhase('listening'))
    const words = s.spoken.split(' ')
    words.forEach((_, k) => at(t + 140 + k * 175, () => setHeard(words.slice(0, k + 1).join(' '))))
    const listenMs = 400 + words.length * 175
    for (let k = 1; k <= Math.ceil(listenMs / 1000); k++) at(t + k * 1000, () => setSeconds(k))
    t += listenMs
    at(t, () => setPhase('processing')); t += 650
    at(t, () => setPhase('typing'))
    const chars = [...s.written]
    const step = Math.max(9, Math.min(22, 1300 / chars.length))
    chars.forEach((_, k) => at(t + k * step, () => setTyped(chars.slice(0, k + 1).join(''))))
    t += chars.length * step + 150
    at(t, () => setPhase('done'))
    at(t + 2600, () => play((i + 1) % scenes.length))
  }, [])

  // Pause the loop while off-screen.
  useEffect(() => {
    const io = new IntersectionObserver(([e]) => setVisible(e.isIntersecting), { threshold: 0.15 })
    if (root.current) io.observe(root.current)
    return () => io.disconnect()
  }, [])
  useEffect(() => {
    if (visible) play(index)
    else clear()
    return clear
  }, [visible])

  // ⌥ Space on the page replays the demo, like in the app.
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (e.altKey && e.code === 'Space') { e.preventDefault(); play(index) }
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [index, play])

  const listening = phase === 'listening'
  const hudVisible = phase === 'listening' || phase === 'processing'

  return (
    <div ref={root} className="relative mx-auto w-full max-w-4xl">
      {/* App picker */}
      <div className="mb-5 flex flex-wrap items-center justify-center gap-1.5" role="tablist" aria-label={tr('Apps de la démo', 'Demo apps')}>
        {scenes.map((s, i) => {
          const Icon = s.icon
          const active = i === index
          return (
            <button type="button"
              key={s.id}
              role="tab"
              aria-selected={active}
              onClick={() => play(i)}
              className={`inline-flex items-center gap-1.5 rounded-full px-3.5 py-1.5 text-[13px] font-medium transition-all ${
                active ? 'bg-ink text-canvas shadow-lg shadow-ink/15' : 'bg-surface/70 text-ink-soft ring-1 ring-line hover:text-ink'
              }`}
            >
              <Icon className="size-3.5" strokeWidth={2.2} /> {s.app}
            </button>
          )
        })}
      </div>

      {/* Window */}
      <div className="relative overflow-hidden rounded-[18px] bg-surface shadow-[0_0_0_1px_rgba(12,11,20,.06),0_30px_80px_-20px_rgba(120,45,10,.30),0_12px_30px_-12px_rgba(12,11,20,.15)]">
        <div className="flex h-11 items-center gap-2 border-b border-line bg-canvas px-4">
          <span className="size-3 rounded-full bg-[#ff5f57]" />
          <span className="size-3 rounded-full bg-[#febc2e]" />
          <span className="size-3 rounded-full bg-[#28c840]" />
          <span className="ml-3 text-[12px] font-medium text-ink-mute">{scene.app}</span>
        </div>

        <div className="relative grid min-h-[300px] gap-6 p-6 sm:min-h-[320px] sm:grid-cols-[1fr_1.15fr] sm:p-8">
          {/* What you say */}
          <div className="flex flex-col">
            <p className="mb-3 text-[11px] font-semibold uppercase tracking-[0.14em] text-ink-mute">{tr('Tu dis', 'You say')}</p>
            <p className={`text-[15px] italic leading-relaxed text-ink-soft transition-opacity ${heard ? 'opacity-100' : 'opacity-40'}`}>
              {heard ? tr(`« ${heard}${listening ? '' : ' »'}`, `“${heard}${listening ? '' : '”'}`) : tr('Appuie sur ⌥ Espace et parle…', 'Press ⌥ Space and speak…')}
            </p>
            <div className="mt-auto flex items-center gap-2 pt-6 text-[12px] text-ink-mute">
              <Keycap pressed={phase === 'press' || listening}>⌥</Keycap>
              <Keycap pressed={phase === 'press' || listening}>{tr('Espace', 'Space')}</Keycap>
              <span className="ml-1">{listening ? tr('maintenu…', 'holding…') : tr('pour dicter', 'to dictate')}</span>
            </div>
          </div>

          {/* The app, where the text lands */}
          <div className={`relative rounded-xl p-5 ring-1 ring-line ${scene.mono ? 'bg-[#16151d]' : 'bg-canvas'}`}>
            <div className={`mb-4 space-y-1 border-b pb-3 text-[12.5px] ${
              scene.mono ? 'border-white/10 font-mono text-white/45' : 'border-line text-ink-mute'}`}>
              {scene.context.map((line) => <p key={line}>{line}</p>)}
            </div>
            <p className={`whitespace-pre-line leading-relaxed ${
              scene.mono ? 'pl-4 font-mono text-[13.5px] text-[#9ca3af]' : 'text-[15.5px] text-ink'}`}>
              {typed}
              <span className="ml-[1px] inline-block h-[1.15em] w-[2px] translate-y-[3px] bg-accent animate-blink" />
            </p>
            {phase === 'done' && (
              <span className="absolute bottom-4 right-4 inline-flex items-center gap-1 rounded-full bg-emerald-50 dark:bg-emerald-500/15 dark:text-emerald-300 px-2 py-0.5 text-[11px] font-semibold text-emerald-600">
                <Check className="size-3" strokeWidth={3} /> {tr('Collé', 'Pasted')}
              </span>
            )}
          </div>
        </div>

        {/* HUD */}
        <div
          className={`pointer-events-none absolute inset-x-0 bottom-5 flex justify-center transition-all duration-300 ${
            hudVisible ? 'translate-y-0 opacity-100' : 'translate-y-3 opacity-0'
          }`}
          aria-hidden="true"
        >
          <div className="flex h-[46px] items-center gap-3 rounded-full bg-[#141320]/90 py-2 pl-4 pr-2 text-white shadow-[0_14px_40px_-10px_rgba(12,11,20,.6)] ring-1 ring-white/12 backdrop-blur">
            {phase === 'listening' ? (
              <>
                <span className="size-2 rounded-full bg-red-500 shadow-[0_0_8px_2px_rgba(239,68,68,.6)]" />
                <span className="flex h-6 items-center gap-[2.5px]">
                  {Array.from({ length: BARS }, (_, i) => (
                    <span
                      key={i}
                      className="w-[3px] origin-center rounded-full bg-gradient-to-t from-accent to-accent-warm animate-wave"
                      style={{ height: `${8 + ((i * 37) % 16)}px`, animationDelay: `${(i * 83) % 900}ms` }}
                    />
                  ))}
                </span>
                <span className="w-8 text-[11.5px] tabular-nums text-white/60">0:{String(seconds).padStart(2, '0')}</span>
                <span className="flex size-7 items-center justify-center rounded-full bg-brand"><Check className="size-3.5" strokeWidth={3} /></span>
                <span className="flex size-7 items-center justify-center rounded-full bg-white/12"><X className="size-3.5" strokeWidth={3} /></span>
              </>
            ) : (
              <>
                <span className="size-4 animate-spin rounded-full border-2 border-accent/30 border-t-accent" />
                <span className="pr-3 text-[13px] font-medium">{tr('Transcription…', 'Transcribing…')}</span>
              </>
            )}
          </div>
        </div>
      </div>

      <p className="mt-4 text-center text-[12.5px] text-ink-mute">
        {tr('Démo animée · fais ', 'Animated demo · press ')}<span className="font-medium text-ink-soft">⌥ {tr('Espace', 'Space')}</span>{tr(' pour la rejouer', ' to replay it')}
      </p>
    </div>
  )
}
