# AWEntities web startup memory and transport

Trigger: 14:06 UTC live 0.57 reached the Godot loading splash but cloud Chromium's renderer crashed; subsequent navigation remained unstable. The exact exported pack is valid. This is a browser transport/memory candidate, not a gameplay or asset change.

The previous code inflates a 358 MB literal, repeatedly combines extension layers, then streams the output to a separate Godot preload buffer, which is then copied to MEMFS. The new scatter loader verifies small immutable source parts once, decompresses layers as streams, distributes bytes to their original output ranges, and passes the exact final ArrayBuffer to Godot. The narrow, versioned engine-JS adapter takes ownership of the exact initial PCK buffer using the generated Emscripten MEMFS canOwn path. Other FS writes, save handling, game state, imported textures, music, and cinematics remain unchanged. The page reports actual verified download bytes, not simulated progress.

Rebuild from a legacy Pages directory:
```
python production/web-resilience/build_boot.py <old-docs> <new-docs>
node production/web-resilience/test-scatter.mjs <new-docs>
```
The generator creates versioned pack/engine JS, changes HTML and SHA manifest; all original immutable chunks remain available. Future extension builds must retain the referenced versioned engine-loader in the manifest. Publish only verified exact builds. Original Godot engine JS remains intact for prior releases.

Native pack contents are unchanged; byte-for-byte Node reconstruction tests against the authoritative release manifest are required. Measure browser boot and gameplay separately. Physical Windows performance and low-end mobile browser cold boot are not certified.
