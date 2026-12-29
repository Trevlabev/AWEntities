# ARRIVAL 0.59 — progressive browser startup
The exact source retains all original 0.58 assets. Native packaged game is still monolithic and requires no browser gate. Web startup fetches the verified title core first (about 11 MB plus the 32 MB Godot WASM), opens actual game title, then stages the remaining 435 MB media in the background with real byte progress. New Investigation, Continue and import commit cannot run until verified media has mounted. Settings and record export remain usable. Failure leaves saved cases untouched; retry reuses validated immutable parts where cached. No new infrastructure, no remote state or alternate campaign authority.

Production tool commands (paths explicit):
- split_pck.py FULL.pck SPLIT_DIR
- generate media patch using production/extend_web_release.py against a copy of 0.58 Docs; preserve original immutable inputs. Use a progressive manifest describing title and media.
- build_progressive_web.py MEDIA_TRANSPORT OUTPUT_DIR SPLIT_DIR/title-core.pck FULL.pck LEGACY_DOCS
- Verify all immutable part hashes, reconstruct title and media independently, compare member hashes across native full and both split packs, and qualify the actual browser. The native full PCK retains all assets and the same save schema.

The new engine adapter version is hash-addressed. It uses Emscripten's existing MEMFS ownership only for index.pck and /game-media.pck to avoid duplicate large buffers; ordinary file writes and persistent save handling unchanged. Future releases must regenerate both title and deferred media as needed; do not use the monolithic extension generator to replace the progressive root directly.

Keep 0.58 COHERENCE as rollback. Physical Windows installer/playthrough and actual consumer hardware acceptance are distinct from Godot native and Chromium testing.
