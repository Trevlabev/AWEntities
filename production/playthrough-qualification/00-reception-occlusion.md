# Observed playthrough regression — access to June's mail
Actual baseline 0.156 fresh continuous recording, clips around reception. The operator repeatedly triggered Nadia's personnel conversation while trying to inspect the mandatory mail shelf. The visible prompt and overhanging NPC were hard to distinguish.

Source reconciliation:
- Canonical reference map reception: mail (2,4) [story-quality-misdirected-mail], Nadia patrol [2,8]→[2,7]→[2,6]→[2,5]. Upon registration, Nadia's routine chooses the end station (2,5), immediately in front of the shelf.
- DirectorateStaff.legal_cell reserves the exact point cell but not its necessary approach/visible occlusion; so occupancy itself is not contradictory. Existing legal approach from other sides may exist, but ordinary click/facing selection is confusing.
- Main.field_pick_cell uses pixel opacity and selects nearest sprite center, and native state routing picks authoritative cell. Avoid changing the global selection rule without testing other overlapping props and portals.
- Candidate correction: use a deliberately recessed short alternate two-to-three-cell Nadia circuit while the required observation is missing, ending at (2,7) or a verified other station. Keep optional topics reachable and validate claimed save state, map layout, native staff routine invalidation and pointer/keyboard. Once the mail is observed, permit original routine, walking there rather than teleporting. Also test existing saves and old quests.
- Candidate correction to presentation: a distinguishable mandatory objective marker/label that does not compete with NPC selection. Do not add another floating clutter container.

This is an observed usability issue with source-level causal evidence, not a completed fix. The exact current release candidate 0.157 is frozen for visual and package qualification; apply in the next increment after it is qualified.

## Isolated candidate and causal test
Candidate narrows Nadia's workstation patrol by a single legal cell, from (2,5) to (2,6); all native points and authored dialogue remain unchanged. An actual fresh progression, navigation, staff conversation and mail recovery produced 17/17 native checks. In a genuine registered save/reload, at the original workstation the native pointer-picker selected Nadia on 4 of 142 opaque mail-sprite samples (138/142 correct), directly reproducing the reported friction. On the candidate station it independently selected the mail on all 142/142 samples. The patched project is isolated; canonical source, exact 0.157 package and continuous 0.156 playthrough remain unchanged.

Before release, integrate in the next coherent increment; validate the actual player path and staff animation in field, preserve saved cases, and update release documentation.
