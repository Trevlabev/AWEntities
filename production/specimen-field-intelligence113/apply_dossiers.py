"""Apply authored specimen notes to the exact recoverable 60 records only.
Existing IDs, classifications, packets, relationships and disclosure gates are preserved.
Read the runtime field conditions, individual experiment catalog and actual family progression.
Usage: python production/specimen-field-intelligence113/apply_dossiers.py [project_root]
"""
import ast, copy, json, sys
from pathlib import Path
root=Path(sys.argv[1]) if len(sys.argv)>1 else Path('.')
p=root/'data/specimen-dossiers.json';d=json.loads(p.read_text());before=copy.deepcopy(d)
ref=json.loads((root/'data/reference.json').read_text())['entities'];families=json.loads((root/'data/family-progression.json').read_text())['families'];field=json.loads((root/'data/field-phenomena.json').read_text());experiments=json.loads((root/'data/interstice-experiments.json').read_text())['experiments'];script=(root/'scripts/EncounterPhenomena.gd').read_text()
req=ast.literal_eval(script.split('const REQUIREMENTS=',1)[1].split('\nconst READY_GUIDANCE=',1)[0]);anchor_line=script.split('static func guaranteed_anchor',1)[1].split('return {',1)[1].split('}.get',1)[0];anchors=ast.literal_eval('{'+anchor_line+'}');rows=[r.split('\t') for r in (root/'production/specimen-field-intelligence113/authoring.tsv').read_text().splitlines()];ids={i for packet in d['packets'] for i in packet['specimens']};assert len(rows)==len(ids)==60 and {r[0] for r in rows}==ids
for id,summary,proposal in rows:
    record=d['records'][id];entity=ref[id];passages=record['passages'];assert [q['unlock'] for q in passages[:4]]==['recovered','recovered','registered','registered']
    passages[0].update(heading='Specimen observations',text=summary,provenance='authored Directorate field intelligence; canonical registry and encounter profile')
    passages[1].update(heading='Proposed investigation',text=proposal,provenance='original proposed research question; not claimed completed')
    if id=='AWE-061':
        assessment='At the Twelve Pines payphone, this is direct exposure rather than a partner battle. Read the evidence: three voices repeat the same pause while the handset remains in the lobby. Ground the exposure, attune the return tone and anchor the physical origin. Seal only when the independent relations support it.'
    elif id=='AWE-101':
        assessment='At the Archive, this is direct exposure rather than a partner battle. The ground remains fixed while the aperture responds to your memories. Establish the intended Archive address, ground the exposure, attune the address and anchor the origin. Seal only when the independent relations agree; do not chase the image.'
    elif id=='AWE-064':
        assessment='The commissioned Channel Zero encounter cannot be bound. Resolve the carrier disturbance through the available evidence and combat actions. Registration through the realized Channelit lineage is a separate, legitimate route; do not confuse that individual with the hostile carrier incident.'
    elif id in ['AWE-039','AWE-110']:
        assessment='A commissioned boss encounter is resolved through its actual case conditions, not by treating the boss as an ordinary collectible. The registered form belongs to an individual partner and is available through the realized lineage.'
        if id in field:assessment+=' '+field[id]['reading']
    elif id in req:
        reading=field.get(id,{}).get('reading','');assessment=reading+'\n\n' if reading else ''
        assessment+='Preparation in the field-specific encounter: '+' '.join(x[1] for x in req[id])+' When these conditions are fulfilled, the matching recommendation is the '+anchors[id]+' anchor.'
    elif id in field:
        assessment=field[id]['reading']+' Use the actual encounter conditions; an observation alone does not establish binding readiness.'
    else:
        assessment='This registered form is studied through its actual observed responses and retained individual relationship, rather than assuming that its appearance alone determines containment.'
    experiment=experiments.get(id)
    if experiment:assessment+='\n\nInterstice study: '+experiment['action'].lower()+'. Offer the stimulus to this individual and document the response.'
    passages[2].update(heading='Registered field procedure',text=assessment,provenance='actual field profile, encounter readiness, direct exposure or Interstice action; no invented reward')
    lineage=families.get(entity['family'],{});forms=lineage.get('forms',[]);stage=forms.index(id) if id in forms else -1
    related=[ref[x]['name'] for x in forms if x!=id]
    if related:relation='Related known forms: '+', '.join(related)+'. '
    else:relation='No realized related form is recorded for this specimen in the current progression registry. '
    if 0<=stage<len(forms)-1:
        evidence=lineage['evidence'][stage];relation+='Level '+str(lineage['levels'][stage])+' is the minimum for manifestation into '+ref[forms[stage+1]]['name']+'. '
        if evidence:relation+=lineage['requirement_text'][evidence]+' The discovery must belong to this individual.'
        else:relation+='No additional individual study is required by the current progression profile.'
    elif stage>=0:relation+='This is the last realized form in the current lineage.'
    passages[3].update(heading='Lineage and manifestation',text=relation,provenance='actual family-progression authority; current realized forms and precise evidence requirements')
assert d.keys()==before.keys() and d['packets']==before['packets'] and len(d['records'])==151
for id,r in d['records'].items():
    old=before['records'][id]
    assert {k:v for k,v in r.items() if k!='passages'}=={k:v for k,v in old.items() if k!='passages'}
    if id not in ids:assert r==old
    assert [q['unlock'] for q in r['passages']]==[q['unlock'] for q in old['passages']]
p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n')
print('Updated sixty authored field files, preserved 91 future entries, all packet contents and disclosure gates.')
