extends SceneTree
# Render the actual Godot Vorbis playback object in bounded offline chunks.
# No PCM output is written or retained. Human musical audition remains separate.
const CHUNK=8192
const ONE_SHOTS=preload("res://scripts/MusicPolicy.gd").ONE_SHOTS
var failures=0
func check(ok:bool,msg:String):
	if not ok:failures+=1;push_error("FAIL "+msg)
func _initialize():call_deferred("run")
# Compare two actual playback objects starting at the same pre-EOF seek:
# the nonloop decoder gives the exact returned sample boundary, independent
# of the coarse playback-position reporting. No new music is derived/saved.
func seam_witness(original:AudioStreamOggVorbis,offset:float,key:String)->Dictionary:
	var looped=original.duplicate();looped.loop=true;looped.loop_offset=offset
	var linear=original.duplicate();linear.loop=false
	var a=looped.instantiate_playback();var b=linear.instantiate_playback()
	a.start(original.get_length()-.25);b.start(original.get_length()-.25)
	var looping=a.mix_audio(1.0,24000);var once=b.mix_audio(1.0,24000)
	var boundary=once.size()
	check(boundary>400 and boundary+400<looping.size(),key+" native seam reference boundary valid")
	var prefix_error=0.0
	for i in range(maxi(0,boundary-32)):
		var d=looping[i]-once[i]
		prefix_error=maxf(prefix_error,maxf(abs(d.x),abs(d.y)))
	var seam_peak=0.0;var reference=[]
	for i in range(maxi(1,boundary-400),mini(looping.size(),boundary+400)):
		var d=looping[i]-looping[i-1];var delta=maxf(abs(d.x),abs(d.y))
		if abs(i-boundary)<=8:seam_peak=maxf(seam_peak,delta)
		else:reference.append(delta)
	reference.sort()
	var q99=float(reference[floori(reference.size()*.99)]) if not reference.is_empty() else 0.0
	check(prefix_error<.000001,key+" pre-seam native loop/nonloop identical")
	check(seam_peak<=maxf(.02,q99*2.0),key+" objective native adjacent-sample seam continuity")
	a.stop();b.stop()
	return {"boundaryFrame":boundary,"preSeamMaximumDifference":prefix_error,"nativeSeamWindowPeak":seam_peak,"local99thAdjacentDelta":q99,"threshold":maxf(.02,q99*2.0),"humanMusicalAudition":"pending"}
func run():
	var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://data/soundtrack-manifest.json"))
	var rate=AudioServer.get_mix_rate()
	var records=[]
	for row in manifest:
		var key=str(row.key)
		var path="res://assets/music/"+key+".ogg"
		if not ResourceLoader.exists(path):continue
		var original=load(path)
		check(original is AudioStreamOggVorbis,key+" actual Vorbis source")
		check(FileAccess.get_sha256(path)==str(row.sha256),key+" exact approved derivative SHA")
		var stream=original.duplicate()
		var enabled=bool(row.loop.get("enabled",false))
		var start=float(row.loop.get("startSec",0.0))
		var finish=float(row.loop.get("endSec",0.0)) if enabled else stream.get_length()
		var duration=stream.get_length()
		check(abs(duration-finish)<=1.0/48000.0,key+" native EOF matches measured endpoint within one source sample")
		check(enabled==not ONE_SHOTS.has(key),key+" manifest / event loop agreement")
		stream.loop=enabled
		if enabled:stream.loop_offset=start
		var play=stream.instantiate_playback()
		play.start(start if enabled else 0.0)
		var period=duration-start
		var limit=int(ceil(period*rate*(4.0 if enabled else 1.0)))+CHUNK*5
		var frames=0
		var wraps=[]
		var energy=0.0
		var count=0
		var maximum=0.0
		var nonfinite=0
		while frames<limit:
			var prior_wrap=play.get_loop_count()
			var prior_pos=play.get_playback_position()
			var samples=play.mix_audio(1.0,CHUNK)
			if samples.is_empty():break
			frames+=samples.size()
			for i in range(0,samples.size(),64):
				var v=samples[i]
				if not is_finite(v.x) or not is_finite(v.y):nonfinite+=1
				else:
					energy+=v.length_squared()
					maximum=maxf(maximum,maxf(abs(v.x),abs(v.y)))
					count+=1
			var loop_count=play.get_loop_count()
			if loop_count>prior_wrap:
				# Capture numeric adjacent-delta witness across the decoder's
				# wrap chunk. This is not a perceptual loop-seam audition.
				var window_peak=0.0
				for i in range(1,samples.size()):
					var d=samples[i]-samples[i-1]
					window_peak=maxf(window_peak,maxf(abs(d.x),abs(d.y)))
				var return_position=play.get_playback_position()
				wraps.append({"loop":loop_count,"frame":frames,"positionBeforeChunk":prior_pos,"positionAfterChunk":return_position,"wrapChunkPeakDelta":window_peak})
				check(loop_count==prior_wrap+1,key+" one decoder loop per bounded chunk")
				check(return_position>=start-.03 and return_position<=start+float(CHUNK)/rate+.07,key+" correct native loop return offset")
				if loop_count>=4:break
			if not enabled and not play.is_playing():break
		var rms=sqrt(energy/maxi(1,count*2))
		check(nonfinite==0 and rms>.00001,key+" non-silent finite native decoder output")
		if enabled:
			check(wraps.size()==4 and play.get_loop_count()==4,key+" three complete native cycles after initial wrap")
			for i in range(1,wraps.size()):
				var measured=float(wraps[i].frame-wraps[i-1].frame)/rate
				check(abs(measured-period)<2.0*CHUNK/rate+.05,key+" measured full loop interval matches manifest")
		else:
			check(not play.is_playing() and play.get_loop_count()==0,key+" one-shot naturally completes without looping")
			check(abs(float(frames)/rate-duration)<2.0*CHUNK/rate+.05,key+" native event duration")
		var seam=seam_witness(original,start,key) if enabled else {}
		records.append({"key":key,"audioId":row.id,"sourceSHA256":row.sha256,"loop":enabled,"mixRate":rate,"sourceDuration":duration,"manifestEndpoint":finish,"loopStart":start,"renderedFrames":frames,"wraps":wraps,"completeCyclesAfterInitialWrap":maxi(0,wraps.size()-1),"sampledRMS":rms,"sampledMaxMagnitude":maximum,"nonfiniteSampleCount":nonfinite,"nativeSeam":seam})
		print("DECODER ",JSON.stringify(records[-1]))
		play.stop()
	check(records.size()==28,"all 22 prior exact assets plus six founder-supplied KINESIS derivatives covered")
	print("MUSIC NATIVE DECODER FAILURES ",failures," TRACKS ",records.size())
	quit(1 if failures else 0)
