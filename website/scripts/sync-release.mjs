// Copies the latest DMG from ../dist into public/downloads and writes
// src/release.json (version, size, SHA-256) so the site always shows real data.
import { createHash } from 'node:crypto'
import { copyFileSync, mkdirSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

const root = dirname(dirname(fileURLToPath(import.meta.url)))
const dist = join(root, '..', 'dist')
const out = join(root, 'public', 'downloads')

const dmgs = readdirSync(dist)
  .filter((f) => /^Murmure-.+\.dmg$/.test(f))
  .map((f) => ({ f, t: statSync(join(dist, f)).mtimeMs }))
  .sort((a, b) => b.t - a.t)
if (dmgs.length === 0) {
  console.error('Aucun DMG dans ../dist : lance d’abord Scripts/build.sh puis Scripts/make_dmg.sh')
  process.exit(1)
}
const file = dmgs[0].f
const version = file.replace(/^Murmure-/, '').replace(/\.dmg$/, '')
const bytes = readFileSync(join(dist, file))

rmSync(out, { recursive: true, force: true })
mkdirSync(out, { recursive: true })
copyFileSync(join(dist, file), join(out, file))

const release = {
  version,
  file: `downloads/${file}`,
  bytes: bytes.length,
  sha256: createHash('sha256').update(bytes).digest('hex'),
  date: new Date(dmgs[0].t).toISOString().slice(0, 10),
  minimumMacOS: '14',
  architecture: 'Apple Silicon',
}
writeFileSync(join(root, 'src', 'release.json'), JSON.stringify(release, null, 2) + '\n')
console.log(`✓ ${file} (${(bytes.length / 1e6).toFixed(1)} Mo) → public/downloads`)
