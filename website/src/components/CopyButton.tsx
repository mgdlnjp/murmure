import { Check, Copy } from 'lucide-react'
import { useState } from 'react'
import { tr } from '../i18n'

export function CopyButton({ value, label = tr('Copier', 'Copy'), dark = false }: { value: string; label?: string; dark?: boolean }) {
  const [copied, setCopied] = useState(false)
  const copy = async () => {
    try {
      await navigator.clipboard.writeText(value)
    } catch {
      // Fallback for browsers without the async clipboard API.
      const area = document.createElement('textarea')
      area.value = value
      document.body.appendChild(area)
      area.select()
      document.execCommand('copy')
      area.remove()
    }
    setCopied(true)
    window.setTimeout(() => setCopied(false), 1600)
  }
  return (
    <button type="button"
      onClick={copy}
      aria-label={copied ? tr('Copié', 'Copied') : label}
      title={label}
      className={`inline-flex size-8 shrink-0 items-center justify-center rounded-lg transition-colors ${
        dark ? 'text-white/60 hover:bg-white/10 hover:text-white' : 'text-ink-mute hover:bg-ink/[.05] hover:text-ink'
      }`}
    >
      {copied ? <Check className="size-4 text-emerald-500" strokeWidth={2.5} /> : <Copy className="size-4" />}
    </button>
  )
}
