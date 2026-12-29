from pathlib import Path
import json,re
r=Path(__file__).parent;lines=(r/'02_CONTEXTUAL_DIALOGUE.txt').read_text().splitlines()
role={'VALE':'vale','MERCER':'officer','RHEA':'rhea','JUNE':'june','MARA':'mara','NOOR':'occupant','INEZ':'inez','CAL':'cal'}
names={'VALE':'INSTRUCTOR VALE','MERCER':'ADRIAN MERCER','RHEA':'AGENT RHEA','JUNE':'JUNE','MARA':'MARA','NOOR':'NOOR','INEZ':'INEZ','CAL':'CAL'}
points={'VALE':['briefing','training'],'MERCER':['deploy'],'RHEA':['rival','rhea-field','rhea-closing','rhea-thirteen','rhea-midpoint'],'JUNE':['return-june','realm-june-return'],'MARA':['clerk'],'NOOR':['occupant'],'INEZ':['inez'],'CAL':['cal']}
guards=[
 'orientation_predeploy','base_whisplet','base_motif','base_facet','starter_evolved','astral_return','switch_examined','reunited','debriefed','always','always',
 'intro','before_motel','blackout','certified','reunited','always','always','always',
 'before_motel','resolved','astral_return','debriefed',
 'debriefed','reunited','reunited',
 'guests_missing','resolved','protected','resolved','resolved','resolved','resolved']
rows=[]
for i,l in enumerate(lines):
 if not re.match(r'^(VALE|MERCER|RHEA|JUNE|MARA|NOOR|INEZ|CAL) \|',l):continue
 npc,semantic,policy,topic=map(str.strip,l.split('|'));g=guards[len(rows)]
 stem=f'{role[npc]}_{g}';n=sum(1 for q in rows if q['id']==stem or q['id'].startswith(stem+'_'));sid=stem+('_'+str(n+1) if n else '')
 policy={'once':'once','once per family':'once','once per evolution':'evolution','once per incident':'blackout','repeat on request':'topic','topic':'topic','rotating':'greeting'}[policy]
 if (npc,topic) in [('JUNE','Recovery'),('NOOR','Radio'),('CAL','Recording')]:policy='once' # don't repeatedly prompt traumatic disclosures
 text=lines[i+1]
 rows.append({'id':sid,'role':role[npc],'points':points[npc],'guard':g,'label':topic,'policy':policy,'pages':[{'speaker':names[npc],'role':role[npc],'text':text,'pose':'talk','expression':'neutral'}]})
assert len(rows)==33 and len({q['id'] for q in rows})==len(rows)
# First Operations introduction is already the leading page of the canonical first assignment.
intro=next(q for q in rows if q['guard']=='intro');rows.remove(intro)
# Keep the founder's new authored conversation as one optional encounter; partner
# pose assets are existing, guest sprites are only displayed during this conversation.
for idx in ['A','B']:
 start=next(i for i,l in enumerate(lines) if l.startswith('JOINT SCENE '+idx))
 page=[]
 for l in lines[start+1:]:
  if not l.strip():break
  who,text=l.split(':',1);who=who.strip()
  page.append({'speaker':names[who],'role':role[who],'text':text.strip(),'pose':'talk','expression':'neutral'})
 rows.append({'id':'joint_'+idx.lower(),'role':'vale' if idx=='A' else 'officer','points':['training'] if idx=='A' else ['deploy'],'guard':'joint_lab' if idx=='A' else 'debriefed','label':'Talk with Mercer' if idx=='A' else 'Talk with Vale','policy':'once','guest':'officer' if idx=='A' else 'vale','pages':page})
# Optional exchanges are framed as overheard conversational jokes, not new report facts.
ambient_points={'Personnel':['register'],'Research':['training'],'Operations':['deploy'],'Maintenance':['training']}
for l in lines:
 if not re.match(r'^(Personnel|Research|Operations|Maintenance):',l):continue
 who,rest=l.split(':',1);p=[]
 for i,part in enumerate(rest.split(' / ')):
  p.append({'speaker':who.upper()+' EMPLOYEE '+('ONE' if i%2==0 else 'TWO'),'role':'','text':part.strip(),'pose':'talk'})
 rows.append({'id':'ambient_'+who.lower(),'role':'ambient','points':ambient_points[who],'guard':'ambient_reception' if who=='Personnel' else 'ambient_lab' if who in ['Research','Maintenance'] else 'ambient_operations','label':'Overhear '+who.lower()+' staff','policy':'topic','pages':p})
# Vale's reunion line addresses June directly, so it appears only after the
# mandatory debrief, through June in Operations with Vale's visiting sprite.
for x in rows:
 if x['id']=='vale_reunited':
  x['points']=['return-june','realm-june-return'];x['guard']='debriefed';x['guest']='vale';x['label']="Vale's examination"
(r/'integration/data/personhood-dialogue.json').write_text(json.dumps({'schema':1,'source':'HUMANITY III authored contextual supplement, current 062 semantic binding','intro':intro,'topics':rows},ensure_ascii=False,indent=2)+'\n')
print('Context topics',len(rows),'pages',sum(len(x['pages']) for x in rows),'intro separate')
