# Humo English — Design System

## 1. Design Direction
Minimalist, calm, focused glassmorphism. High whitespace, one primary action per screen, zero visual clutter.

## 2. Color System & Justification
Research into minimalist education apps (e.g., Duolingo Max calm surfaces, Brilliant, Anki-inspired clean cards) shows that high-saturation multi-color dashboards cause cognitive fatigue during 30–60 minute IELTS study sessions. We use a **cool blue/slate base** (`#F6F9FF` light / `#0B1220` dark) for sustained focus, **primary blue (`#2563EB`)** for trust and primary actions, and **emerald green (`#10B981`)** exclusively for mastery and Band 9 progress.

- **Light:** background `#F6F9FF`, glass `rgba(255,255,255,0.60)`, text `#0F172A`, secondary `#64748B`
- **Dark:** background `#0B1220`, glass `rgba(255,255,255,0.08)`, text `#F1F5F9`, secondary `#94A3B8`
- **Skill Accents:** Reading `#2563EB`, Listening `#14B8A6`, Writing `#6366F1`, Speaking `#10B981`, Translation `#0EA5E9`, Vocabulary `#059669`.
- **Contrast:** All text/surface pairs target WCAG AA (>= 4.5:1).

## 3. Spacing Grid & Typography
- **Spacing:** 4 / 8 / 12 / 16 / 20 / 24 / 32 px grid.
- **Typography:** Display 32, Title 22, Body 16, Caption 13 (supports Uzbek Latin/Cyrillic, Russian, Arabic).

## 4. Glass Components (`lib/shared/glass/`)
- `GlassBackground`, `GlassCard`, `GlassButton`, `GlassAppBar`, `GlassBottomBar`, `GlassSheet`, `GlassDialog`, `GlassTextField`, `GlassChip`, `GlassProgressRing`, `GlassToggle`, `GlassSlider`.
- Includes `reduceEffects` (disables `BackdropFilter` on low-end phones) and `reduceMotion` (disables 0.97 press scale & transitions).
- Hidden debug gallery route: `/debug/gallery`.
