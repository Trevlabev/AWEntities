# CONDUIT — AWEntities native producer (candidate)

Source baseline: published AWEntities 0.116.0-alpha, commit 38183b0deb168124ae8e19aeb791f3f833971fa5; landing-page-only follow-up 5d5496aa8c220c121dc36f5b6090200a0b8eec4c. This change does not alter the canonical entity/affinity registry or publish a KappaDex installer.

## Creator setup

On desktop AWEntities, from title Settings or Field Terminal → Display, open **KappaLink / Local Game Sharing** and select Enable. The game saves the preference on the same computer; the feed appears after the running case's first successful native save. Launch KappaDex's CONDUIT-capable receiver. The receiver independently controls any broadcast/publication. The game does not launch a stream, open a network listener, send input, read KappaDex storage or require an import. Use Disconnect to stop the feed; returning to title, changing case, or exiting retires its session. Browser builds have no sharing controls. Native feed access is local, same OS account; POSIX feed and preferences are owner read/write, Windows relies on AppData ACLs.

## Discovery

File basename: `kappalink-conduit-v1.json`. Godot default user directory for config/name `AWEntities: IRREGULAR` is sanitized to `AWEntities- IRREGULAR` (confirmed on Godot 4.8 Linux).

- Windows: `%APPDATA%\Godot\app_userdata\AWEntities- IRREGULAR\kappalink-conduit-v1.json`
- Linux: `${XDG_DATA_HOME:-$HOME/.local/share}/godot/app_userdata/AWEntities- IRREGULAR/kappalink-conduit-v1.json`
- macOS: `~/Library/Application Support/Godot/app_userdata/AWEntities- IRREGULAR/kappalink-conduit-v1.json`

The path is not the raw save. All writes use a complete, flushed, session-unique temp file, then replace the feed via native rename. A fresh competing session is not overwritten; a crashed producer becomes stale and a receiver should disconnect after six seconds. Live feed heartbeat is nominally one second, including idle activity. It only republishes the last committed projection. The latest batch remains at the same sequence during a heartbeat; this is never a new event. Do not infer a gameplay event from sequence gaps or missing entities; reconcile silently.

## Envelope and persistence

```text
protocol: "conduit/1"
game: "awentities"
gameVersion: application/config/version
catalogVersion: "0.116.0-alpha" (fixed to actual registry shipped with KappaDex)
saveId: 32 lowercase cryptorandom hex digits; case-owned, durable
sessionId: 32 lowercase cryptorandom hex digits; external feed lifetime
sequence: 0 for silent baseline, then +1 per distinct committed projection
observedAt: Unix epoch milliseconds, updated on heartbeat
location: canonical data.maps[map].name (never player text)
roster: [{instanceId:"ICS-00000001",entityId:"AWE-004",placement:"party",slot:0,level:5,hp:100}]
events: [{eventId:"<saveId>:<sessionId>:<sequence>:<index>",kind:"starter",instanceId:"ICS-00000001",entityId:"AWE-004"}]
```

- Every roster row originates from the actual State party/reserve arrays. Native specimen IDs are preserved through evolution, deposit, exchange and save migration. Reserve rows use placement `containment` and null slot; party slots 0–5. Duplicate species remain independent individuals. No fabricated new identities. `hp` is the integer 0–100 normalized vitality derived from validated native current/max HP.
- Roster-related events always describe the current specimen placement and current entity. Evolution includes `previousEntityId` from the prior committed projection. New acquisitions include binding directly into containment when party is full. Partner swaps emit committed movement for both members.
- Successful (not bound/withdrawn/defeated) battles produce explicit native victory serials; boss reveal follows committed entry into designated canonical boss combat. These non-roster events use null instance and canonical opponent entity ID, not a roster-member ID. Successful bound artifacts and cross-domain transitions use null instance and entity. Return Switch success is recognized from its actual native ritual receipt state; its later readiness does not replay the ritual. Location is sufficient context for optional realm cues. Narrative dialogue, research history, player-entered names, path and raw save are not in the feed.
- Native save schema remains 1. Optional validated `case.conduit` contains the stable save ID, revision, victory serial and last committed receipt batch. Older saves are staged then migrated and their original bytes retained as `.pre-conduit` on first upgrade. Corrupt added metadata is rejected rather than silently replaced. Stage event receipts before writing the native case, then expose only after successful atomic rename. Failed save restores metadata and leaves feed unchanged. Failed feed write cannot invalidate an already successful native save, and can retry its exact committed envelope.
- A newly enabled session/new case/load/import starts silent. Restoring a prior record with the same save ID cannot replay historical effects; it creates a fresh session. Losing a specimen from the projection or a discontinuous victory serial establishes another silent baseline. The receiver must still apply stale/version/case/sequence validation, trusted source, dirty-draft, publication, reduced-motion and spoiler policy.

Bounds: 2 MiB serialized file, 1,500 roster rows, 128 event rows, party max six. Projection overflow deliberately pauses sharing without modifying native gameplay. If several committed projection batches outrun a reader, a sequence gap implies silent resync rather than reconstructing lost effects.

## Qualification

Run the native scripts using a disposable separate data directory. The continuous journey generates the real earned fixtures used by the CONDUIT test, including the Motif evolution-ready case, carrier choice, Return Switch and actual native branch data:

```sh
export XDG_DATA_HOME=/tmp/awe-conduit-qualification-data
export XDG_CACHE_HOME=/tmp/awe-conduit-qualification-cache
mkdir -p "$XDG_DATA_HOME" "$XDG_CACHE_HOME"
godot --headless --path . --script tests/field-continuity-full-journey.gd
godot --headless --path . --script tests/conduit_telemetry_qa.gd
# Separate test profile: actual Main title and in-game consent controls.
XDG_DATA_HOME=/tmp/awe-conduit-ui-qualification godot --headless --path . --script tests/conduit_settings_ui.gd
```

The test writes `conduit-qa-evidence.json` containing ordered sanitized snapshots from synthetic disposable runs. It uses actual player route and gameplay calls for onboarding, binding, training, containment, exchange, progression and branch outcomes. Controlled repeated native encounters are explicitly test setups, not claims of authored ecology. Do not publish raw test case files. Cross-product KappaDex consumer, native Windows/macOS file-replacement behavior, physical broadcasts and hardware remain separate gates.
