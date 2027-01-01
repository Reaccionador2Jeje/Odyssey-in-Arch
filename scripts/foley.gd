extends RefCounted
# Short noise envelopes. Build once, never allocate samples in the gameplay loop.
static func make(kind:String)->AudioStreamWAV:
	var rng=RandomNumberGenerator.new()
	rng.seed=kind.hash()
	var wav=AudioStreamWAV.new()
	wav.mix_rate=16000
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	var seconds:float={"wind":3.0,"water":3.0,"cave":3.0,"steel":3.0,"impact":0.105,"hurt":0.18,"launch":0.18,"strike":0.14,"boss":0.65,"coin":0.115,"portal":0.57,"checkpoint":0.23,"secret":0.34}[kind]
	var samples := int(wav.mix_rate*seconds)
	var bytes:=PackedByteArray()
	bytes.resize(samples*2)
	var slow:=0.0
	var mid:=0.0
	for i in samples:
		var noise:=rng.randf_range(-1,1)
		mid=lerpf(mid,noise,0.34)
		slow=lerpf(slow,noise,0.045)
		var k:=float(i)/samples
		var t:=k*seconds
		var wave:=slow*2.1
		match kind:
			"water":wave=mid*0.55+slow*0.55
			"steel":wave=slow+0.16*sin(t*TAU*60)
			"cave":wave=slow*1.4+0.13*mid
			"impact":wave=mid*sin(PI*k)
			"strike":wave=(mid+0.55*sin(t*TAU*(168-62*k)))*exp(-5*k)
			"hurt":wave=(slow*2+0.4*sin(t*TAU*(175-54*k)))*exp(-3*k)
			"launch":wave=(mid+0.22*sin(t*TAU*(220+240*k)))*sin(k*PI)
			"boss":wave=(slow*2.5+0.36*sin(t*TAU*(86-29*k)))*exp(-3*k)
			"coin":wave=(sin(TAU*1390*t)+0.4*sin(TAU*1951*t))*0.38*exp(-5*k)
			"secret":wave=(mid*0.3+0.24*sin(t*TAU*(610+560*k)))*sin(k*PI)
			"checkpoint":wave=(mid*0.25+0.3*sin(TAU*580*t))*exp(-4*k)
			"portal":wave=(slow*2.4+0.17*sin(t*TAU*(360-145*k)))*sin(k*PI)
		if seconds>1:wave*=0.72-0.26*cos(TAU*k)
		var edge:=minf(1.0,minf(k,1-k)*80)
		bytes.encode_s16(i*2,int(clampf(wave*edge,-0.95,0.95)*30000))
	wav.data=bytes
	if seconds>1:
		wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wav.loop_end=samples
	return wav
