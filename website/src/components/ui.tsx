import type { ComponentProps, ReactNode } from 'react'
import { useEffect, useRef } from 'react'

export function Container({ children, className = '' }: { children: ReactNode; className?: string }) {
  return <div className={`mx-auto w-full max-w-6xl px-5 sm:px-8 ${className}`}>{children}</div>
}

type ButtonProps = ComponentProps<'a'> & { variant?: 'primary' | 'secondary' | 'ghost-dark'; size?: 'md' | 'lg' }

export function ButtonLink({ variant = 'primary', size = 'md', className = '', children, ...rest }: ButtonProps) {
  const sizes = size === 'lg' ? 'h-12 px-6 text-[15px]' : 'h-10 px-4 text-sm'
  const variants = {
    primary:
      'bg-brand text-white shadow-[0_1px_0_rgba(255,255,255,.25)_inset,0_8px_24px_-8px_rgba(226,81,12,.65)] hover:shadow-[0_1px_0_rgba(255,255,255,.25)_inset,0_12px_30px_-8px_rgba(226,81,12,.8)] hover:-translate-y-px',
    secondary: 'bg-surface text-ink ring-1 ring-line hover:ring-ink/20 shadow-[0_1px_2px_rgba(12,11,20,.05)] hover:-translate-y-px',
    'ghost-dark': 'bg-white/8 text-white ring-1 ring-white/15 hover:bg-white/12',
  }
  return (
    <a
      className={`inline-flex items-center justify-center gap-2 rounded-xl font-medium transition-all duration-200 active:translate-y-0 active:scale-[.98] ${sizes} ${variants[variant]} ${className}`}
      {...rest}
    >
      {children}
    </a>
  )
}

export function Keycap({ children, dark = false, pressed = false }: { children: ReactNode; dark?: boolean; pressed?: boolean }) {
  return (
    <kbd
      className={`inline-flex min-w-[2em] items-center justify-center rounded-[7px] px-2 py-1 font-sans text-[12px] font-semibold transition-all duration-150 ${
        dark
          ? 'bg-white/10 text-white ring-1 ring-white/15 shadow-[0_2px_0_rgba(255,255,255,.12)]'
          : 'bg-surface text-ink ring-1 ring-line shadow-[0_2px_0_var(--color-line)]'
      } ${pressed ? 'translate-y-[2px] !shadow-none ring-accent/60 text-accent' : ''}`}
    >
      {children}
    </kbd>
  )
}

export function Eyebrow({ children, dark = false }: { children: ReactNode; dark?: boolean }) {
  return (
    <p className={`mb-4 text-[12px] font-semibold uppercase tracking-[0.14em] ${dark ? 'text-accent/90' : 'text-accent'}`}>
      {children}
    </p>
  )
}

export function SectionTitle({ eyebrow, title, intro, dark = false, center = false }: {
  eyebrow: string; title: ReactNode; intro?: ReactNode; dark?: boolean; center?: boolean
}) {
  return (
    <div className={`reveal mb-12 max-w-2xl ${center ? 'mx-auto text-center' : ''}`}>
      <Eyebrow dark={dark}>{eyebrow}</Eyebrow>
      <h2 className={`text-[34px] font-semibold leading-[1.08] tracking-[-0.035em] sm:text-[44px] ${dark ? 'text-white' : ''}`}>
        {title}
      </h2>
      {intro && <p className={`mt-4 text-[17px] leading-relaxed ${dark ? 'text-white/60' : 'text-ink-soft'}`}>{intro}</p>}
    </div>
  )
}

/** Serif italic accent used inside headlines. */
export function Accent({ children }: { children: ReactNode }) {
  return <span className="font-display text-[1.12em] font-normal italic tracking-[-0.01em] text-gradient pr-[0.03em] -mr-[0.03em]">{children}</span>
}

/** Adds `is-visible` to every `.reveal` element when it scrolls into view. */
export function useReveal() {
  const done = useRef(false)
  useEffect(() => {
    if (done.current) return
    done.current = true
    const io = new IntersectionObserver(
      (entries) => entries.forEach((e) => {
        if (e.isIntersecting) { e.target.classList.add('is-visible'); io.unobserve(e.target) }
      }),
      { rootMargin: '0px 0px -8% 0px', threshold: 0.08 },
    )
    document.querySelectorAll('.reveal').forEach((el) => io.observe(el))
    return () => io.disconnect()
  }, [])
}
