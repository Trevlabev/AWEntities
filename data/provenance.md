# AWEntities: IRREGULAR — production provenance
Original first-party artwork, code and fictional content by GreenKappa Labs, including AI-assisted asset production. The runtime soundtrack is credited to RESONANCE — GreenKappa Labs; founder authorized public redistribution within the AWEntities demo on December 26, 2026. The source masters are retained in the private studio archive. The supplied tracks are the basis of the game-ready Ogg recordings, not rearrangements of existing commercial game music. No separate redistribution license is asserted.
Original ROMs, private production masters, account references and internal development files are not distributed.
Godot engine copyright and MIT license notices are included.

Wave II/II-A: original studio-provided RESONANCE recordings only, technical source qualification and loop continuity evidence retained in production/audio. Pending or alias candidates have no runtime file in this distribution. Human musical audition may remain pending.

Project RESONANCE: original binding instrument sound effects generated deterministically by production/sfx/produce_binding_feedback.py; no melody or third-party samples. SHA-256 and source provenance recorded in assets/sfx/manifest.json. The missing RESONANCE AWE-OST-008 remains pending; the effects do not substitute for that composition.

### Recruit Character Creator (0.31)
First-party original GreenKappa Labs recruit portrait atlas generated for this project using the existing original Rhea portrait as art-direction reference; source SHA-256 74e94e90c1c84455b9e9679f3bd5016da6fa960e67d9f551274d72cd40634c3a, original source preserved in the studio archive. Eight portraits were cropped and manually region-masked by the reproducible production/recruit/author_recruit.py pipeline. Matching directional sprite heads are original authored pixel-art derivatives on the existing studio walk-cycle bodies; palette masks and cosmetic details are authored derivatives. Runtime derivatives only in assets/recruit; production review sheet excluded from distributed runtime. See data/recruit-appearance.json for manifest, palette reference colors and frame conventions.

### Field Arena Art
Four original AI-assisted GreenKappa Labs battle stage paintings for existing Compatibility Lab, Access Road, Logging Cut and Listening Gorge; source atlas preserved privately. Authored game-ready crops match the native 5:3 stage and keep actor placement unobstructed. See data/field-arena-manifest.json for per-asset source/runtime hashes and production/arenas/prepare_field_arenas.py for derivation. No external visual assets or music were added.

### Full-resolution recruit walking art
The earlier 32×48 experimental custom sprite derivatives were replaced. All 128 walking frames are stored at the original 128×192 native frame resolution with a consistent foot anchor. Base 0 preserves the existing original 16 frame textures pixel-for-pixel. Seven other looks use original, individually painted matching full-body idle and stride views (three authored directions, reflected right view; alternating lower-body step derivatives). Matching palette and detail masks are aligned to the full-resolution art, not resized low-resolution masks. Four AI-assisted source atlases are privately archived by SHA-256 and derived through production/recruit/author_hires_sprites.py. Portrait artwork remains unchanged.

Three original starter entity families received twelve hand-drawn-style, AI-assisted anatomical anticipation and action pose textures (front and rear). These retain existing creature identities and are selected only by the presentation of a canonical battle action. Static original artwork and reduced-motion behavior remain intact. See data/starter-action-art.json and production/arenas/prepare_starter_poses.py.

### Evidence and expressive portraits
Original first-party AI-assisted art for the three existing field supplies and six already-defined case records, plus nine expression variants of the existing Rhea, Mara and June portraits. No new case facts or rewards are depicted. Inspection is gated by saved discovery state and uses the complete original evidence text. Mood changes are explicitly authored on existing scene beats; no inferred microphone, identity, or mechanical state. Source master SHA-256 and derivatives are recorded in data/evidence-expression-art.json.

### Full-resolution witness sprites
Twelve independently painted idle, talk, step and concern poses for June, Inez and Cal, plus three map idle derivatives, replace the inconsistent 64px-wide older resources. Each native 144×200 pose is cropped from an original AI-assisted GreenKappa Labs master, with consistent feet and same role/wardrobe. Existing SceneEventDirector and ActorPoseLibrary consume these actual assets; no story data, collision, or gameplay behavior is changed. See data/witness-full-resolution-art.json and production/actors/prepare_witness_poses.py.

### Road entity action art
Sixteen original first-party illustrated poses for existing playable and encounter species Scribbit, Sporelet, Wispup and Staticub (front/back, anticipation/action), reusing canonical sprite identities and actual battle action presentation. Source crop and output digests recorded in data/road-action-art.json. Existing independent mechanical phenomena and idle artwork remain unchanged.

### Dead Air narrative realization (0.50)
Original AI-assisted GreenKappa Labs rendered props: the disconnected forestry radio with active/quiet material states, shift ledger and private copy, plus Lena's two expressive portraits and two consistent full-body actor poses. Both source atlases are privately archived; exact runtime derivatives and SHA-256 hashes are recorded in data/dead-air-art-manifest.json. This original content replaces prior generic radio and incorrectly assigned survey signage for the new investigation. The sources are excluded from distributed runtime.

### Four affinity ecology (0.51 candidate)
Original AI-assisted GreenKappa Labs creature artwork for Pebblift, Bristlet, Loopling and Misfit. Two source atlases, twelve authored full-body poses and four icon derivatives, not franchise sprite assets. Runtime manifest records master and derivative hashes and exact crop rectangles. Production reconstruction scripts are in production/four-affinities; private source atlases are archived separately. Front attack poses are authored; rear action uses the native morphology-specific deformation rather than an invented separate painting. The evolved forms are not enabled until their own artwork is made.
