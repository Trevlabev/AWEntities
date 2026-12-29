from pathlib import Path
import json
def read(n):return json.load(open('data/'+n+'.json'))
def write(n,x):Path('data/'+n+'.json').write_text(json.dumps(x,indent=2,ensure_ascii=False)+'\n')
r=read('reference');h=read('habitat-ecology');f=read('field-phenomena')
rows=[
 dict(id='AWE-031',map='reservoir',level=5,aff='Telekinetic',sig='Mass Shift',other='Gravity Fold',classification='Gravitational displacement',stats=[40,15,17,10,12,7],ability='Grounded Mass',desc='Guard reduces additional incoming damage.',ef='guard',visual='orbit',prep='scan',behavior='Small stones rise from the wet floor, circle the creature, then drop without a sound.',reading='The stones fall toward Pebblift instead of the floor. Its field is stable if a partner remains braced.',hint='Scan Field, then Guard. Use a Standard anchor.',protocol='Environmental'),
 dict(id='AWE-043',map='listening_gorge',level=6,aff='Paranatural',sig='Cryptid Rush',other='Unseen Witness',classification='Anticipatory imprint',stats=[32,16,9,10,12,18],ability='Premature Trace',desc='Its advance footprint cushions the first incoming attack.',ef='first',visual='future',prep='observe',behavior='A trail of pale pawprints appears seconds before a small creature steps over them.',reading='The impressions are predictive rather than tracks. Watch its approach, then defend rather than attack.',hint='Observe, then Guard. Use a Standard anchor.',protocol='Appeasement'),
 dict(id='AWE-049',map='astral_archive',level=8,aff='Temporal',sig='Late Arrival',other='Second Before',classification='Recursive manifestation',stats=[38,9,11,17,14,14],ability='Returning Instant',desc='Repeating the previous attack strengthens it.',ef='repeat',visual='ring',prep='observe',behavior='A translucent echo follows the creature, briefly moving before the living body.',reading='Repeating a stable signal gives both images the same timing. A new signal breaks the cycle.',hint='Observe, then repeat Reconcile twice. Use a Standard anchor.',protocol='Recursion'),
 dict(id='AWE-055',map='dark_signal_house',level=10,aff='Paradox',sig='Contradict',other='Exception Clause',classification='Mutable contradiction',stats=[42,11,16,17,12,9],ability='Contradictory Surface',desc='Super-effective incoming damage is reduced.',ef='resist',visual='aperture',prep='scan',behavior='Misfit’s plates alternate between hard mineral and flexible tissue without changing their outline.',reading='When both properties are identified, a stable resonance followed by suppression prevents the next revision.',hint='Scan Field, Reconcile, then Disrupt. Use a Standard anchor.',protocol='Synchronization'),
]
for a in rows:
 id=a['id'];mp=a['map'];e=r['entities'][id];stats=a['stats']
 e.update(dict(zip(['hp','atk','def','sp','res','spd'],stats)));e.update(classification=a['classification'],protocol=a['protocol'],hint=a['hint'])
 r['units'][id].update(hp=stats[0],maxHp=stats[0],moves=[a['sig'],a['other'],'Disrupt','Guard'])
 r['abilities'][id]={'name':a['ability'],'description':a['desc'],'effect':a['ef']}
 f[id]={k:a[k] for k in ['visual','behavior','reading','prep','hint']}
 r['primary'][a['aff']]=a['sig']
 entry={'species':id,'weight':100,'requires_ready_asset':True,'name':e['name'],'asset_ready':True,'phenomenon_ready':True,'status':'eligible','level':a['level']}
 if mp in h['habitats']:
  if not any(i['species']==id for i in h['habitats'][mp]['entries']):h['habitats'][mp]['entries'].append(entry)
 else:h['habitats'][mp]={'min_steps':6,'cooldown_steps':12,'base_percent':12,'increment_percent':4,'max_percent':45,'entries':[entry]}
write('reference',r);write('field-phenomena',f)
h['source']+=' Four affinity ecology: original Pebblift, Bristlet, Loopling and Misfit.';write('habitat-ecology',h)
