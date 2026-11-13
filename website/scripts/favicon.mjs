// Writes public/favicon.svg from the same waveform as the app icon.
import { writeFileSync } from 'node:fs'
const S = 64
const wave = (f, p, a) => {
  const pts = []
  for (let i = 0; i <= 80; i++) {
    const t = i / 80
    const e = Math.exp(-(((t - 0.5) / 0.3) ** 2))
    const y = S / 2 - a * S * e * Math.sin(2 * Math.PI * f * t + p)
    pts.push(`${i ? 'L' : 'M'}${(S * 0.125 + S * 0.75 * t).toFixed(2)} ${y.toFixed(2)}`)
  }
  return pts.join(' ')
}
const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${S} ${S}">
<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fc993d"/><stop offset="1" stop-color="#e34d0d"/></linearGradient></defs>
<rect width="${S}" height="${S}" rx="${S * 0.27}" fill="url(#g)"/>
<path d="${wave(2.4, 1, 0.218)}" fill="none" stroke="#fff" stroke-opacity=".5" stroke-width="2" stroke-linecap="round"/>
<path d="${wave(3, 0, 0.31)}" fill="none" stroke="#fff" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
`
writeFileSync(new URL('../public/favicon.svg', import.meta.url), svg)
console.log('✓ public/favicon.svg')
