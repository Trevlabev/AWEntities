"""Founder-directed dialogue revision; preserve page counts, scene beats and choice IDs."""
import json
from pathlib import Path
D=Path(__file__).resolve().parents[1]/'data'
def load(n):return json.loads((D/(n+'.json')).read_text())
def save(n,j):(D/(n+'.json')).write_text(json.dumps(j,ensure_ascii=False,indent=2)+'\n')
def pages(rows,lines):
 assert len(rows)==len(lines)
 for p,t in zip(rows,lines):p['text']=t
j=load('opening')
for p,t in zip(j,["A new recruit has been assigned to the Bureau.","Your bus arrives outside the Directorate. It's your first day.","Last night Mara called for help from Twelve Pines Motel.","Inez, Cal and Noor never came down for breakfast.","You have one hour before your first field assignment."]):p['line']=t
save('opening',j)
j=load('orientation-prologue')
pages(j['opening'],[
"You're in June's seat. Sorry. She was supposed to start with you. She disappeared from yesterday's Astral test.",
"Before we begin, if that telephone rings, leave it on the hook. It hasn't had a cord for years.",
"The telephone rings. The lights go out. For a moment, the door is gone.",
"Vale? The station says boarding. Which door takes me back to the training room?",
"That's my voice. I didn't make that call.",
"Vale? The hallway just disappeared. Recruit, are you all right?",
"Stay with me. I can still see the exit. We'll get you out of here.",
"Check the handset. If someone answers, don't give them your name. Then we'll decide what to do."])
j['choices']['ground']['found']="You check the evacuation notice and count everyone, including Rhea at the door. The second exit disappears. Tell Vale."
pages(j['choices']['ground']['resolution'],["There are three of us. Thank you. I thought I'd lost another recruit.","I'm glad you checked. I wasn't sure I was really back in the room.","The lights are steady now. Head east to the lab. I'll tell the technician about that station call."])
j['choices']['ground']['rival']="You kept calm when the hallway vanished. Let's see how we do in a proper training match."
j['choices']['trace']['found']="The rope has an extra place in the queue. A tag reads PLEASE WAIT FOR THE PERSON AHEAD. A woman breathes, then the telephone goes quiet. Tell Vale."
pages(j['choices']['trace']['resolution'],["June was standing right there yesterday. If she's calling us, we need to find her.","I heard it too. I don't think we should give up on her.","Go east to the lab. I'll ask Field Operations to check the call."])
j['choices']['trace']['rival']="You heard that voice too. Good. I'm glad somebody else did. Ready for a training match?"
save('orientation-prologue',j)
j=load('assignment-briefing')
pages(j['pages'],["Mara at Twelve Pines called us at midnight. Three guests are missing. Her register lists twelve rooms, but a key marked thirteen keeps coming back.",
"The radio is copying the guests' voices and asking her to open doors. She knows it isn't them.",
"Speak to Mara, look at her register and check the corridor radio. Find out whether the guests are safe before you try to contain anything.",
"I'll check the road. Meet me outside. Mara has been on her own all night.",
"Your partner is ready. Stillwater is east. The new door north leads to Expeditions. If you want to help find June, speak to the technician there."])
save('assignment-briefing',j)
j=load('rhea-midpoint')
j['opening']=["I heard Cal's voice on the radio. The hallway gets shorter each time it plays.","Inez, Cal and Noor could still be in there. We can't risk letting anyone else walk into this.","I'll block the entrance if you want. But do you think we should leave the door alone until we find out what's behind it?"]
for k,ls,boss in [('secure',["I'll keep everyone else out of the corridor. You find the guests.","Take your partner with you. Call me if you need help."],"Rhea has cleared the corridor. Stop the transmitter without closing the shelter."),('understand',["All right. I'll wait here. Find out what the room is doing before we touch it.","If the radio starts again, get away from the door. I'll be here."],"Rhea is waiting near the entrance. Find out what the radio is doing."),('uncertain',["I'll keep the corridor clear and leave the door alone.","Go ahead. I'll be right here if the hallway changes again."],"Rhea has secured the corridor. The door is untouched.")]:
 j['choices'][k]['reply']=ls;j['choices'][k]['boss']=boss
save('rhea-midpoint',j)
j=load('climax-convergence')
pages(j['opening'],["That's Cal's voice. Look, Noor is moving away from the radio.","The room keeps shutting its door when the radio speaks. It may be holding the signal outside. Let's check the things we found in their rooms.","The transmitter is carrying a signal called Channel Zero. Stop the carrier. Keep the room intact."])
pages(j['closing'],["Mara called me. She's finally turned off the desk lamp. Noor says they're going to talk about leaving tomorrow.","I wish we'd known sooner. I nearly had the corridor sealed with all three of them inside."])
j['responses']['wrong']['reply']="The radio really was dangerous. I should have listened to Mara about the room."
j['responses']['figured']['reply']="With their help. If we hadn't spoken to them, I don't think we'd have found the right answer."
j['responses']['sent']['reply']="Maybe. Next time, let's read the briefing and then ask the people who were there."
for o in j['options']:
 o['report']={'secure':"You shut off the carrier and kept the guests' room safe. They can choose when to leave.",'monitor':"The guests agreed to monitoring. Ask their permission before you enter.",'protect':"The guests asked to keep the refuge. Nobody may reopen it without their invitation."}[o['id']]
 o['witness']={'secure':"We can finally sleep. Tomorrow I'll ask Inez and Cal when they want to leave.",'monitor':"I'll tell you if the radio starts again. Tomorrow I want to call my mother.",'protect':"We can stay tonight? Thank you. Tomorrow we'll ask Mara to help us leave."}[o['id']]
save('climax-convergence',j)
j=load('attachment-trial')
j['prompt']="Place Inez's postcard in the outer pocket of her suitcase. Leave the room and come back. See if the card is still there."
pages(j['pages'],["The bus ticket stayed inside. The postcard came back to the table.","Inez was writing to her sister. Maybe the room keeps giving her another chance to finish the letter.","The room returns the postcard, but not the ticket. Talk to Inez before drawing a conclusion."])
save('attachment-trial',j)
j=load('recording-trial')
j['prompt']="The television has no power. Try silence or say something aloud and see what it plays."
pages(j['filed'],["Cal's trying to tell Inez he didn't leave. The speaker repeats his apology even when nobody talks.","I'd like to hear it from Cal himself. Let's find him.","The recording repeats Cal's old words. It cannot tell us what he wants today."])
save('recording-trial',j)
j=load('antechamber');j['prompt']="Noor's paper bird names three guests. Breakfast is laid out for them. Leave their places undisturbed and see if the doorway opens."
pages(j['memoryPages'],["Inside is a table for three. A note says, 'When we're ready, we'll ask Mara to come with us.'","Inez has stopped asking about the bus. Cal has stopped apologizing. I miss the world outside. I don't think the room knows that.","The three guests planned to leave together. Speak to Noor before moving them."]);save('antechamber',j)
j=load('rhea-personal')
j['opening']=["Training's over. Everyone behind the glass has gone.","Can I ask why you joined? You don't have to tell me if you'd rather not.","My brother went missing for six hours. Everybody told me to wait. I joined because I couldn't stand waiting any longer."]
j['choices']['curiosity']['reply']="I get it. I still have questions about my brother. Let's make sure the people we talk to get a chance to ask theirs."
j['choices']['help']['reply']="Me too. Sometimes I rush in when I should ask somebody what they need. Don't let me do that."
j['choices']['experience']['reply']="You don't owe me the details. We can talk about it another time if you want."
j['choices']['ambition']['reply']="I want them to trust us with real decisions too. I hope we earn it."
j['choices']['uncertain']['reply']="Fair enough. Some days I still wonder if I'm in the right job."
save('rhea-personal',j)
j=load('reference')
d=j['dialogue']
d['reception:register']['message']="Here's your badge. Orientation is through the east door. Vale is waiting."
d['reception:poster']['message']="Missing recruit: June. Last seen in the expedition chamber before yesterday's test. Please contact Vale."
pages(d['motel:clerk']['pages'],["Oh, thank God. Inez, Cal and Noor were here last night. I've been putting their cups out all morning.","They heard their own voices on the radio. They were terrified to go upstairs. I gave them the only key left: thirteen. We don't have a room thirteen.","Please find them. The register is here and the radio is in the corridor. If you need to test the spare key, use the empty dish. Please leave the guests' doors alone."])
pages(d['thirteen:occupant']['pages'],["I heard my own voice outside the door. Then it called me the name my mother used. I nearly let it in. This room has been protecting us.","Inez can't sleep. Cal won't touch a telephone. We want to leave, but the radio won't stop calling us.","That little creature guarded the door while we slept. Can you turn off the radio without tearing down the room?"])
pages(d['thirteen:benediction']['pages'],["I built the transmitter to let the guests call for help. It worked for about an hour. Then something began using their voices.","Please stop what's on the transmitter. Inez and Cal are still inside the room. Don't take the room away from them."])
d['hall:doorClue']['message']="The unnumbered door keeps vanishing. Speak to Mara and check the register and corridor radio first."
d['hall:broadcastClue']['message']="The radio is copying the guests' voices. The extra door appeared after the broadcasts began. Could the room be protecting them?"
d['operations:certify']['message']="Find the missing guests at Twelve Pines and come back to tell us what happened."
save('reference',j)
j=load('witness-interviews')
j['clerk']['topics']['people']['lines'][1]="Cal used to bring Noor a cup of tea when she worked late. I miss the sound of them talking at the desk."
j['inez']['topics']['future']['lines']=["I want to send the card when I'm ready. Could you ask the others if they've seen my sister's address?","I miss going outside. I think I'd like to take a bus with Cal when this is over."]
j['cal']['topics']['silence']['lines']=["Thanks. I haven't heard quiet like that in days.","I'll ask Inez if she wants to hear the tape when we get out. If she says no, I'll put it away."]
save('witness-interviews',j)
