# Native 0.116.1 qualification

- Native Steam Deck input: 18/18 (automatic profile, override, preserved custom mapping, title focus, case/map, field terminal, trigger rearm and persistence).
- Connected campaign: 1223/1223. Field input, handbook and presentation regressions passed.
- The older resonance-controls fixture tried to walk into an occupied NPC tile at reception; its corrected test selects a walkable unoccupied direction, proves manual input cancels the queued route, and passes all checks.
- Exact shared native PCK SHA-256: `19b25e2874ac072cefb1c8ff0abfa1e780eb8700cc2b3ee06281512bc35ebcda`.
- Windows full NSIS installer extracted native executable and PCK byte-for-byte. SHA-256: `4d5ed598ee20a4c5583e5f223e4057103e1d1746ca5dd6fe7898938e0d439d95`.
- macOS complete universal Intel/Apple Silicon app ZIP: valid Mach-O fat header, executable permissions, bundle metadata, ZIP CRC and PCK equivalence. SHA-256 `0372d0f0e645f88779ea3c46ea3e2ef7b018243bb22145b96abdcd6f3b919bf8`. Not notarized.
- Official Flatpak tooling generated the native package with app ID com.greenkappalabs.AWEntities and Freedesktop Platform 25.08. OSTree integrity 31/31; exact shared PCK. Native game successfully launched within actual Freedesktop runtime userspace via bwrap; complete managed sandbox launch blocked by cloud nested network-namespace permissions. One-time save migration: source intact and sandbox edits retained.
- Physical device testing outstanding; these are alpha native packages, not hardware certification. No changes to recipient's existing saves.
