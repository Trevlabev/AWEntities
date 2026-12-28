# Project GENESIS – ORC-01–15 visual authority

These original first-party vector masters establish the authoritative **presentation metadata**, not a duplicate combat ruleset.
The 15 ordered gameplay identifiers and all 225 relationships still reside in `data/reference.json`. `BattleRules.effectiveness` is shared by actual resolution and forecasts. Neutral and Procedure are existing non-ORC mechanisms, and Unknown is never silently mapped to Paranatural.

## Source and regeneration

- `assets/ui/affinities/svg/`: 15 normalized 64×64 SVG masters, 15 each monochrome, dark, light and micro variants.
- `data/affinity-presentation.json`: precise canonical IDs, names, ORC labels, colors, ontology, semantic motion descriptions, resource references and provenance.
- `scripts/AffinityPresentation.gd`: resource cache, contrast-safe projection, separate dual-affinity badges and read-only rule forecasting.
- Run `python production/author_orc_glyphs.py` from the project root with Python, Pillow and Inkscape to regenerate 105 transparent PNG sizes (16–256) plus transparent master atlas, labeled/monochrome/light and small-scale sheets. 
- Run `python production/qualify_orc_assets.py` (requires NumPy) to validate all geometry, raster alpha, palette contrast, shape uniqueness and generate grayscale/protanopia/deuteranopia/tritanopia proof sheets. Production derivatives are archived separately rather than packaged in the game.

## Runtime integration

Combat telemetry, immediate technique cards, detailed techniques, protocol, analysis, switching, binding and confirmed specimen, party/reserve, partner profile, initial compatibility, manifestation, registry with affinity filter, and the ORC field reference. Battle forecasts display the actual single or dual factor separately from identity colors and do not represent total damage. Operational/advanced modes retain the existing research threshold. Unknown registry entries do not match known-affinity filters. Basic neutral and support techniques retain generic action iconography, not invented ORC identities. Existing direct action behavior, full protocol gates and companion state remain authoritative. All 15 original glyphs have geometry-specific bounded motion accents for ordinary fallback trajectories; existing bespoke signature animations remain the priority.

## Limits

No action-resolution, balance, save schema or type changes. Multiple simultaneous targets and accuracy mechanics are not supplied by the existing runtime; the currently active opponent is the only forecast target. Full human accessibility certification, physical controller/Windows qualification and unfamiliar-player creative acceptance remain distinct gates. Affinity colors and symbols do not replace labels. Future actual environmental/signage integration should follow authored clue requirements rather than scattering decorative glyphs.
