# THE LAST SEMESTER
## MASTER GAME DESIGN DOCUMENT (GDD)

**Document Version:** 1.1  
**Release Version:** 1.0.0  
**Project Status:** Release Candidate (v1.0.0)  
**Developer:** Starless Studio  
**Engine:** Godot 4  
**Programming Language:** GDScript  
**Primary Platforms:** Windows PC and Android  
**Distribution:** itch.io  
**Genre:** Romantic Comedy / Romance / Slice of Life / Drama / Tragedy  
**Visual Style:** 2D Anime Visual Novel  
**Story Structure:** Common Route + Four Independent Heroine Routes  
**Primary Language:** English  
**Supported Localization:** Bahasa Melayu (Malaysia) — Independent Interface & Dialogue Language Settings (Implemented in Phase 16.2)

---

# 1. GAME OVERVIEW

## 1.1 Game Concept

The Last Semester is a story-driven romantic comedy visual novel set in a fictional Malaysian university.

Players take the role of a male university student who transfers to Universiti Seri Angkasa and begins a new chapter of his life.

At first, everything feels like an ordinary university experience.

He attends lectures, meets new friends, participates in campus activities, experiences awkward romantic situations and gradually develops relationships with four different female students.

However, every relationship eventually leads to a different tragedy.

Each heroine has her own personality, background, ambitions, personal struggles and story.

The game initially presents itself as a lighthearted romantic comedy before gradually introducing deeper emotional conflicts.

Every heroine's story has a tragic ending.

There are no conventional happy endings.

## 1.2 Core Experience

The player should experience:

1. A believable Malaysian university environment.
2. Natural conversations and funny interactions.
3. Meaningful friendships.
4. Gradually developing romantic relationships.
5. Character-specific storylines.
6. Emotional conflicts and difficult decisions.
7. Four different tragic conclusions.
8. Epilogues that explore life after loss.

## 1.3 Design Pillars

### Pillar A — Character First
Characters must feel like real people with their own ambitions, habits, fears and personalities.

### Pillar B — Natural Romance
Relationships develop gradually through conversations, shared activities and meaningful experiences.

### Pillar C — Malaysian Identity
The environment, food, culture, university activities and everyday conversations must reflect Malaysian life.

### Pillar D — Emotional Storytelling
Tragedies must have proper narrative development and emotional consequences.

### Pillar E — Independent Routes
Each heroine's route must have a complete story that can be understood without playing the other routes.

### Pillar F — Dual-Platform Experience
Windows PC and Android must both receive complete, polished gameplay experiences.

---

# 2. TARGET PLATFORMS

Both platforms are primary development targets.

## 2.1 Windows PC

Target:
- Windows 10 and Windows 11.
- 1920 × 1080 reference resolution.
- Keyboard and mouse support.
- Windowed and fullscreen modes.

Controls:

| Input | Function |
|---|---|
| Left Mouse | Continue dialogue |
| Space | Continue dialogue |
| Enter | Confirm |
| Ctrl | Skip dialogue |
| A | Auto dialogue |
| Esc | Open menu |
| Mouse | Navigate UI |

## 2.2 Android

Target:
- Android smartphones.
- Portrait and landscape device compatibility.
- Touchscreen input.
- Android APK export.

Recommended design:
- Landscape orientation as the default visual novel experience.
- Responsive layout for different screen sizes.
- Safe-area support.
- Large touch-friendly buttons.
- Readable dialogue text.
- Touch-based dialogue progression.
- Touch-friendly save/load menus.

Android controls:

| Input | Function |
|---|---|
| Tap | Continue dialogue |
| Tap Choice | Select dialogue option |
| Tap Menu | Open game menu |
| Swipe | Navigate galleries and menus |
| Back Button | Open or close the appropriate menu |

## 2.3 Shared Development Requirements

- Both platforms use the same story and game systems.
- Avoid separate implementations of the dialogue engine.
- Use responsive UI layouts.
- Test both platforms throughout development.
- Save/load must work independently on both platforms.
- Audio and CG assets must be compatible with Android export.
- Android must not require a mouse or keyboard.

## 2.4 Technical Display Configuration

Reference design resolution: 1920 × 1080.

Use a landscape-first layout with scalable UI.

The UI must adapt to:
- 16:9 monitors.
- 16:10 laptop displays.
- Modern Android landscape screens.
- Different Android resolutions and aspect ratios.

---

# 3. WORLD AND SETTING

## 3.1 Universiti Seri Angkasa (USA)

A fictional private university located on the outskirts of Melaka, Malaysia.

The university is known for its modern campus, active student community and diverse academic programmes.

The environment combines modern university architecture with tropical Malaysian surroundings.

## 3.2 Campus Locations

1. Main University Entrance.
2. Main Academic Building.
3. Faculty of Computing.
4. Faculty of Medicine.
5. Faculty of Communication.
6. Faculty of Psychology.
7. Central Library.
8. Student Cafeteria.
9. University Lake.
10. Student Dormitories.
11. Sports Complex.
12. Student Activity Centre.
13. University Auditorium.
14. Old Academic Building.
15. Campus Convenience Store.

## 3.3 External Locations

1. Nearby Mamak Restaurant.
2. Local Shopping Mall.
3. Melaka Town.
4. Bus Terminal.
5. Beach Area.
6. Small Local Café.
7. Residential Neighbourhood.
8. Local Food Court.

## 3.4 Malaysian Environmental Identity

Include:
- Tropical weather.
- Afternoon rain.
- Malaysian food and drinks.
- Mamak restaurant culture.
- Student assignments and group projects.
- Semester breaks.
- University festivals.
- Malaysian public holidays.
- Student accommodation.
- Local transportation.
- Natural Malaysian dialogue and slang.

The setting must feel like a real Malaysian university rather than a Japanese school with Malaysian names.

---

# 4. MAIN CHARACTER

## 4.1 Aiman Hakimi

**Age:** 21  
**Programme:** Bachelor of Computer Science  
**Academic Year:** Second Year

### Personality
- Introverted.
- Sarcastic.
- Observant.
- Occasionally lazy.
- Helpful.
- Has difficulty expressing emotions.

### Background
Aiman transfers to Universiti Seri Angkasa to continue his degree.
He is not actively searching for romance.
His main objective is to complete his studies and maintain a peaceful university life.
His ordinary life gradually changes after meeting four different girls.

### Player Customization
- Default name: Aiman Hakimi.
- Allow custom protagonist name.
- Fixed visual appearance.
- Dialogue and narration adapt to the selected name where supported.

---

# 5. MAIN HEROINE CHARACTERS

All four heroines are university students aged 20 or older.

## 5.1 AISYAH — THE CHILDHOOD DREAM

**Age:** 21  
**Programme:** Medicine  
**Personality:** Gentle, caring, cheerful and considerate.

### Background
Aisyah is one of the most approachable students on campus.
She enjoys baking, gardening and helping other students.
She has a reputation for always smiling, even during difficult situations.
However, she is privately dealing with a serious medical condition that gradually affects her everyday life.
She does not want people to treat her differently because of her condition.

### Relationship Development
Aiman first meets Aisyah at the university library.
She accidentally takes his reserved study seat, resulting in an awkward but funny conversation.

Their relationship develops through:
- Library study sessions.
- Café visits.
- Baking activities.
- Evening walks.
- Conversations about future ambitions.

### Route Theme
The Meaning of Time.

### Tragic Ending
Aisyah's condition deteriorates despite medical treatment.
Her future plans become increasingly uncertain.
The ending focuses on the memories they created and the future they had once imagined.

**Ending Name:** The Last Promise.

## 5.2 NADIA — THE IMPOSSIBLE RIVAL

**Age:** 22  
**Programme:** Computer Science  
**Personality:** Competitive, intelligent, sarcastic and stubborn.

### Background
Nadia is a high-performing student who constantly competes with others academically.
She dislikes losing and struggles to admit when she needs help.
Her family has high expectations, and she experiences significant pressure to maintain her academic reputation.
Behind her confident personality is a complicated family situation.

### Relationship Development
Aiman meets Nadia during a programming laboratory session.
She considers him a potential academic rival.

Their relationship develops through:
- Programming competitions.
- Group assignments.
- Late-night debugging sessions.
- Friendly arguments.
- Gaming sessions.

### Route Theme
The Things We Cannot Control.

### Tragic Ending
Nadia becomes involved in a serious criminal conflict connected to her family's past (portrayed with grounded, non-graphic restraint—never glorifying crime or depicting graphic violence).
The situation reaches a devastating conclusion.
The ending focuses on trust, consequences, unfinished work (`project-angkasa`), and the emotional impact of losing someone who once challenged him to become better.

**Ending Name:** The Unfinished Code.  
**Epilogue Name:** Beyond the Last Line.

## 5.3 FARAH — THE SUNSHINE

**Age:** 20  
**Programme:** Mass Communication  
**Personality:** Energetic, playful, talkative and humorous.

### Background
Farah is a cheerful student who enjoys photography and creating social media content.
She actively participates in university events and encourages other students to join activities.
She dislikes silence and frequently fills uncomfortable situations with jokes.
However, she has personal ambitions that are much bigger than people realise.

### Relationship Development
Aiman meets Farah during a university photography event.
She mistakes him for someone who volunteered to become her photography subject.

Their relationship develops through:
- Photography sessions.
- University festivals.
- Short trips.
- Food hunting.
- Campus adventures.

### Route Theme
Memories That Stay.

### Tragic Ending
A sudden rain-highway accident changes Farah's future and permanently separates the couple (portrayed with non-graphic, unsensationalized emotional restraint).
The ending focuses on the memories they created, her *Melaka After Five* photography legacy, and the dreams they can no longer fulfil together.

**Ending Name:** The Last Photograph.  
**Epilogue Name:** After the Shutter.

## 5.4 SOFIA — THE GIRL BEHIND THE SMILE

**Age:** 23  
**Programme:** Psychology  
**Personality:** Calm, mature, intelligent and mysterious.

### Background
Sofia is a final-year psychology student.
She enjoys reading, journaling and spending time alone.
She is good at understanding other people's emotions but rarely discusses her own personal life.
She has a complicated relationship with her family and has spent years trying to meet their expectations.

### Relationship Development
Aiman first encounters Sofia at the university's old academic building.
She notices his habit of observing people and starts conversations with him.

Their relationship develops through:
- Book discussions.
- Quiet café visits.
- Night walks.
- Personal conversations.
- Journaling activities.

### Route Theme
The Person Nobody Truly Knew.

### Tragic Ending
A major family secret—the discovery of twenty-one unopened letters from her estranged sister Nadira intercepted by her father alongside pre-arranged London relocation plans—and an unresolved family conflict force Sofia to leave Universiti Seri Angkasa quietly before dawn to claim a life of her own.
Aiman discovers her brown leather journal resting on the Old Academic Building bench with a parting letter and one deliberately blank final page.
The ending focuses on unspoken feelings, personal freedom at the cost of permanent separation, and accepting that someone is gone.

**Ending Name:** The Empty Page.  
**Epilogue:** *The Final Entry* (five months later, Aiman writes one closing line on the journal's final blank page honoring his promise).  
**Route Collectible:** Journal Memory System (`8` entries: `5` mandatory + `3` optional, integrated into the unified Gallery with spoiler-free locked hints).

---

# 6. SUPPORTING CHARACTERS

## 6.1 Daniel
- Age: 21.
- Programme: Computer Science.
- Aiman's roommate and closest male friend.
- Funny and talkative.
- Loves gaming.
- Frequently jokes about Aiman's romantic situations.

## 6.2 Hakim
- Age: 22.
- Programme: Business Administration.
- Senior student.
- Friendly and sociable.
- Often invites Aiman to campus activities.

## 6.3 Mira
- Age: 21.
- Programme: Mass Communication.
- Farah's closest friend.
- Responsible and practical.
- Provides additional context during Farah's route.

## 6.4 Dr. Nadia Rahman
- University lecturer.
- Appears in multiple routes.
- Responsible for academic activities.
- Maintains professional relationships with students.

## 6.5 Supporting Character Requirements
- Characters must have distinct personalities.
- Recurring characters should have route-specific dialogue.
- Their appearances must serve a narrative purpose.
- Supporting characters must not exist solely to explain the heroine's tragedy.

---

# 7. STORY STRUCTURE

## 7.1 Overall Structure
1. Prologue.
2. Common Route.
3. Aisyah Route.
4. Nadia Route.
5. Farah Route.
6. Sofia Route.
7. Four Independent Epilogues.

## 7.2 Prologue — A New Beginning
Introduces Aiman, Universiti Seri Angkasa, Daniel, Student dormitory, Campus environment, and First university experiences.
The prologue establishes a lighthearted romantic comedy atmosphere. Players encounter the four heroines naturally.

## 7.3 Common Route — University Life
Focuses on ordinary university life: First lecture, Campus exploration, Meeting new friends, Cafeteria comedy, Group assignments, Student activities, University festival, and Interactions with all four heroines.
The common route ends with route selection.

## 7.4 Independent Heroine Routes
Each route contains:
1. Heroine introduction.
2. Relationship development.
3. Personal background.
4. Romantic development.
5. Major conflict.
6. Emotional turning point.
7. Climax.
8. Tragic ending.
9. Epilogue.

All routes must remain understandable independently.

## 7.5 Ending Philosophy

| Heroine | Ending | Outcome |
|---|---|---|
| Aisyah | The Last Promise | Tragic |
| Nadia | The Unfinished Code | Tragic |
| Farah | The Last Photograph | Tragic |
| Sofia | The Empty Page | Tragic |

There are no conventional happy endings. Player choices affect dialogue, relationships, memories and emotional context, but do not reverse each heroine's established fate.

---

# 8. GAMEPLAY SYSTEMS

## 8.1 Dialogue System
Required: Character nameplate, Dialogue box, Character portraits, Expression switching, Text reveal animation, Click or tap to continue, Auto dialogue, Skip dialogue, Dialogue history, Background changes, BGM changes.

## 8.2 Choice System
Choices affect: Relationship development, Character reactions, Optional conversations, Romantic scenes, Additional memories, Route-specific dialogue.

## 8.3 Affection System
Each heroine (Aisyah, Nadia, Farah, Sofia) has an independent hidden affection value (`0–100`) used for relationship milestones, dialogue reactions, optional character interactions, and route eligibility. Affection numbers are **never** shown to the player in the UI; feedback is communicated purely through dialogue, expressions, animations, and unlocked scenes.

Relationship Milestone Bands (kept strictly separate from Route Eligibility checks):
- **0–19:** Stranger (`0–9`) / Acquaintance (`10–19`)
- **20–39:** Friend
- **40–59:** Close Friend
- **60–79 / 80+:** Romantic Interest

## 8.4 Route Selection & Unlock System
Heroine routes are **locked by default** and require building sufficient affection during the Common Route. Each heroine has an independently configurable route unlock threshold in `RouteManager` (default: **60** for all four heroines; never hardcoded in dialogue scripts).

At the end of the Common Route (`common_ch6.json`):
1. Evaluate all four heroines' affection values against their configured route thresholds.
2. **One eligible heroine:** Allow the player to enter that heroine's independent route.
3. **Multiple eligible heroines (including ties):** Display the route selection screen containing **only eligible heroines** (never auto-selecting by internal array order and never displaying locked heroines).
4. **No eligible heroines:** Do not unlock any heroine route; enter the **Neutral Conclusion** (*An Ordinary Semester*, `common_neutral_ending.json`), which closes the Common Route naturally and remains separate from the four tragic heroine endings while preserving the option to start a new playthrough.
5. **Locked Route Protection:** Locked routes cannot be entered via UI buttons, direct `DialogueManager.select_heroine_route()` calls, or direct `StoryManager.load_chapter()` calls.

## 8.5 Save and Load System
Required: Multiple save slots, Save chapter, Save route, Save dialogue position, Save affection values, Save player name, Save unlocked CGs, Save completed endings, Save settings, Continue functionality. Save data must persist after the application closes.

## 8.6 Main Menu
Options:
1. New Game (with confirmation before resetting existing progression).
2. Continue.
3. Load Game.
4. Gallery.
5. Characters.
6. Settings.
7. Exit Game.

## 8.7 Gallery System (*The Memories We Keep*)
A unified, persistent 4-category Gallery accessible from the Main Menu with live collection progress and queued unlock notifications:
- **CG Gallery:** Route-filtered thumbnail grid, spoiler-free locked cards, full-screen aspect-preserved viewer (`Previous` / `Next` navigation), covering all 23 heroine route CGs (with clean support for future Prologue/Common Route CGs).
- **Character Gallery:** Main cast (5) and supporting cast (4) profiles reusing `data/characters/characters.json` with portraits, age, course/role, personality, spoiler-free biography, post-ending reflection notes (unlocked only after ending completion), seen expressions, and linked unlocked CG shortcuts.
- **Music Gallery:** Dynamically lists only audio tracks actually present in `assets/music/` (currently 9 tracks), with Play/Pause, Stop, Previous/Next controls, live progress bar, volume slider, and automatic Main Menu BGM restoration on exit.
- **Memories Gallery:** Unified collection integrating General Story Memories (6 Prologue/Common milestones), Farah's Photography Memories (8), and Sofia's Journal Memories (8) with spoiler-free locked hints and full-screen artwork viewing.
- **Persistence:** Stored permanently in `user://meta.json` and merged safely when loading older save slots so collectibles are never lost.

---

# 9. VISUAL AND ART DIRECTION

## 9.1 Art Style
High-quality 2D anime artwork, detailed character illustrations, consistent character proportions, expressive facial variations, cinematic backgrounds, original CG artwork.

## 9.2 Character Sprites
Each main character requires: Neutral, Happy, Smiling, Angry, Sad, Surprised, Embarrassed, Crying, Serious (plus additional expressions as needed).

## 9.3 Background Artwork
University entrance, courtyard, academic corridors, classrooms, computer laboratory, medical faculty, library, cafeteria, dormitory, university lake, mamak restaurant, local café, shopping mall, Melaka town, beach, bus terminal, old academic building — with morning, afternoon, evening, night, and rainy weather variations.

## 9.4 CG Illustrations
Original CG illustrations for first meetings, important romantic moments, dates, festival scenes, route turning points, ending scenes, and epilogues. Do not reuse the same illustration for unrelated major scenes.

## 9.5 UI Design & Pixel Art Visual Identity (Phase 16)
Cohesive **Original Pixel Art UI** paired intentionally with crisp anime character illustrations, backgrounds, and CGs:
- **Official Colour Palette:** Dark Navy (`#172238`), Deep Navy (`#101827`), Warm Cream (`#F3E9D2`), Muted Gold (`#D6B66D`), Soft Blue (`#829CB8`), Muted Rose (`#C88F98`), Soft Grey (`#B5B5B5`).
- **Original Pixel Logos & Platform Icons:** `logo_main.png` (Main Menu), `logo_compact.png` (loading/transitions), `game_icon.png`, multi-res `windows_icon.ico`, and Android adaptive/launcher icons (`48..512`, `432×432`).
- **Typography (SIL OFL 1.1):** `Pixelify Sans` for UI headings, menu buttons, tabs, and nameplates; `Noto Sans` for effortless dialogue, narration, and choice readability across English and Bahasa Melayu.
- **Pixel Filtering Rules:** `TEXTURE_FILTER_NEAREST` on all 9-slice pixel frames, buttons, sliders, toggles, icons, and logos; `TEXTURE_FILTER_LINEAR` preserved on anime sprites, backgrounds, and CGs.

---

# 10. AUDIO DESIGN

## 10.1 Background Music
1. Main Menu Theme.
2. University Morning.
3. University Afternoon.
4. Cafeteria Comedy.
5. Friendship Theme.
6. Romantic Theme.
7. Aisyah Theme.
8. Nadia Theme.
9. Farah Theme.
10. Sofia Theme.
11. Emotional Piano.
12. Tragic Ending Theme.
13. Epilogue Theme.

## 10.2 Sound Effects
Button clicks, page transitions, footsteps, door opening, rain, thunder, classroom ambience, cafeteria ambience, phone notifications, camera shutter, keyboard typing, campus crowd.

## 10.3 Audio Requirements
Separate music and SFX volume, seamless music looping, smooth crossfade, fade-in and fade-out, no abrupt audio cuts, persistent volume settings, verified on Windows and Android builds.

---

# 11. TECHNICAL ARCHITECTURE

- **Engine:** Godot 4.x (GDScript), Mobile renderer compatible with Windows and Android.
- **Data-Driven Storytelling:** Keep story content separate from gameplay logic using JSON or Godot Resources.
- **Save Architecture:** Platform-appropriate persistent storage (`user://`), reliable serialization, save versioning, safe handling of missing/corrupted saves, save migration where needed.
- **Performance:** Lazy-load CGs and backgrounds, use suitable texture compression (ETC2/ASTC on Android, S3TC/BPTC on Windows), keep transitions smooth.

---

# 12. ACCESSIBILITY AND QUALITY OF LIFE

Adjustable text speed, instant text display, auto dialogue, skip read dialogue, dialogue history, multiple save slots, music volume, SFX volume, fullscreen and windowed mode on PC, touch-friendly Android UI, adjustable text size where practical, confirmation before deleting progression.

---

# 13. CONTENT AND PRODUCTION RULES

1. All characters must be original.
2. All artwork must be original or properly licensed.
3. No copyrighted anime characters or copied storylines.
4. Maintain consistent character designs.
5. Each heroine must receive sufficient character development.
6. Romance must develop naturally.
7. Comedy must not undermine serious story moments.
8. Tragedies must have proper narrative buildup.
9. Avoid graphic depictions of death or violence.
10. Each route must be independently understandable.
11. No route should require completion of another route.
12. Windows and Android must receive equivalent story content.
13. All major gameplay features must support both platforms.
14. No placeholder assets in the final release.
15. All dialogue must be proofread before release.

---

# 14. FINAL ACCEPTANCE CRITERIA

The game is considered complete when all menus, dialogue systems, choices/affection, save/load, Common Route, all four heroine routes, all four tragic endings, all four epilogues, CG/Character/Music galleries, persistent settings, Windows controls, Android touchscreen controls, UI scaling, and playable Windows + Android builds are verified end to end.

---

# 15. PROJECT IDENTITY

**THE LAST SEMESTER**

*Some stories are meant to be remembered, not continued.*

**A STARLESS STUDIO PRODUCTION**

Master GDD Version 1.1.
