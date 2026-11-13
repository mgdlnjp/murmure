import { useId } from 'react'
import { logoWaves, wavePath } from '../wave'

/** The Murmure mark: gradient squircle + soft waveform (same drawing as the app icon). */
export function LogoMark({ size = 32, className = '' }: { size?: number; className?: string }) {
  const id = useId()
  const S = 100
  return (
    <svg width={size} height={size} viewBox={`0 0 ${S} ${S}`} className={className} aria-hidden="true">
      <defs>
        <linearGradient id={id} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0" stopColor="#fc993d" />
          <stop offset="1" stopColor="#e34d0d" />
        </linearGradient>
      </defs>
      <rect width={S} height={S} rx={S * 0.27} fill={`url(#${id})`} />
      {logoWaves.map((w, i) => (
        (size >= 22 || w.opacity === 1) && (
          <path
            key={i}
            d={wavePath({ width: S, height: S, frequency: w.frequency, phase: w.phase, amplitude: w.amplitude, inset: 0.125 })}
            fill="none"
            stroke="#fff"
            strokeOpacity={w.opacity}
            strokeWidth={Math.max(w.width * S, size < 22 ? 7 : 0)}
            strokeLinecap="round"
            strokeLinejoin="round"
          />
        )
      ))}
    </svg>
  )
}

export function Wordmark({ className = '' }: { className?: string }) {
  return (
    <span className={`inline-flex items-center gap-2.5 ${className}`}>
      <LogoMark size={28} className="drop-shadow-[0_4px_10px_rgba(226,81,12,0.35)]" />
      <span className="text-[17px] font-semibold tracking-[-0.02em]">Murmure</span>
    </span>
  )
}
