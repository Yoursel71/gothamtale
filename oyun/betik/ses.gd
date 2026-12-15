extends Node
## Adlandirilmis ses yuvalari: res://ses/<ad>.ogg|wav|mp3. Dosya yoksa sessiz gecer.
const Bak := ["ogg", "wav", "mp3"]
var muzik := AudioStreamPlayer.new()
var sakin := AudioStreamPlayer.new()      # giris ve ilk menu: kucuk sakin dongu
var bogaz: AudioEffectLowPassFilter
var bog_t: Tween
const PATLAMA := 1.26                     # muzik_savas icinde asil muzigin patladigi an; dongu de buraya doner
func _ready() -> void:
	for ad in ["Muzik", "Levy"]:
		if AudioServer.get_bus_index(ad) < 0:
			AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, ad)
			var i := AudioServer.bus_count - 1
			if ad == "Muzik": AudioServer.add_bus_effect(i, AudioEffectLowPassFilter.new())
	bogaz = AudioServer.get_bus_effect(AudioServer.get_bus_index("Muzik"), 0)
	bogaz.cutoff_hz = 650.0
	for m in [muzik, sakin]: m.playback_type = AudioServer.PLAYBACK_TYPE_STREAM      # tarayicida bogulma efekti icin
	muzik.bus = "Muzik"; add_child(muzik); add_child(sakin)
	muzik.stream = _dongu("muzik_savas", PATLAMA); sakin.stream = _dongu("muzik_sakin", 0.0)
	muzik.volume_db = -3.0; sakin.volume_db = 2.0
func bul(ad: String) -> AudioStream:
	for b in Bak:
		var y := "res://ses/%s.%s" % [ad, b]
		if ResourceLoader.exists(y): return load(y)
	return null
## Bir anin birden cok kaydi olabilir: ad, ad_1, ad_2 ... Rastgele biri calar, ust uste ayni gelmez.
var son_cesit := {}
var sus_t := 0.0      # Levy'nin sozunun bittigi an
var bekle_no := 0
var saat := 0.0
var levy_sus := false      # Stockfish dovusunde Levy yok
func _process(d: float) -> void: saat += d
## Levy sozunu bitirene kadar bekler (yazi sesin onune gecmesin).
func soz_bitsin() -> void:
	while saat < sus_t - 0.2: await get_tree().process_frame
var _ces := {}      # ad -> {kayit adi: ses}: diskte her seferinde aranmaz
func _cesit(ad: String) -> AudioStream:
	if not _ces.has(ad):
		var y := {}
		for s in [ad] + range(1, 13).map(func(i): return "%s_%d" % [ad, i]):
			var b := bul(s); if b: y[s] = b
		_ces[ad] = y
	var l: Array = _ces[ad].keys()
	if l.size() > 1: l.erase(son_cesit.get(ad, ""))
	if l.is_empty(): return null
	son_cesit[ad] = l.pick_random()
	return _ces[ad][son_cesit[ad]]
func cal(ad: String, perde := 1.0) -> void:
	var s := _cesit(ad)
	if not s: return
	var levy := "levy_" in ad
	if levy_sus and ad.begins_with("levy_") and not ad.begins_with("levy_mac_"): return      # levy_mac_*: Levy maci anlatir
	if levy:      # tek agiz: susup nefes almadan yeni replik baslamaz. Onemsizler atlanir, onemliler sirasini bekler
		var simdi := saat
		if simdi < sus_t + (2.5 if ad in ["levy_hasar", "levy_saldiri"] else 0.0):
			if ad in ["levy_hasar", "levy_saldiri"]: return
			bekle_no += 1; var no := bekle_no
			await get_tree().create_timer(sus_t - simdi).timeout
			if no != bekle_no: return      # arada daha yeni bir onemli replik geldi
			simdi = saat
		sus_t = simdi + s.get_length() + 0.35
	if levy and OS.has_environment("GE_SES"): print("ses %.2f-%.2f %s" % [saat, saat + s.get_length(), son_cesit[ad]])
	var p := AudioStreamPlayer.new(); p.stream = s; p.pitch_scale = perde
	if levy: p.volume_db = 1.0
	p.bus = "Levy" if ad.begins_with("levy_") else "Master"
	add_child(p); p.finished.connect(p.queue_free); p.play()
func _dongu(ad: String, bas: float) -> AudioStream:
	var s := bul(ad)
	if s and "loop" in s: s.loop = true; s.loop_offset = bas
	return s
func sakin_baslat() -> void:
	if muzik.playing or (sakin.playing and calan == "" and not (sakin_t and sakin_t.is_running())): return
	_calar("", "muzik_sakin", 2.0)
## Hikayenin muzikleri (muzik/muzik_yap.py): hikaye, david, sloane, ruben, magnus, levy, son. Ayni parca caliyorsa kesilmez.
var calan := ""; var sakin_t: Tween
func calgi(ad: String, db := -8.0) -> void:
	if not (calan == ad and sakin.playing and not (sakin_t and sakin_t.is_running())): _calar(ad, "muzik_" + ad, db)
func _calar(ad: String, dosya: String, db: float) -> void:
	if sakin_t: sakin_t.kill()
	calan = ad; sakin.stream = _dongu(dosya, 0.0); sakin.pitch_scale = 1.0; sakin.volume_db = db
	if sakin.stream: sakin.play()
## Parca yavaslar ya da hizlanir (plak gibi); sure sonunda durur mu
func perde(h: float, sure: float, dur := false) -> void:
	if sakin_t: sakin_t.kill()
	sakin_t = create_tween(); sakin_t.tween_property(sakin, "pitch_scale", h, sure)
	if dur: sakin_t.tween_callback(func(): sakin.stop(); calan = "")
func kis(sure: float) -> void:
	if sakin_t: sakin_t.kill()
	sakin_t = create_tween(); sakin_t.tween_property(sakin, "volume_db", -50.0, sure); sakin_t.tween_callback(func(): sakin.stop(); calan = "")
## Konusma bitti: sakin dongu kesilir, tam sessizlik.
func sus() -> void:
	kis(0.06)
## Muzigin sert basladigi yer, bir anda ve bogulmadan.
func patlat() -> void:
	if muzik.playing or not muzik.stream: return
	bogaz.cutoff_hz = 20000.0; muzik.play(PATLAMA)
## Olunce muzik kesilmez: suyun altindan gelir gibi bogulur.
func olum() -> void:
	bog_t = create_tween(); var t := bog_t; t.tween_property(bogaz, "cutoff_hz", 260.0, 0.35).set_trans(Tween.TRANS_EXPO)
	t.parallel().tween_property(muzik, "volume_db", 1.0, 0.35)
## Fischer diriltince: bogukluk bir anda kalkar.
func canlan() -> void:
	if bog_t: bog_t.kill()
	bogaz.cutoff_hz = 20000.0; muzik.volume_db = -3.0
	if muzik.stream and not muzik.playing: muzik.play(PATLAMA)
## Final: ana muzik kesilir, biraz sessizlikten sonra bastaki sakin dongu doner.
func bitir() -> void: muzik.stop()
func sustur() -> void:
	if sakin_t: sakin_t.kill()
	muzik.stop(); sakin.stop(); calan = ""
