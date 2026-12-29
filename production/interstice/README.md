# VESTIBULE spatial production
Original editable Blender production sources are preserved in the private checkpoint, not the public runtime pack.
Run map_design.py, render_floor.py, render_props.py in one directory. Use:
  blender -b -t 6 --python render_floor.py
  blender -b -t 6 --python render_props.py
The floor camera is exactly registered to 29 x 23 canonical logical cells, at 48 source pixels per 24 logical grid unit.
Render outputs are first-party layered stone/bronze/nickel/light assets. Import the optimized derivate floor-interstice.webp
and transparent ics-*.png files under assets/world/dressing. Regenerate only the new native scene via
  godot --headless --path . -s production/build_maps.gd -- interstice
The reference map record in data/reference.json is the gameplay authority. Decorative geometry must not create gameplay
collision, change traversal, or resolve story outcomes. State owns projection, stable specimen identities, discovery
records, exchange, original position and save validation. Keep the Blend files and original renders in the private archive.
