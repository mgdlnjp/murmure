/** Same soft waveform as the app icon: sine waves under a gaussian envelope. */
export function wavePath(opts: {
  width: number
  height: number
  frequency: number
  phase?: number
  amplitude: number // fraction of height
  inset?: number // horizontal inset, fraction of width
  steps?: number
}): string {
  const { width, height, frequency, phase = 0, amplitude, inset = 0, steps = 120 } = opts
  const left = width * inset
  const span = width * (1 - 2 * inset)
  const parts: string[] = []
  for (let i = 0; i <= steps; i++) {
    const t = i / steps
    const envelope = Math.exp(-(((t - 0.5) / 0.3) ** 2))
    const y = height / 2 - amplitude * height * envelope * Math.sin(2 * Math.PI * frequency * t + phase)
    parts.push(`${i === 0 ? 'M' : 'L'}${(left + span * t).toFixed(2)} ${y.toFixed(2)}`)
  }
  return parts.join(' ')
}

export const logoWaves = [
  { frequency: 3.6, phase: 2.0, amplitude: 0.243, width: 0.024, opacity: 0.3 },
  { frequency: 2.4, phase: 1.0, amplitude: 0.218, width: 0.029, opacity: 0.5 },
  { frequency: 3.0, phase: 0, amplitude: 0.31, width: 0.055, opacity: 1 },
]
