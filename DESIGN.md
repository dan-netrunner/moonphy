# Design System Specification: Fase Lunar (Cyberpunk Obsidian & Modo Claro)

Aligned with Stitch project `14664825776994771277` (`Cyberpunk Obsidian` Design System `assets/0b0b4f1c2e5b49af9b19529047879b50` + `Modo Claro`).

## 1. Visual Theme & Atmosphere
- **Cyberpunk Neón (Dark — default when OS prefers dark)**: Void indigo canvas (`#0F0A1E`) washed with subtle ambient purple (`#A855F7` @ 12%) and cyan (`#5DE6FF` @ 6%) radial glows, editorial serif display typography (`Newsreader`), crisp tracked sans telemetry (`Inter`), and high-contrast neon accents (Lavender `#C084FC`, Electric Cyan `#5DE6FF`, Electric Orchid `#F8ACFF`).
- **Modo Claro (Light — default when OS prefers light)**: Airy lavender-white canvas (`#F8F7FC`) with crisp white surfaces (`#FFFFFF`), soft violet borders (`#E2DDF0`), vibrant violet primary pills (`#7C3AED` → `#6D28D9`), cyan secondary accents (`#0891B2`), and deep plum ink (`#1E1B2E`).
- **Theme Mode**: Defaults to `ThemeMode.system`, switchable via the 3-way Theme Chooser (`Sistema | Claro | Oscuro` / `System | Light | Dark`), persisted in `SharedPreferences`.

## 2. Typography
- **Display & Editorial Headlines**: `Newsreader` (serif, weights 400–600) for brand title (`Fase Lunar`), daily phase headline (40–48px), monthly header (32–36px), and Tarot card title.
- **UI, Telemetry & Calendar**: `Inter` (sans, weights 300–700) with wide uppercase tracking (`0.12em`–`0.2em`) for navigation links, telemetry labels (`VISIBILIDAD`, `TIEMPO ORBITAL`, `FASE ACTUAL`), dates, CTA buttons, and calendar headers.
- **Multi-language**: Adapts automatically to the user's device/browser locale (`es`, `en`, `pt`, `fr`) — including lunar names, poetic phase descriptions, calendar labels, CTA (`Ver mi futuro` / `See my future`), and Tarot card meanings/descriptions.

## 3. Core Components
- **Hero Lunar Aperture**: Concentric neon orbital ring (`#C084FC` glow in dark / `#7C3AED` halo in light) framing the photorealistic NASA LRO nearside Moon texture with accurate `BlendMode.srcOver` terminator shading and permanent 3D trackball rotation Easter Egg.
- **Primary CTA ("Ver mi futuro" / "See my future")**: Gradient neon pill (`#C084FC → #D164E2` dark, `#8B5CF6 → #6D28D9` light) that opens the interactive **Tarot Future Reading Dialog** powered by `https://tarotapi.dev/` with Rider-Waite-Smith card imagery and localized card meanings/descriptions.
- **Orbital Arc 5-Day Forecast**: Curved elliptical orbital arc along the bottom of the Daily view displaying 5 days (`-2` to `+2`) with neon beacon dots, uppercase short dates, stylized neon moon phases, and illumination percentages.
- **Monthly Calendar**: 4 milestone cards (highlighting Full Moon in electric orchid/violet with user-local milestone times, zero UTC), 7-column lunar grid (`SÁB` cyan, `DOM` orchid/violet), and bottom selected-day bar with neon `VER EN VISTA DIARIA →` action.
