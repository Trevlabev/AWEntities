"""Private data preparation for the two previously incomplete canonical families.
Apply only after the matching original sprites and morphs are ready and tested.
"""
from pathlib import Path
import json,sys
root=Path(sys.argv[1]); out=Path(sys.argv[2])
def load(n):return json.loads((root/n).read_text())
def write(n,obj):
 p=out/n;p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')
r=load('data/reference.json'); f=load('data/family-progression.json'); i=load('data/interstice-experiments.json'); t=load('data/synthesis/ethology-profiles.json')
families=[
 dict(family="FAM-017",forms=["AWE-049","AWE-050","AWE-051"],levels=[9,14],role="recursive timing / escalating repeat",moves=["Late Arrival","Second Before","Borrowed Second","Interval Fracture"],affinity="Temporal",effects=["repeat","repeat"],proofs=["replayed-second-study","recurro-interval-study"],criteria=["replay_observation","recurro_interval"],
  requirements=["In the Interstice, wait through Loopling’s second echo and document the same specimen’s response.","In the Interstice, offer Recurro two measured beats and record its returning interval."],
  evolved=[
   dict(v=[50,12,15,22,18,17],classification="Recurrence of interval",ability=["Return Cadence","Repeating an attack strengthens it as the previous interval returns.","repeat"],skill=["Borrowed Second","Temporal",18,"special","repeat",6],experiment=["recurro-interval-study","OFFER TWO MEASURED BEATS","Recurro holds its tail still for the first beat. A second ring returns before your hand moves. When you pause, both echoes resolve into one calm breath.",5,"pulse","pulse",7.1,3.1,"Two offset movements gradually settle on the same beat."]),
   dict(v=[63,18,22,29,24,22],classification="Closed causal recurrence",ability=["Self-Returning Moment","A repeated attack strengthens as its earlier resolution returns.","repeat"],skill=["Interval Fracture","Temporal",23,"special","repeat",4],experiment=["ourochron-closed-interval-study","WAIT AT THE CLOSED INTERVAL","Ourochron’s trailing image returns to the beginning of your gesture. You wait instead of repeating it. The ring slowly closes, then opens on its own time.",6,"pulse","pulse",8.4,3.0,"The larger temporal ring closes, pauses, then begins again."])
  ]),
 dict(family="FAM-019",forms=["AWE-055","AWE-056","AWE-057"],levels=[9,14],role="contradictory durability / disruption",moves=["Contradict","Exception Clause","False Premise","Ontic Exception"],affinity="Paradox",effects=["suppress","pierce"],proofs=["contradictory-reflection-study","erratick-surface-study"],criteria=["mutual_reflection","erratick_surface"],
  requirements=["In the Interstice, offer Misfit two contradictory reflections and document the same specimen’s response.","In the Interstice, let Erratick examine two incompatible surfaces and record its chosen orientation."],
  evolved=[
   dict(v=[54,15,20,21,16,12],classification="Sustained incompatible properties",ability=["Irreconcilable Shell","Super-effective incoming damage is reduced as its contradictory surfaces shift.","resist"],skill=["False Premise","Paradox",17,"special","suppress",6],experiment=["erratick-surface-study","OFFER TWO INCOMPATIBLE SURFACES","Erratick brushes the smooth panel, then the rough one. One shell remains smooth while the other grows new ridges. Neither response wins; it waits for you to accept both.",5,"facet","facet",8.0,3.2,"The shell tilts through two incompatible textures without losing its shape."]),
   dict(v=[67,21,27,28,22,16],classification="Self-sustaining contradiction",ability=["Unresolved Form","Super-effective incoming damage is reduced without erasing either surface.","resist"],skill=["Ontic Exception","Paradox",23,"special","pierce",4],experiment=["contradict-mutual-condition-study","LEAVE BOTH CONDITIONS IN PLACE","Contradict turns through two impossible angles and keeps both supported. You do not force a choice. Its eyes blink in succession; it settles in the space between your hands.",6,"facet","facet",9.0,3.0,"Opposed body surfaces move through incompatible orientations and return together."])
  ])]
for fam in families:
 forms=fam['forms']; base=r['entities'][forms[0]]
 f['families'][fam['family']]={'forms':forms,'levels':fam['levels'],'evidence':fam['criteria'],'role':fam['role'],'status':'realized','starter':False,'growth':{'atk':1,'def':1,'sp':1,'res':1,'spd':1},'stage_moves':[[fam['moves'][0]],fam['moves'][:3],fam['moves'][:]],'requirement_text':dict(zip(fam['criteria'],fam['requirements'])),'native_base_hp_progression':True,'specimen_requirements':{key:{'species':forms[n],'discovery':fam['proofs'][n]} for n,key in enumerate(fam['criteria'])}}
 for n,e in enumerate(fam['evolved'],1):
  id=forms[n]; entity=r['entities'][id]
  assert entity['family']==fam['family'] and entity['stage']==n
  entity.update(dict(zip(['hp','atk','def','sp','res','spd'],e['v'])))
  entity['classification']=e['classification'];entity['protocol']=base['protocol'];entity['hint']=fam['requirements'][n-1]
  name,desc,effect=e['ability'];r['abilities'][id]={'name':name,'description':desc,'effect':effect}
  name,aff,power,kind,effect,pp=e['skill'];r['moves'][name]={'type':aff,'power':power,'kind':kind,'effect':effect,'pp':pp}
  moves=[fam['moves'][0],fam['moves'][1],"Disrupt","Guard"]+fam['moves'][2:n+2]
  r['units'][id]={'id':id,'level':5,'hp':entity['hp'],'maxHp':entity['hp'],'xp':0,'moves':moves,'pp':{}}
  exp,act,resp,gain,motion,mode,cycle,amp,ambient=e['experiment']
  i['experiments'][id]={'id':exp,'zone':'autonomous','action':act,'response':resp,'gain':gain,'motion':motion}
  t['profiles'][id]={'name':entity['name'],'zone':'autonomous','mode':mode,'cycle':cycle,'amplitude':amp,'ambient':ambient,'canonical_experiment':exp}
for n,obj in [('data/reference.json',r),('data/family-progression.json',f),('data/interstice-experiments.json',i),('data/synthesis/ethology-profiles.json',t)]:write(n,obj)
print('Private authored preparation for', ', '.join(r['entities'][n]['name'] for fam in families for n in fam['forms'][1:]),'— artwork and runtime validation pending.')
