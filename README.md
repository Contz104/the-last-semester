<div align="center">

<img src="assets/ui/logos/logo_main.png" alt="THE LAST SEMESTER" width="460" />

### *Some stories are meant to be remembered, not continued.*

[![Play on itch.io](https://img.shields.io/badge/Play%20on-itch.io-d6b66d?style=for-the-badge&logo=itchdotio&logoColor=101827)](https://contz104.itch.io/the-last-semester)
![Godot 4.6](https://img.shields.io/badge/Godot-4.6.2-478cbf?style=for-the-badge&logo=godotengine&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Android-172238?style=for-the-badge)
![Language](https://img.shields.io/badge/Language-EN%20%7C%20BM-c88f98?style=for-the-badge)

</div>

---

## About the Game

**THE LAST SEMESTER** is a story-driven 2D anime visual novel set at the fictional **Universiti Seri Angkasa** in Melaka, Malaysia — developed by **Contz (Starless Studio)**.

You play as a transfer student hoping for a quiet, ordinary semester. Between lectures, dorm banter, campus activities, and late-night assignments, you grow close to four heroines — each with her own personality, story, and tragic ending.

> Play the released build (`v1.0.0`) on **[itch.io](https://contz104.itch.io/the-last-semester)**.

---

## Features

- **Common Route + 4 Independent Heroine Routes**
  - **Aisyah** — *The Meaning of Time*
  - **Nadia** — *The Things We Cannot Control*
  - **Farah** — *Memories That Stay*
  - **Sofia** — *The Person Nobody Truly Knew*
  - Plus a **Neutral Conclusion** if no route threshold is reached.
- **Affection-Based Route Unlock System** (hidden values, natural dialogue feedback)
- **Independent Interface & Dialogue Languages** — **English** and **Bahasa Melayu (Malaysia)** can be mixed freely (4 combinations)
- **Full Save / Load System** — 10 manual slots, Quick Save / Quick Load, and Autosave
- **Unified Gallery (*The Memories We Keep*)** — CGs, Character Profiles, Music Player, and Memories
- **Cohesive Pixel-Art UI** with warm dark-navy, cream, and muted-gold palette
- **Dual-Platform Support** — Windows PC (64-bit) & Android (responsive touch layout)

---

## Project Structure

```text
project-vn/
├── assets/       # Character sprites, backgrounds, CGs, audio, fonts, and pixel-art UI
├── data/         # Dialogue JSONs (EN & BM overlays), characters, choices, endings, gallery
├── docs/         # Master GDD, roadmap, technical architecture, QA & release docs
├── scenes/       # Godot scenes (main menu, dialogue, gallery, settings, credits, etc.)
├── scripts/      # Autoload managers, gameplay systems, UI helpers, and test utilities
├── project.godot # Godot 4.6 project configuration
└── export_presets.cfg
```

*(Note: Build outputs in `exports/` and `release/`, plus Godot's `.godot/` cache, are excluded from Git via `.gitignore`. Playable builds are distributed on itch.io.)*

---

## Opening in Godot

1. Install **Godot 4.6.x** (Standard build, GDScript).
2. Open Godot Project Manager and import `project.godot`.
3. Press **F5** (or Play) to run from the main menu.

---

## Credits & A Note from the Creator

- **Created by:** Contz — **Starless Studio**
- **Engine:** Godot Engine 4.6.2 (GDScript, `Forward Mobile` renderer)
- **Fonts:** *Pixelify Sans* & *Noto Sans* (SIL Open Font License)
- **Artwork Disclosure:** AI-assisted tools were used to help generate and refine visual assets, because I'm not an illustrator — I just really wanted to bring my own story, characters, and visual novel ideas to life.

Thank you for visiting this little project.

*"Some stories end, but the memories remain."*
