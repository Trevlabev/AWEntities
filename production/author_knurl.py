"""Realize existing canonical Paradox family FAM-036; preserve all 151 IDs.
Run against untouched 0.181 extracted source; no parallel State/quest framework."""
from pathlib import Path
import json
r=Path(__file__).resolve().parents[1]
d=r/'data'
def load(name):return json.loads((d/(name+'.json')).read_text())
def save(name,obj):(d/(name+'.json')).write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')
ref=load('reference');families=load('family-progression');fields=load('field-phenomena');habitats=load('habitat-ecology');dossiers=load('specimen-dossiers')
assert len(ref['entities'])==151 and 'FAM-036' not in families['families']
for id,stats,classification,hint,ability,moves in [
 ('AWE-091',(38,10,17,16,13,8),'Exterior-interior continuity','The grain enters the inner face without crossing a seam. Observe its orbit. Negative stages become positive when it turns itself inside out.',('Reversible Shell','Guard is more effective while the inner surface faces outward.','guard'),['Contradict','Strike','Disrupt','Guard','Inside Out']),
 ('AWE-092',(51,13,21,23,18,10),'Continuous boundary anomaly','Its inner and outer faces share a single surface. A strengthened opponent risks having its stat stages reversed.',('Single Surface','Reduces damage from effective incoming affinities.','resist'),['Contradict','Hinge Snap','Strike','Disrupt','Guard','Inside Out','No Outside'])
]:
 e=ref['entities'][id];assert e['family']=='FAM-036'
 e.update(dict(zip(('hp','atk','def','sp','res','spd'),stats)));e['classification']=classification;e['hint']=hint
 u=ref['units'][id];u['hp']=u['maxHp']=stats[0];u['moves']=moves
 ref['abilities'][id]=dict(zip(('name','description','effect'),ability))
assert 'Inside Out' not in ref['moves'] and 'No Outside' not in ref['moves']
ref['moves']['Inside Out']={'type':'Paradox','kind':'support','power':0,'pp':7,'effect':'cleanse','stage_effect':'invert_negative'}
ref['moves']['No Outside']={'type':'Threshold','kind':'special','power':13,'pp':6,'accuracy':95,'effect':'pierce','stage_effect':'reverse'}
families['families']['FAM-036']={'forms':['AWE-091','AWE-092'],'levels':[15],'evidence':[''],'role':'Paradox boundary inversion / counter-fortification','status':'realized','starter':False,'growth':{'atk':1,'def':2,'sp':2,'res':1,'spd':1},'stage_moves':[['Inside Out'],['Inside Out','No Outside']],'specimen_requirements':{},'requirement_text':{}}
fields['AWE-091']={'visual':'orbit','behavior':'A small burl walks around the survey stake without turning its head. A notch on its outer grain reappears on the concave inner face. Neither surface crosses the edge.','reading':'The same wood grain is continuous on interior and exterior. The knot changes its own orientation, not the stake or your position.','prep':'observe','hint':'Stand still to compare the interior mark with the exterior. Its orbit settles after an independent observation.'}
fields['AWE-092']={'visual':'orbit','behavior':'Möbiform loops slowly around a weathered post. Through its open center you can see the post, and a moment later the side that should be hidden by itself. Its feet never cross the old boundary.','reading':'The opening has one continuous surface; both observations describe the same body. A stable witness does not have to choose between them.','prep':'observe','hint':'Watch its orbit before approaching. An ordinary battle and containment remain possible; no mandatory evidence gate.'}
def entry(id,weight,level):
 return {'species':id,'weight':weight,'requires_ready_asset':True,'name':ref['entities'][id]['name'],'asset_ready':True,'phenomenon_ready':True,'status':'eligible','level':level}
h=habitats['habitats'];a=h['alder_trail']
for e in a['entries']:
 if e['status']=='eligible':e['weight']={'AWE-067':32,'AWE-069':30,'AWE-068':12,'AWE-070':8}[e['species']]
a['entries'].append(entry('AWE-091',18,12))
assert 'alder_habitat' not in h
h['alder_habitat']={**{k:a[k] for k in ('min_steps','cooldown_steps','base_percent','increment_percent','max_percent')},'min_steps':12,'entries':[entry('AWE-091',52,13),entry('AWE-068',18,14),entry('AWE-070',18,14),entry('AWE-092',12,15)]}
# One grounded folio on the existing survey ledger, not two new items.
packet=next(p for p in dossiers['packets'] if p['id']=='research-packet-alder-habitat-fam-024')
assert not any(id in p['specimens'] for p in dossiers['packets'] for id in ('AWE-091','AWE-092'))
packet['specimens']+=['AWE-091','AWE-092'];packet['provenance']='Old orchard field ledger, weather and contradictory boundary supplement'
for id,observ,exp,field,line in [
 ('AWE-091','The surveyor marked a knot on the outer face of a fallen beam. The same mark was seen on its inside without the beam moving. A small moving burl was later seen making both orientations legible.','Apply a removable mark to one side of a sample and observe from two fixed positions. Never change both observation positions at once.','On the survey trail and in the old orchard, observe the orbit without following it. The recruit may contain it normally after an encounter. Inside Out clears a major condition and inverts its own negative stat stages.','Knurl can manifest into Möbiform at level 15 through ordinary progression. No separate ritual or unrecorded research requirement.'),
 ('AWE-092','The mature organism holds one grain surface through several visible folds. It approaches old boundary posts without crossing their recorded perimeter. No resident has been translated or displaced by this observation.','Keep a survey mark fixed and independently record the same surface through opposite apertures. Avoid assuming an open shape creates permission to traverse it.','Rare orchard resident. No Outside penetrates defense and reverses the opponent’s positive and negative stat stages. The result depends on actual stages, not an automatic status grant.','Mature form of Knurl; no further stage currently registered.')
]:
 rec=dossiers['records'][id];rec.update(classification=ref['entities'][id]['classification'],art_path='assets/sprites/'+id+'-front.png',actual_candidate_maps=['alder_trail','alder_habitat'] if id=='AWE-091' else ['alder_habitat'])
 rec['passages']=[{'heading':heading,'text':text,'unlock':unlock,'provenance':prov} for heading,text,unlock,prov in [('Field report',observ,'recovered','authored Alder observation; proposed dossier'),('Independent test',exp,'recovered','original proposed study, not claimed performed'),('Registered field procedure',field,'registered','native field and combat profile'),('Lineage and manifestation',line,'registered','native family progression')]]
# Keep earlier save IDs and encounter identities intact; only new modes and rows.
for name,obj in [('reference',ref),('family-progression',families),('field-phenomena',fields),('habitat-ecology',habitats),('specimen-dossiers',dossiers)]:save(name,obj)
p=r/'scripts/EntityProgression.gd';s=p.read_text();assert '"AWE-091"' not in s
s=s.replace('const SIGNATURES={','const SIGNATURES={"AWE-091":"Inside Out","AWE-092":"No Outside",',1);p.write_text(s)
print('FAM-036 realized, 151 species retained; legacy habitat rows unchanged; dossier on existing survey ledger.')
