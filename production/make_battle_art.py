"""Original, deterministic battle-interface vector assets; no external art."""
from pathlib import Path
p=Path(__file__).resolve().parents[1]/'assets/ui'
p.mkdir(parents=True,exist_ok=True)
def svg(name,w,h,body):
 (p/(name+'.svg')).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w*2}" height="{h*2}" viewBox="0 0 {w} {h}">{body}</svg>')
def plate(name,w,h,accent='#bdac73',background='#132229'):
 body=f'''<defs><linearGradient id="metal" x1="0" y1="0" x2="0" y2="1"><stop stop-color="{background}"/><stop offset="1" stop-color="#0b141d"/></linearGradient></defs><path d="M0 9L10 0H{w-9}L{w} 9V{h-8}L{w-8} {h}H8L0 {h-8}Z" fill="url(#metal)" fill-opacity=".98" stroke="#788985" stroke-width=".7"/><path d="M1 10L11 1H{w-11}" fill="none" stroke="{accent}" stroke-width="1.4"/><path d="M{w-22} {h-3}h13l6-6" fill="none" stroke="{accent}" stroke-width="1.2"/><path d="M4 13v{max(3,h-26)}" stroke="{accent}" stroke-width="2"/><path d="M12 {h-4}H{w-29}" stroke="#5b7775" stroke-width=".5" opacity=".8"/>'''
 svg(name,w,h,body)
plate('enemy-telemetry',220,65,'#e48f7d','#2d2429')
plate('ally-telemetry',216,51,'#a7d9b6','#172e2c')
plate('incident-header',480,24,'#e5b987','#17242d')
plate('command-deck',480,100,'#c8b27b','#1e2d32')
plate('containment-deck',480,116,'#93dbc2','#102e2c')
plate('result-plate',454,246,'#b3e5bf','#101e25')
# Original equipment symbols: no font glyph dependency and no franchise assets.
icons={
 'technique':'<path d="M7 22L27 6 23 16 26 17 6 30 10 20Z"/>',
 'protocol':'<circle cx="18" cy="18" r="12"/><path d="M18 4v28M4 18h28M9 9l18 18M27 9L9 27"/>',
 'bind':'<path d="M18 3L31 18 18 33 5 18Z"/><path d="M18 9L25 18 18 27 11 18Z"/>',
 'party':'<circle cx="12" cy="10" r="5"/><circle cx="25" cy="13" r="4"/><path d="M4 30c0-9 16-9 16 0M20 30c0-6 13-6 13 0"/>',
 'dossier':'<path d="M8 4h14l6 6v22H8Z M22 4v7h6 M12 16h12M12 21h12M12 26h8"/>',
 'withdraw':'<path d="M29 7H16v22h13M20 18H4m7-7-7 7 7 7"/>',
 'back':'<path d="M27 18H8m10-10L8 18l10 10"/>',
 'standard':'<path d="M18 3L30 12v12L18 33 6 24V12Z"/><circle cx="18" cy="18" r="5"/>',
 'harmonic':'<path d="M6 24L18 4 30 24Z M10 14h16L18 31Z"/><circle cx="18" cy="18" r="3"/>',
 'isolation':'<rect x="5" y="5" width="26" height="26" rx="4"/><path d="M10 18h16M18 10v16"/><circle cx="18" cy="18" r="8"/>',
 'dimensional':'<path d="M18 3L31 18 18 33 5 18Z M18 9L25 18 18 27 11 18Z M18 3v30"/>',
 'material':'<path d="M18 3L31 10v16l-13 7L5 26V10Z M5 10l13 8 13-8M18 18v15"/>'
}
for n,b in icons.items():
 svg('icon-'+n,36,36,f'<g stroke="#c9dfcb" stroke-width="2.1" fill="none" stroke-linecap="round" stroke-linejoin="round">{b}</g>')
ticks=''
import math
for i in range(48):
 a=i*math.tau/48; r1=66 if i%4 else 60; r2=70
 ticks+=f'<path d="M{80+math.cos(a)*r1:.2f} {80+math.sin(a)*r1:.2f}L{80+math.cos(a)*r2:.2f} {80+math.sin(a)*r2:.2f}" stroke="#94e3cc" stroke-width="{1.2 if i%4==0 else .6}"/>'
svg('containment-reticle',160,160,f'<g fill="none" opacity=".78"><circle cx="80" cy="80" r="65" stroke="#90e3c8" stroke-width="1.1" stroke-dasharray="30 8 6 8"/><circle cx="80" cy="80" r="52" stroke="#70bba8" stroke-width=".8" stroke-dasharray="3 5"/><path d="M80 8v18M80 134v18M8 80h18M134 80h18" stroke="#d7e6bd" stroke-width="1.4"/>{ticks}</g>')
