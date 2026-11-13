import type { LucideIcon } from 'lucide-react'
import { Code2, Mail, MessageCircle, StickyNote } from 'lucide-react'
import { tr } from './i18n'

export type Scene = {
  id: string
  app: string
  icon: LucideIcon
  /** What is already on screen, above the cursor. */
  context: string[]
  /** Raw speech, as said out loud. */
  spoken: string
  /** What Murmure types: Whisper adds punctuation and capitals on its own. */
  written: string
  mono?: boolean
}

const frScenes: Scene[] = [
  {
    id: 'mail', app: 'Mail', icon: Mail,
    context: ['À : Claire Martin', 'Objet : Réunion de jeudi'],
    spoken: 'bonjour claire la réunion de jeudi est décalée à vendredi même heure bonne journée',
    written: 'Bonjour Claire, la réunion de jeudi est décalée à vendredi, même heure. Bonne journée !',
  },
  {
    id: 'messages', app: 'Messages', icon: MessageCircle,
    context: ['Léa : On se retrouve où ce soir ?'],
    spoken: 'devant le cinéma à vingt heures je prends les places',
    written: 'Devant le cinéma à 20 h, je prends les places.',
  },
  {
    id: 'notes', app: 'Notes', icon: StickyNote,
    context: ['Idées pour le lancement'],
    spoken: 'proposer un essai gratuit de trente jours pour les équipes',
    written: 'Proposer un essai gratuit de 30 jours pour les équipes.',
  },
  {
    id: 'code', app: 'Éditeur de code', icon: Code2, mono: true,
    context: ['func ouvrir(_ chemin: String) throws {'],
    spoken: 'vérifier que le fichier existe avant de l’ouvrir',
    written: '// Vérifier que le fichier existe avant de l’ouvrir.',
  },
]

const enScenes: Scene[] = [
  {
    id: 'mail', app: 'Mail', icon: Mail,
    context: ['To: Claire Martin', 'Subject: Thursday’s meeting'],
    spoken: 'hi claire thursday’s meeting has been moved to friday same time have a nice day',
    written: 'Hi Claire, Thursday’s meeting has been moved to Friday, same time. Have a nice day!',
  },
  {
    id: 'messages', app: 'Messages', icon: MessageCircle,
    context: ['Lea: Where should we meet tonight?'],
    spoken: 'in front of the cinema at eight i’ll get the tickets',
    written: 'In front of the cinema at 8, I’ll get the tickets.',
  },
  {
    id: 'notes', app: 'Notes', icon: StickyNote,
    context: ['Launch ideas'],
    spoken: 'offer a thirty day free trial for teams',
    written: 'Offer a 30-day free trial for teams.',
  },
  {
    id: 'code', app: 'Code editor', icon: Code2, mono: true,
    context: ['func open(_ path: String) throws {'],
    spoken: 'check that the file exists before opening it',
    written: '// Check that the file exists before opening it.',
  },
]

/** One dictation in four everyday apps: same shortcut, no setting to change. */
export const getScenes = (): Scene[] => tr(frScenes, enScenes)
