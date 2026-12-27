# RESONANCE Wave II production
Run the audio production scripts from a dedicated private folder containing
`masters/`, `source-inventory.json`, and the `AWEntities-Godot/` project.
Dependencies: Python/NumPy/SciPy, FFmpeg/FFprobe with Vorbis encoder.
The scripts process the actual studio-provided original WAV recordings; never
fetch or invent music. The original Drive recordings and hashes are retained
in the private production audit archive. Do not distribute its master paths
or Drive IDs. prepare_wave2.py creates semantic Ogg derivatives and objective
loop candidates; refine_astral_seam.py adjusts Paracausal's candidate by less
than 12 ms for a cleaner decoded boundary. The private audio audit contains
unassigned and future cues. AWE-OST-011 remains reserved as instructed;
AWE-OST-020 supplies the current Astral exploration theme. AWE-OST-008 and
024 remain unassigned absent unambiguous originals. No claims about
subjective audible quality, definitive tempo or vocal content without audition.

## Post-0.20 private music lifecycle qualification
The release baseline is 309f70b5d23fa864f2a532404a63fc22581af39f. The
candidate preserves all 20 exact Ogg derivatives and changes no game data.
A separately committed same-cue manifestation restarts that event's music;
regional music remains continuous while focus-paused, and a stopped one-shot
can no longer leave a stale playback claim. Existing mute and gain apply to
restarts. The export presets exclude production/packaging-only data and the
editable-source manifest, which must not appear inside the runtime pack.

`tests/music_director_ui.gd`, `tests/music_lifecycle_qa.gd` and
`tests/music_native_decoder_qa.gd` cover actual Godot playback, matching
source packet sequences and mixed signal, natural cue completion and regional
resume, and the second committed manifestation. The offline native decoder
qualification exercises all 16 looping tracks through four boundaries (three
complete repeated cycles), and all four nonlooping cues. Numerical seam and
signal checks are not subjective auditory acceptance. AWE-OST-008/024 remain
unassigned; binding uses the existing success SFX rather than another music
cue. AWE-OST-011 remains held. This is a private candidate, not a published
release or a Windows hardware acceptance claim.
