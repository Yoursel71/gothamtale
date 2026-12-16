extends Node2D
## Hikayenin ilk dort dovusu (14.12.2026): David kale, Sloane fil, Ruben at, Magnus freestyle + vezir. Duzen Levy dovusuyle ayni
## ama her sey DUZ: titreme, yamuk cizgi, bukulen tas yok (kullanici + Miraz). Rakibe ozel her sey KIM sozlugunde.
## David dugmeleri sirayla ogretir. Her rakip yenilebilir ya da MERCY ile beraberlige razi edilebilir.
const Ciz = preload("res://betik/ciz.gd")
const KARE := 24.0; const BOY := Vector2(192, 120); const ORTA := Vector2(302, 116)      # 8x5 kare
const CERCEVE := Color8(150, 144, 144); const TURUNCU := Color8(214, 118, 28); const SARI := Color8(255, 232, 70); const BEYAZ := Color8(240, 230, 230); const SOLUK := Color8(84, 76, 76); const KIZIL := Color(1, 0.12, 0.10)
const DUGME := ["FIGHT", "ACT", "ITEM", "MERCY", "DEFEND"]
const UYARI0 := 0.62; const HIZ := 400.0      # seridin suresi, kalenin hizi
const HIZLAR := {"b": 300.0, "q": 380.0, "r": 420.0}; const ZIPLA := 0.26
const AT := [Vector2i(1, 2), Vector2i(2, 1), Vector2i(-1, 2), Vector2i(-2, 1), Vector2i(1, -2), Vector2i(2, -1), Vector2i(-1, -2), Vector2i(-2, -1)]
const EK := {"david": [0.0, 0.0, 0.0], "sloane": [0.0, 0.0, 0.0], "ruben": [0.0, 0.0, 0.0], "magnus": [0.0, 0.0, 0.0], "arkadas": [0.0, 0.0, 0.0]}      # dalga basina ek saldiri olasiligi (zorluga gore)
const EK_TAS := ["s", "u", "b", "n", "q", "2b", "T", "E", "C"]
const YENI := ["lift", "acik", "renk", "acmaz", "iz", "ziplat", "zug", "yildiz"]      # kocun kendi kurali: ustune ek saldiri binmez
const ONE := [0.0, 0.7, 1.0]; const AT_BEK := [0.75, 0.66, 0.6]      # atin sana gore onune nisan almasi, ikinci ziplayista uyari payi (zorluga gore)
## Easy, Medium, Hard (Miraz: kolayda daha cok can ve sifa)
const ZORLUK := [{"can": 60, "vur": 6, "uy": 1.05, "hiz": 1.0, "tempo": 1.0, "su": 30}, {"can": 40, "vur": 8, "uy": 0.9, "hiz": 1.0, "tempo": 1.0, "su": 20}, {"can": 30, "vur": 10, "uy": 0.85, "hiz": 1.1, "tempo": 1.05, "su": 14}]      # Levy dovusune yakin olsun: insan hizindaki bot saldiri basina ~1 kez vurulsun
## dalga: [saniye, ad]. Kale: s sahin satiri, u sutunu, S/U tek bosluklu duvar. Fil: b, 2b cift, B duvardan seker. P: kurtarilacak piyon.
## At: n uc, N bes ziplayis, C catal (inip butun L karelerine birden atlar); H sapka, uyarilar soluklasir. 4b: dort fil caprazdan sana. Vezir: q, Q. F: freestyle, karisik son yatay sirayla saldirir.
const KIM := {
	"david": {"ad": "DAVID", "can": 90, "x": 422.0, "bilgi": ["* DAVID: ATK 8  DEF 5\n* Your first coach. Very patient."],
		"yari": ["* David: \"Okay. No more easy ones.\"", "* David: \"This is called a ladder.\n   Let it pass, then step behind it.\""], "donus": [[0.3, "L"], [3.6, "lift"], [5.6, "acik"]],
		"dalga": [
			[[0.3, "s"], [1.5, "s"], [2.7, "s"], [3.8, "u"], [4.8, "u"]],
			[[0.3, "s"], [1.2, "u"], [2.1, "s"], [3.0, "u"], [3.8, "s"], [4.6, "u"], [5.4, "s"]],
			[[0.3, "s"], [1.8, "lift"], [4.2, "u"]],
			[[0.3, "acik"], [2.6, "acik"], [4.6, "lift"]],
			[[0.3, "lift"], [2.2, "T"], [4.0, "acik"]],
			[[0.3, "acik"], [2.0, "lift"], [4.0, "S"], [5.8, "lift"]]],
		"sira": ["* David waits for your move.", "* David likes this position.", "* David straightens his pieces.", "* It's your move.", "* David: \"Lock in.\""],
		"feda": "* David: \"Brave.\n   Was that on purpose?\"", "kesif": "* David: \"Oh! Nice one.\"", "red": "* David: \"Not yet. Ask me\n   when you're winning.\"",
		"dost": ["Ask", "Ask him about rooks", ["* You ask why rooks start in the corner.\n* David loves that question.", "* You ask about open files.\n* He draws you a diagram.", "* You ask what castling is for.\n* David: \"Safety first!\"", "* You ask if you're getting better.\n* David: \"Way better.\""]],
		"olum": ["* David: \"Checkmate. Happens to everyone.\n   Let's go again.\""], "ders": "how the rook moves",
		"mat": ["* David: \"And that's checkmate.\n   Yours, this time!\""], "baris": ["* David: \"A draw? Sure, I'll take it.\""]},
	"sloane": {"ad": "SLOANE", "can": 130, "x": 436.0, "bilgi": ["* SLOANE: ATK 9  DEF 7\n* Strict. Keeps notes on you."],
		"yari": ["* Sloane closes her notebook."], "donus": [[0.3, "D"], [2.6, "acmaz"], [4.6, "renk"]],
		"dalga": [
			[[0.3, "b"], [1.8, "renk"], [4.0, "2b"]],
			[[0.3, "acmaz"], [2.4, "2b"], [4.0, "acmaz"]],
			[[0.3, "renk"], [2.6, "P"], [3.8, "B"]],
			[[0.3, "acmaz"], [2.2, "renk"], [4.6, "4b"]],
			[[0.3, "4b"], [2.2, "acmaz"], [4.2, "renk"]]],
		"sira": ["* Sloane checks her notes.", "* Sloane points at one of your pieces.", "* One of your pieces is hanging.", "* Sloane taps her pen."],
		"feda": "* Sloane: \"That was hanging anyway.\"", "kesif": "* Sloane crosses something out.", "red": "* Sloane: \"No. You're still\n   hanging pieces.\"",
		"dost": ["Protect", "Defend every piece you have", ["* You check every piece twice.\n* Sloane: \"Good. Do that every move.\"", "* You move a pawn out of danger.\n* Sloane nods.", "* You look at the whole board.\n* Sloane: \"Finally.\"", "* Nothing of yours is hanging.\n* Sloane puts her pen down."]],
		"olum": ["* Sloane: \"You hung your king.\n   From the top.\""], "ders": "how the bishop moves",
		"mat": ["* Sloane: \"I had that square covered.\"", "* She didn't."], "baris": ["* Sloane: \"Fine. A draw.\n   You actually checked your pieces.\""]},
	"ruben": {"ad": "RUBEN", "can": 130, "x": 416.0, "bilgi": ["* RUBEN: ATK 9  DEF 4\n* The hat is worth three points."],
		"yari": ["* Ruben: \"I brought a second hat.\""], "donus": [[0.3, "H"], [0.5, "W"], [3.0, "ziplat"], [5.6, "C"]],
		"dalga": [
			[[0.3, "n"], [1.8, "ziplat"], [4.6, "C"]],
			[[0.3, "iz"], [3.0, "ziplat"]],
			[[0.3, "H"], [0.5, "C"], [2.6, "ziplat"], [5.2, "n"]],
			[[0.3, "iz"], [2.8, "C"], [4.4, "ziplat"]],
			[[0.3, "C"], [2.0, "iz"], [4.6, "ziplat"]]],
		"sira": ["* Ruben hums something.", "* Ruben isn't watching the clock.", "* Ruben spins a knight on the table.", "* Ruben fixes his hat."],
		"feda": "* Ruben: \"Easy come, easy go.\"", "kesif": "* Ruben: \"Whoa. Okay.\"", "red": "* Ruben: \"A draw? We just sat down.\"",
		"dost": ["Relax", "Lean back. It's only a game", ["* You lean back in your chair.\n* Ruben: \"There you go.\"", "* You breathe out.\n* Ruben tips his hat.", "* You put your feet on the table.\n* Ruben: \"Not that relaxed.\"", "* You stop worrying about the clock.\n* Ruben: \"That's the spirit.\""]],
		"olum": ["* Ruben: \"Mate. No big deal.\n   Run it back?\""], "ders": "how the knight moves",
		"mat": ["* Ruben looks at the board\n  for a long time.", "* Ruben: \"Ha! Didn't see that one.\""], "baris": ["* Ruben: \"Draw? Sure. Chill game.\""]},
	"arkadas": {"ad": "%s", "can": 150, "x": 430.0, "bilgi": ["* %s: ATK 10  DEF 8\n* Beat you in four moves."],
		"yari": ["* %s stops smiling."], "donus": [[0.3, "L"], [3.4, "yildiz"], [5.2, "lift"]],
		"dalga": [
			[[0.3, "s"], [1.6, "lift"], [3.6, "n"]],
			[[0.3, "renk"], [2.8, "C"], [4.4, "S"]],
			[[0.3, "q"], [2.0, "yildiz"], [3.8, "lift"]],
			[[0.3, "acik"], [2.2, "Q"], [4.4, "yildiz"]],
			[[0.3, "B"], [2.0, "renk"], [4.2, "yildiz"]]],
		"sira": ["* %s cracks his knuckles.", "* %s hits the clock too hard.", "* %s: \"Your move.\"", "* %s isn't blinking."],
		"feda": "* %s: \"Thanks for the pawn.\"", "kesif": "* %s: \"Wait, what?\"", "red": "* %s: \"No draws. Play.\"",
		"dost": ["Talk", "Tell him where you learned", ["* You tell him about the app.\n* He laughs.", "* You tell him about Magnus.\n* He doesn't believe you.", "* You tell him about Levy.\n* He believes you even less."]],
		"olum": ["* %s: \"Four moves again?\""], "ders": "", "mat": [], "baris": [], "yenik": []},
	"magnus": {"ad": "MAGNUS", "can": 170, "x": 430.0, "bilgi": ["* MAGNUS: ATK 14  DEF 14\n* World No. 1. Bored of chess."],
		"yari": ["* Magnus: \"Didn't see that coming.\""], "donus": [[0.3, "zug"], [2.8, "X"], [6.6, "yildiz"]],
		"dalga": [
			[[0.3, "F"], [3.8, "yildiz"]],
			[[0.3, "zug"], [2.8, "q"], [4.8, "yildiz"]],
			[[0.3, "F"], [3.4, "yildiz"]],
			[[0.3, "Q"], [3.6, "zug"], [6.0, "renk"]],
			[[0.3, "G"], [2.6, "yildiz"], [4.4, "acmaz"]],
			[[0.3, "zug"], [2.8, "Q"], [5.2, "yildiz"]]],
		"sira": ["* Magnus moves instantly.", "* Magnus yawns.", "* Magnus shuffles the back rank.", "* Magnus is actually thinking now."],
		"feda": "* Magnus: \"Interesting.\"", "kesif": "* Magnus sits up straight.", "red": "* Magnus: \"No. Keep going.\"",
		"dost": ["Talk", "Ask him about chess", ["* You ask why he wants to stop.\n* Magnus: \"I've seen it all.\"", "* You ask about freestyle chess.\n* Magnus: \"There I actually have to think.\"", "* You tell him you lost in four moves.\n* Magnus laughs.", "* You ask who invented freestyle.\n* Magnus: \"Fischer.\"", "* You ask what he would do in your place.\n* Magnus: \"Resign.\""]],
		"olum": ["* Magnus: \"Get up. I've waited\n   too long for this.\""], "ders": "freestyle",
		"mat": ["* Magnus tips over his king."], "baris": ["* Magnus shakes your hand."]}}
var hik; var sv
var kim := "david"; var K: Dictionary; var Z: Dictionary; var kalan := []      # kalan: daha oynanmamis koclar (replikler siraya gore degisir)
var ogret := true              # serbest oyunda David ders anlatmaz
var dedi := []; var donuk := false; var torba := []; var tam := false; var ben_ad := ""; var kapi := 0; var anlat := true; var yarida := false; var son_vur := 0; var olum_no := 0; var ilk_vur := 0; var siyir := 0.0; var suru := {"n": 0, "t": 0.0}; var sr := 0.0; var zn := 1; var sonuc := ""                # mat | baris
var dost := 0                  # dostca ACT sayisi
var odak := 0.0; var bulan: Array[ColorRect] = []; var yuz_r := Rect2()      # Concentrate: yuz ve kutu bulanir, titrer
var uyari := UYARI0; var yavas := 1.0; var tempo := 1.0; var kos := Vector2.ZERO      # kos: sahin hizi, at onune atlar
var yur := []                  # kare kare yuruyen taslar: fil, at, vezir (_plan)
var gpt_kale := []; var gpt_s := 0.0; var ogretiyor := false      # ChatGPT modu: a1'den rakibe kale
var alan := []; var iz_ac := false      # yanan kare kumeleri (renk, acmaz, zugzwang...), atlarin izi
var piyon := {}; var sapka := 0.0; var fs := {}      # Sloane'un askidaki piyonu, Ruben'in sapkasi, Magnus'un karisik yatayi
var ruh := BEYAZ; var ruh_yol := -1.0; var boss_x := 0.0; var boss_a := 1.0; var bar_a := 1.0; var deli: Sprite2D; var deli_s := 0.0; var delir := 0.0      # Magnus sonrasi sahneler
var boss: Texture2D; var kale: Texture2D; var tasx := {}; var ben: Texture2D = load("res://gorsel/hikaye/oyuncu_yuz.png")
var durum := ""                # "" | menu | liste
var oyun := false              # oyuncu sahi yurutuyor
var yer := BOY / 2
var can := 40; var can_y := 40.0; var tp := 0.0; var tp_y := 0.0; var d_can := 90; var d_can_y := 90.0; var dokunulmaz := 0.0; var toplam_vurulma := 0
var tas := []                  # {t, dik, s, yon}
var izin := [0]                # acik dugmeler
var sec := 0; var liste := []; var l_sec := 0
var rok := false; var su := 2
var gor := 0.0; var menu_g := 0.0; var k_ol := 0.0; var k_aci := 0.0      # kutunun acilisi
var atil := 0.0; var ez := 0.0; var d_kac := 0.0; var d_flas := 0.0; var b_flas := 0.0
var sal := Vector2.ZERO; var sayilar := []; var ucan := {}; var z := 0.0
signal secildi(ad)

func kur(ad: String, zor: int) -> void:
	kim = ad; K = KIM[ad]; zn = zor; Z = ZORLUK[zor].duplicate(); Z.vur += {"sloane": 1, "ruben": 1, "magnus": 3, "arkadas": 2 if zor < 2 else 0}.get(ad, 0)      # CHECK'teki ATK 8/9/9/14
	if ad == "arkadas": Z.can = maxi(Z.can, 40)      # rovansta olunce koc gibi affetmez, iki hakkin var: zorda da 4 darbe kaldirsin/10
	if ad == "arkadas": K = _adla(KIM[ad].duplicate(true), hik.dost_ad.capitalize() if hik.dost_ad != "" else "Friend")      # adini oyuncu koyar
	can = Z.can; can_y = can; d_can = K.can; d_can_y = d_can; uyari = UYARI0 * Z.uy; tempo = Z.tempo      # tempo: taslarin kendi hizi da zorlukla artar
	boss = load("res://gorsel/hikaye/%s_yuz.png" % ad); boss_x = K.x
	for t in "pnbrqk": for b in [17, 36, 64]: tasx[t + str(b)] = load("res://gorsel/hikaye/tas_%s%d.png" % [t, b])
func _adla(v, a: String):      # arkadasin sozlerindeki %s yerine adi
	if v is String: return v.replace("%s", a) if v != "%s" else a.to_upper()
	if v is Array: return v.map(func(x): return _adla(x, a))
	if v is Dictionary:
		for k in v: v[k] = _adla(v[k], a)
	return v
func oyna() -> void:
	show_behind_parent = true; sec = 0; z_index = 0; sv.ses.calgi(kim, -8.0)
	var w := create_tween(); w.tween_property(self, "gor", 1.0, 0.4); await w.finished
	var n := 0
	if kim == "david" and ogret and anlat: ogretiyor = true; await _ogret(); ogretiyor = false; n = 3
	else:
		izin = [0, 1, 2, 3, 4]
		for l in _giris(): await _de(l)
	while sonuc == "":
		if d_can <= 0: sonuc = "mat"; await _bitis(); break      # ChatGPT'nin kaleleri bitirdi
		await _tur(n); tur_no += 1
		if sonuc != "": break
		if yarida: await _saldiri(n); n = n + 1 if n < K.dalga.size() - 1 else 2
		elif d_can <= K.can * 0.5 or dost >= 2:      # bir kez: koc ciddilesir
			yarida = true; sv.ses.perde(1.06, 1.2)
			for l in K.yari: await _de(l)
			await _saldiri(-1); n = K.dalga.size() - 1
		else: await _saldiri(n); n = n + 1 if n < K.dalga.size() - 1 else 2
	if ogret: hik.kazandi(self)
	for l in K[sonuc]: await _de(l)
	if kim == "david" and toplam_vurulma == 0: await _de("* David: \"You didn't get hit once.\n   Are you sure you lost in four moves?\"")
	if not ogret and kim != "arkadas": await _de("* You %s.\n* You learned %s." % ["won" if sonuc == "mat" else "drew", K.ders], 0.7)
	if ogret: for l in _veda(): await _de(l)
	if kim == "magnus" and ogret: await _ruh_ver(); await _levy_gel(); return
	hik.metin = ""; w = create_tween(); w.tween_property(self, "gor", 0.0, 0.4); await w.finished
## Magnus yenilmis ama Levy baslamamisken oyundan cikildiysa buradan surer.
func devir() -> void: show_behind_parent = true; gor = 1.0; await _ruh_ver(); await _levy_gel()
func _giris() -> Array:
	match kim:
		"sloane":
			var l := []
			if ogret: l.append("* Sloane: \"David says you walk into rooks.\"" if "ruben" in kalan else "* Sloane: \"Ruben told you to relax?\n   Don't relax.\"")
			return l + ["* Sloane: \"Bishops move on diagonals.\n   When the squares light up, step off.\"", "* Sloane: \"And stop hanging your pieces.\n   Pick up that pawn before I do.\""]
		"ruben":
			var l := []
			if ogret: l.append("* Ruben: \"You came to me first? Good.\n   Sloane gives homework.\"" if "sloane" in kalan else "* Ruben: \"You survived Sloane?\n   This'll be easy.\"")
			return l + ["* Ruben: \"Knights jump. Only the square\n   they land on hurts.\""]
		"arkadas": return ["* %s sets the clock.\n* Three minutes each." % K.ad.capitalize()]
		"magnus":
			return ["* Magnus sets up the pieces\n  in a random order.", "* Magnus: \"Freestyle. No openings.\n   No prep.\""]
	return ["* David sets up the board."]
func _veda() -> Array:
	var diger: String = kalan[0].capitalize() if kalan.size() > 0 else ""
	match kim:
		"david": return ["* David: \"Nice work, %s. Sloane and Ruben\n   can teach you the rest.\"" % hik.isim]
		"sloane": return ["* Sloane: \"Now go to Ruben.\n   Don't let him waste your time.\""] if diger != "" else ["* Sloane: \"Magnus wants to play you.\""]
		"ruben": return ["* Ruben: \"Sloane is next.\n   Bring a pen.\""] if diger != "" else ["* Ruben: \"Magnus wants to play you.\""]
	return []
func _ogret() -> void:
	var m: bool = sv.mobil.acik
	await _de("* David sets up the board.", 0.7)
	await _de("* David: \"We learn by playing.\n   You go first. Pick FIGHT.\"")
	await _de("* David: \"A rook will slide by.\n   Stop it on the king. %s.\"" % ("Tap" if m else "Press Z"))
	await _tur(0)
	await _de("* David: \"Good. Now it's my turn.\n   You're the white king in the box.\"")
	if m and not sv.mobil.ayar.tuslu: await _de("* David: \"Swipe to walk.\n   Small swipes are small steps.\"")
	else: await _de("* David: \"%s to walk.\n   Hold %s to walk slowly.\"" % ["Use the pad" if m else "Use the arrow keys", "SLOW" if m else "X"])
	await _de("* David: \"A rook moves in straight lines.\n   When a line lights up, leave it.\"")
	await _saldiri(0)
	izin = [4]; sec = 4
	await _de("* David: \"Now castle. Pick DEFEND.\n   Rooks will hurt you less.\"")
	await _tur(0)
	await _de("* David: \"It also gives you TP. So does\n   standing close to a rook.\"")
	await _saldiri(1)
	izin = [1]; sec = 1
	await _de("* David: \"TP pays for your best moves.\n   Pick ACT and look around.\"")
	await _tur(0)
	await _saldiri(2)
	izin = [0, 1, 2, 3, 4]; sec = 0
	await _de("* David: \"Last one. MERCY offers a draw.\n   When it turns yellow, they will accept.\"")
	await _de("* David: \"Get my HP low, or be nice in ACT.\n   Both work. Now beat me.\"")

# ---------------------------------------------------------------- Magnus sonrasi (Miraz'in metni)
func _ruh_ver() -> void:
	bar_a = 0.0
	for l in ["* Magnus: \"You are the one I wanted.\"", "* Magnus: \"I see great talent in you.\n   I am sure you can go to great measures.\"", "* Magnus: \"I do not enjoy chess quite\n   as much as I used to.\"", "* Magnus: \"So here is my body\n   and my being.\""]: await _de(l)
	sv.ses.kis(1.2); hik.metin = ""; hik.e = hik.E.DERS; ruh_yol = 0.0; sv.ses.cal("fischer_git")
	var w := create_tween(); w.tween_property(self, "ruh_yol", 1.0, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); w.parallel().tween_property(self, "boss_a", 0.0, 1.5); await w.finished
	ruh_yol = -1.0; ruh = KIZIL; ben = load("res://gorsel/hikaye/magnus_yuz.png"); ben_ad = "MAGNUS"; b_flas = 1.0; sv.ses.cal("sah_birles"); sr = 0.5
	await hik._sn(1.0)
	await _de("* Magnus is gone.", 0.7)
	await _de("* You are filled with determination.", 0.7)
func _levy_gel() -> void:
	boss = load("res://gorsel/hikaye/levy_yuz.png"); boss_x = 620.0; boss_a = 1.0; K = {"ad": "LEVY", "can": 1}
	await hik._sn(0.8); await _de("* Someone walks in.", 0.7)
	hik.metin = ""; hik.e = hik.E.DERS
	sv.ses.calgi("levy", -9.0)
	var w := create_tween(); w.tween_property(self, "boss_x", 438.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT); await w.finished
	for l in ["* Levy: \"Magnus! There you are.\"", "* Levy: \"I looked everywhere.\n   How have you been, man?\"", "* You wave.", "* Levy: \"Want to play one?\n   Three minutes, no increment.\"", "* You pick up a knight.\n* You move it in a straight line."]: await _de(l)
	hik.metin = ""; hik.e = hik.E.DERS; donuk = true
	# gulen yuz gider, bakan yuz gelir: asil dovusteki Levy'nin ayni golgesi ve yeri
	boss = load("res://gorsel/levy.png"); deli = Sprite2D.new(); deli.texture = boss; deli.material = ShaderMaterial.new(); deli.material.shader = load("res://golge/levy.gdshader"); deli.position = Vector2(486, 135); deli.scale = Vector2(0.5, 0.53); add_child(deli)
	sv.ses.perde(0.4, 1.5, true); await hik._sn(1.9)      # neseli muzik plak gibi yavaslar
	await _de("* Levy: \"...\"", 0.8)
	await _de("* Levy: \"Magnus would never do that.\"", 0.8)
	await _de("* Levy: \"You are not Magnus.\"", 0.7)
	hik.metin = ""; hik.e = hik.E.DERS; sv.ses.cal("yorulma")
	w = create_tween(); w.tween_property(self, "delir", 0.35, 1.6); await w.finished
	sv.ses.cal("vurus", 0.5); await hik._sn(0.45); sv.ses.cal("vurus", 0.5); await hik._sn(0.45)
	w = create_tween(); w.tween_property(self, "delir", 1.0, 1.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); await w.finished
	sv.ses.cal("levy_kacis"); sv.sars = 1.0; await hik._sn(0.45)
	gor = 0.0; deli.visible = false; sv.sars = 0.0; sv.ses.cal("vurus"); await hik._sn(0.8)

# ---------------------------------------------------------------- sira sende
func _de(s: String, p := 1.05) -> void: durum = ""; await hik._soz(s, p)
func _yaz(s: String) -> void: hik.metin = s; hik.harf = 0.0; hik.perde_ses = 0.7; hik.e = hik.E.DERS
func _sira() -> String:      # torbadan: hepsi soylenmeden ayni soz gelmez
	if torba.is_empty(): torba = K.sira.duplicate(); torba.shuffle()
	return torba.pop_back()
func _tur(n: int) -> void:
	_yaz("* Your move." if izin.size() == 1 else ("* %s is ready for a draw." % K.ad.capitalize() if _razi() else _sira()))
	if not sec in izin: sec = izin[0]
	durum = "menu"
	while true:
		var ad: String = await secildi
		if ad == "act": _liste([["Check", "Look up your opponent", true], ["Sacrifice", "Costs 5 HP\n+30% TP", true], ["Discovery", "A discovered attack. Hits hard\n40% TP", tp >= 40.0], [K.dost[0], K.dost[1] + ("" if kim == "arkadas" else "\nDraw: %d/%d" % [mini(dost, K.dost[2].size()), K.dost[2].size()]), true]] + ([["Concentrate", "Slows his attack and the music.\nHits 10% of his HP. 50% TP", tp >= 50.0]] if kim == "arkadas" and yarida else [])); continue
		if ad == "item": _liste([["Water x%d" % su, "Heals %d HP" % Z.su, su > 0]]); continue
		durum = ""; liste = []; rok = false
		await _eylem(ad); break
	hik.metin = ""
## FIGHT: kale yatayda kayar, sahin karesinde durdurulur. Tam 18, yaninda 13, kacarsa 7.
var nis := {}; signal durdu
func _nisan() -> int:
	hik.metin = ""; nis = {"k": randi_range(3, 6), "x": -0.6, "t": 0.0, "son": false}; durum = "nisan"; sv.ses.cal("firlat", 0.9)
	await durdu
	nis.son = true; durum = ""; var f := absf(nis.x - nis.k); var v := 18 if f < 0.5 else (13 if f < 1.2 else 7)
	sv.ses.cal("vurus" if v == 18 else "onay"); await hik._sn(0.3); nis = {}; return v
func _liste(l: Array) -> void: liste = l; l_sec = 0; durum = "liste"; hik.metin = ""
func _eylem(ad: String) -> void:
	match ad:
		"fight":
			var v := await _nisan(); await _vur(v)
			if d_can <= 0: await _bitis()
			elif v >= 18 and tam: await hik._sn(0.25)      # tam isabet bir kez soylenir, sonra sayi yeter
			else: tam = tam or v >= 18; await _de(["* You missed the square.\n* Still counts a little.", "* A solid hit.", "* Right on the king."][0 if v < 10 else (1 if v < 18 else 2)])
		"defend": rok = true; sv.ses.cal("rok"); b_flas = 1.0; _tp(25.0); await _de("* You castle.\n* Less damage this turn.", 0.7)
		"mercy":
			_yaz("* You offer a draw."); await hik._sn(0.9)
			if _razi(): sonuc = "baris"; sv.ses.cal("onay"); await _de("* %s accepts." % K.ad.capitalize(), 0.7)
			else: await _de(K.red)
		"act0": await _de(K.bilgi[0], 0.7)
		"act1":
			_yaz("* You sacrifice a pawn."); sv.ses.cal("firlat"); ucan = {"t": 0.0}; await hik._sn(0.5); ucan = {}
			await _vur(5); can = maxi(1, can - 5); _tp(30.0); if d_can > 0 and not "feda" in dedi: dedi.append("feda"); await _de(K.feda)
		"act2":
			tp -= 40.0; _yaz("* You step aside.\n* Your rook was right behind you."); await hik._sn(0.7); sr = 0.5; await _vur(35)
			if d_can > 0 and not "kesif" in dedi: dedi.append("kesif"); await _de(K.kesif)
			elif d_can <= 0: await _bitis()      # mat sozu yalniz gercekten bitince (ikinci kesif sahte "mat" diyordu)
		"act4":      # Miraz: yaridan sonra, muzik ve taslar yari hizda, canin %10'u; arkadas fark etmez
			tp -= 50.0; yavas = 0.5; sv.ses.perde(0.5, 0.6); _yaz("* You concentrate.\n* Everything slows down."); await hik._sn(0.9); await _vur(int(K.can * 0.1))
			if d_can <= 0: await _bitis()
		"item0": su -= 1; can = mini(Z.can, can + Z.su); b_flas = 1.0; sv.ses.cal("iyilesme"); _sayi(Vector2(124, 108), "+%d" % Z.su, BEYAZ); await _de("* You drink some water.\n* You recovered %d HP." % Z.su, 0.7)
		"act3" when son_vur > 1: await _de("* You got hit %d times.\n* %s isn't convinced." % [son_vur, K.ad.capitalize()], 0.7); _tp(8.0)
		"act3": sv.ses.cal("iyilesme"); yavas = 0.85 if kim == "ruben" else 1.0; var l: Array = K.dost[2]; await _de(l[mini(dost, l.size() - 1)]); dost += 1; _tp(8.0)
## Beraberligi kabul eder mi: dostca davranildi ya da cani azaldi.
func _bitis() -> void:      # oburlerinin kendi mat sozu hemen arkadan gelir
	if kim == "magnus": await _de("* Magnus has nowhere to go.")
	else: await hik._sn(0.5)
func _razi() -> bool: return kim != "arkadas" and (dost >= K.dost[2].size() or d_can <= K.can * 0.27)
func _vur(n: int) -> void:
	d_can = maxi(0, d_can - n); d_flas = 1.0; d_kac = 1.0; sv.ses.cal("darbe"); sr = maxf(sr, 0.2); _sayi(Vector2(470, 84), str(n), Color8(255, 240, 240)); await hik._sn(0.6)
	if d_can <= 0: sonuc = "mat"
func _tp(n: float) -> void: tp = minf(100.0, tp + n); _sayi(Vector2(84, 62), "+%d%%" % int(n), Color8(255, 170, 60))
func _sayi(p: Vector2, s: String, r: Color) -> void: sayilar.append({"p": p, "s": s, "r": r, "t": 0.0})

func tus(ok: bool, iptal: bool, yon: Vector2i) -> void:
	if durum == "menu":
		if yon.x != 0: sec = posmod(sec + yon.x, 5); sv.ses.cal("sec")
		elif ok:
			if sec in izin: sv.ses.cal("onay"); secildi.emit(["fight", "act", "item", "mercy", "defend"][sec])
			else: sv.ses.cal("geri")
	elif durum == "nisan":
		if ok and nis.x > 1.2: durdu.emit()
	elif durum == "liste":
		if yon.y != 0: l_sec = posmod(l_sec + yon.y, liste.size()); sv.ses.cal("sec")
		elif yon.x != 0 and liste.size() > 3: l_sec = mini(l_sec + 3, liste.size() - 1) if l_sec < 3 else l_sec - 3; sv.ses.cal("sec")      # ayni satirdaki karsi sutun
		elif ok:
			if liste[l_sec][2]: sv.ses.cal("onay"); secildi.emit(("act%d" if sec == 1 else "item%d") % l_sec)
			else: sv.ses.cal("geri")
		elif iptal: liste = []; durum = "menu"; sv.ses.cal("geri")
func dokun(p: Vector2) -> bool:      # true: OK sayilir
	if durum == "menu":
		var i := roundi((p.x - 185.0) / 49.0)
		if i < 0 or i > 4 or p.y < 222 or p.y > 272: return false
		sec = i; return true
	if durum == "nisan": return true
	if durum == "liste":
		if p.y < 222: tus(false, true, Vector2i.ZERO)
		if p.y < 262: return false
		var i := clampi(int((p.y - 270.0) / 18.0), 0, 2) + (3 if p.x > 160.0 else 0)
		if i >= liste.size() or p.x > 290: return false
		if i != l_sec: l_sec = i; sv.ses.cal("sec"); return false
		return true
	return false

# ---------------------------------------------------------------- sira David'de
func _saldiri(n: int) -> void:
	while true:
		hik.metin = ""; hik.e = hik.E.DERS; durum = ""; tas = []; yur = []; piyon = {}; fs = {}; alan = []; iz_ac = false; sapka = 0.0; yer = BOY / 2; kos = Vector2.ZERO; siyir = 0.0; suru.n = 0; ilk_vur = toplam_vurulma; sv.ses.cal("kutu_ac")
		k_ol = 0.05; k_aci = -2.6
		var w := create_tween().set_parallel(); w.tween_property(self, "k_ol", 1.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.tween_property(self, "k_aci", 0.0, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await w.finished
		sv.sah.itki = Vector2.ZERO; oyun = true; atil = 1.0
		var zs := 0.0; var i := 0; var l: Array = K.donus if n < 0 else K.dalga[n]; var ekler := []
		var ek_s: float = EK.get(kim, EK.sloane)[zn]; var havuz := _ek_havuz()
		while can > 0 and d_can > 0 and (i < l.size() or not ekler.is_empty() or not (tas.is_empty() and yur.is_empty() and piyon.is_empty() and fs.is_empty() and alan.is_empty() and suru.n == 0)):
			await get_tree().process_frame; zs += get_process_delta_time() * Z.hiz * yavas
			if i < l.size() and zs >= l[i][0] and i > 0 and not (alan.is_empty() and (not l[i][1] in YENI or (tas.is_empty() and yur.is_empty() and suru.n == 0))): zs = l[i][0]      # Miraz/kullanici: ust uste yigilmasin, siradaki bekler
			while i < l.size() and zs >= l[i][0]:
				_at(l[i][1]); i += 1
				if randf() < ek_s and not l[i - 1][1] in YENI: ekler.append([zs + randf_range(0.25, 0.6), havuz.pick_random()])      # ust uste binen ikinci saldiri: kacacak bos yer azalsin
			while not ekler.is_empty() and zs >= ekler[0][0] and alan.is_empty(): _at(ekler.pop_front()[1])
		oyun = false; sapka = 0.0
		if can <= 0: sv.ses.perde(0.55, 0.7); sv.ses.cal("sah_kiril"); sr = 0.6; await hik._sn(0.8)
		tas = []; yur = []; piyon = {}; fs = {}; alan = []; suru.n = 0      # dalga yarida bittiyse (mat) taslar ekranda donmasin
		sv.ses.cal("kutu_kapa")
		w = create_tween().set_parallel(); w.tween_property(self, "k_ol", 0.0, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN); w.tween_property(self, "k_aci", 2.6, 0.35).set_ease(Tween.EASE_IN)
		await w.finished
		son_vur = toplam_vurulma - ilk_vur
		if can > 0:
			if yavas < 0.9 and kim == "arkadas": sv.ses.perde(1.06 if yarida else 1.0, 0.5)      # Concentrate biter
			rok = false; yavas = 1.0; return
		if kim == "arkadas": sonuc = "yenik"; yavas = 1.0; return      # iki hak hikaye.gd'de
		can = Z.can; d_can = mini(maxi(d_can, int(K.can * 0.5)), d_can + 10) if yarida else mini(K.can, d_can + 10)      # koc biraz toparlanir
		await _de(K.olum[olum_no % K.olum.size()]); olum_no += 1; sv.ses.perde(1.06 if yarida else 1.0, 0.4)
func _ek_havuz() -> Array:      # kocun kendi dalgalarindaki basit saldirilar
	var h := []
	for d in K.dalga + [K.get("donus", [])]:
		for e in d:
			if e[1] in EK_TAS and not e[1] in h: h.append(e[1])
	return h if h.size() else ["s", "n", "b"]
func _dolu(dik: bool, s: int) -> int:      # bu sirada yanan kare sayisi: duvarin boslugu oraya gelmesin
	var t := 0
	for y in yur: for q in y.kar: t += int((q.x if dik else q.y) == s)
	return t
func _kare() -> Vector2i: return Vector2i(clampi(int(yer.x / KARE), 0, 7), clampi(int(yer.y / KARE), 0, 4))
func _ic(q: Vector2i) -> bool: return q.x >= 0 and q.x < 8 and q.y >= 0 and q.y < 5
func _mer(q: Vector2i) -> Vector2: return (Vector2(q) + Vector2(0.5, 0.5)) * KARE
func _at(ad: String) -> void:
	atil = 1.0; sv.ses.cal("sec", 0.7)
	match ad:
		"s", "u", "S", "U":
			var dik := ad.to_lower() == "u"; var n := 8 if dik else 5; var s := clampi(int((yer.x if dik else yer.y) / KARE), 0, n - 1)
			var yon := 1 if dik or randf() < 0.3 else -1      # cogu rakibin tarafindan gelir
			if ad in ["S", "U"]:      # duvar: bosluk yakin ama sahin sirasinda degil
				var l := [s - 1, s + 1, s - 2, s + 2].filter(func(a): return a >= 0 and a < n); l.shuffle()
				l.sort_custom(func(a, b): return _dolu(dik, a) < _dolu(dik, b)); var b: int = l[0]
				for i in n: if i != b: tas.append({"t": -0.3, "dik": dik, "s": i, "yon": yon, "tp": false, "ad": "r"})
			else: tas.append({"t": 0.0, "dik": dik, "s": s, "yon": yon, "tp": false, "ad": "r"})
		"b", "B": _fil(_kare(), Vector2i([-1, 1].pick_random(), [-1, 1].pick_random()), 2 if ad == "B" else 0)
		"4b": var q := _kare(); for a in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]: _fil(q, a, 0)      # dort yandan caprazla: duz bir adim kurtarir
		"2b":      # iki fil ayri caprazlardan; biri yan kareye
			var q := _kare(); var y: int = [-1, 1].pick_random(); _fil(q, Vector2i(y, 1), 0); _fil(Vector2i(clampi(q.x + [-2, 2].pick_random(), 0, 7), q.y), Vector2i(-y, 1), 0)
		"n", "N": _yuru("n", Vector2i(_kare().x, -2), 4 if ad == "n" else 6)
		"C":      # catal: at senin karene L uzakliktaki bir kareye iner, sonra butun L karelerine birden; guvenli yer atin rengi
			var q := _kare(); var en := -1; var c := q
			for a in AT:
				if not _ic(q + a): continue
				var say: int = AT.filter(func(b): return _ic(q + a + b)).size() * 4 + randi() % 4
				if say > en: en = say; c = q + a
			_yuru("n", Vector2i(c.x, -2), 2); var y: Dictionary = yur[-1]; y.kar = [c]; y.yol = [_mer(Vector2i(c.x, -2)), _mer(c)]; y.k = c
			var gel: float = uyari + ZIPLA + 0.05; var l := AT.filter(func(a): return _ic(c + a)); l.sort_custom(func(a, b): return Vector2(c + a - q).length_squared() < Vector2(c + b - q).length_squared())
			for i in l.size():      # sana en yakin ikisi inince bir kez daha ziplar (Easy'de degil)
				_yuru("n", c, 3 if i < 2 and zn > 0 else 2); y = yur[-1]; y.t = -gel; y.kar = [c + l[i]]; y.yol = [_mer(c), _mer(c + l[i])]; y.k = c + l[i]
		"q", "Q": _yuru("q", Vector2i(-1 if randf() < 0.3 else 8, _kare().y), 4 if ad == "q" else 6)
		"P":
			var q := Vector2i(randi() % 8, randi() % 5)
			while Vector2(q - _kare()).length() < 2.5 or Vector2(q - _kare()).length() > 4.6: q = Vector2i(randi() % 8, randi() % 5)
			piyon = {"k": q, "t": 0.0, "sure": 2.5 * Z.uy}
		"H": sapka = 3.4
		"lift": _yuru("r", Vector2i(-1 if yer.x > BOY.x / 2 else 8, _kare().y), 2)      # kale kaldirma: senin yatayindan gelir, sutununda durur, sonra o sutunu biner
		"acik": var c := _kare().x; _alan_ekle([], 0.0, 1.25, 1.6, "r", [Vector2i(c, 0)], {"sutun": c})      # acik hat: sutun bir sure kapali kalir
		"renk": for a in 2: _alan_ekle([], -0.85 * Z.uy * a, 0.95, 0.3, "", [], {"desen": "renk"})      # renk kompleksi: durdugun rengin butun kareleri
		"acmaz": _alan_ekle([], 0.0, 1.2, 1.8, "b", [], {"desen": "acmaz"})      # acmaz: uzun bir capraz kapali kalir
		"iz": iz_ac = true; suru = {"n": 5, "t": 0.0}      # bu dalgada atlarin indigi kareler yanik kalir
		"ziplat": for a in 2: _alan_ekle([], -1.25 * Z.uy * a, 1.55, 0.3, "", [], {"desen": "ziplat"})      # cevren yanar, guvenli yer at sicrayisi uzakliginda
		"zug": _alan_ekle([], 0.0, 1.35, 0.55, "", [], {"desen": "zug", "tek": true}); var f: Dictionary = alan[-1]; _alan_ekle([], -(f.uy + f.sure + 0.05), 1.15, 0.35, "", [], {"desen": "sen", "tek": true})      # zugzwang: once kimildama, sonra kac
		"yildiz": _alan_ekle([], 0.0, 1.15, 0.4, "q", [], {"desen": "yildiz"})      # vezir senin karende: yatay, dikey, iki capraz
		"L":      # merdiven mati: dikeyler sirayla, bastan sona
			var ters := yer.x > BOY.x / 2
			for i in 8: tas.append({"t": -0.32 * Z.uy * i, "dik": true, "s": 7 - i if ters else i, "yon": 1, "tp": false, "ad": "r"})
		"R":      # yataylar: alttan uste
			for i in 5: tas.append({"t": -0.36 * Z.uy * i, "dik": false, "s": 4 - i, "yon": -1, "tp": false, "ad": "r"})
		"D":      # ayni yonde butun caprazlar, ucte biri: bir kare kay
			var q := _kare(); var y: int = [-1, 1].pick_random(); var m := posmod(q.x - y * q.y, 3)
			for x in range(-4, 12): if posmod(x, 3) == m and (_ic(Vector2i(x, 0)) or _ic(Vector2i(x + y * 4, 4)) or _ic(Vector2i(x + y * 2, 2))): _yuru("b", Vector2i(x - y, -1), 1, Vector2i(y, 1), 0)
		"W":      # at cemberi: cevrendeki L kareleri sirayla, en son senin karen
			var q := _kare(); var l := []
			for a in [Vector2i(1, -2), Vector2i(2, -1), Vector2i(2, 1), Vector2i(1, 2), Vector2i(-1, 2), Vector2i(-2, 1), Vector2i(-2, -1), Vector2i(-1, -2)]: if _ic(q + a): l.append(q + a)
			l.append(q)
			for i in l.size():
				_yuru("n", Vector2i(l[i].x, -2), 1); var y: Dictionary = yur[-1]; y.t = -0.22 * Z.uy * i - (0.15 if i == l.size() - 1 else 0.0); y.kar = [l[i]]; y.yol = [_mer(Vector2i(l[i].x, -2)), _mer(l[i])]; y.k = l[i]; y.adim = 2
		"T": var s := _kare().y; for a in [s, s + (1 if s < 2 or (s == 2 and randf() < 0.5) else -1)]: tas.append({"t": 0.0 if zn > 0 else -0.2, "dik": false, "s": a, "yon": -1, "tp": false, "ad": "r"})      # ikiz kale: iki kare kacis
		"E": for a in 2: tas.append({"t": -0.8 * Z.uy * a, "dik": false, "s": _kare().y, "yon": 1 if a else -1, "tp": false, "ad": "r"})      # gider, ayni siradan geri gelir
		"K": _at("P"); piyon.sure = 3.0 * Z.uy; piyon.fil = 0.7      # aciz piyon: fil ona nisan alir
		"r": suru = {"n": 7, "t": 0.0}      # at surusu
		"G": _at("F"); fs.alt = true
		"Z": _at("F"); fs.ara = 0.55; fs.say = 0.9
		"X": _at("F"); fs.sahte = true      # taslar baska tasin yuzunu takar
		"F":
			var l := ["r", "n", "b", "q", "k", "b", "n", "r"]; l.shuffle(); var sr := [0, 1, 2, 3, 4, 5, 6, 7]; sr.shuffle()
			fs = {"t": 0.0, "l": l, "sr": sr, "i": 0, "say": 1.1, "alt": false, "sahte": false, "ara": 0.75}
## Yanan kare kumesi. t: gecikme (eksi), uy: uyari carpani, sure: yanma suresi; desen varsa kareler gorundugu an senin yerine gore secilir.
func _alan_ekle(kar: Array, t: float, uy: float, sure: float, r: String, rp: Array, ek := {}) -> void:
	var a := {"kar": kar, "t": t, "uy": maxf(0.75, uyari * uy * (1.35 if zn == 0 else 1.0)), "sure": sure, "r": r, "rp": rp, "tek": false, "tp": false}; a.merge(ek, true)
	if a.has("sutun"): for y in 5: a.kar.append(Vector2i(a.sutun, y))
	alan.append(a)
func _desen(a: Dictionary) -> void:
	var q := _kare(); var l := []
	match a.desen:
		"renk": for y in 5: for x in 8: if (x + y) % 2 == (q.x + q.y) % 2 and absi(x - q.x) <= 2 and absi(y - q.y) <= 2: l.append(Vector2i(x, y))      # Miraz: tahtanin yarisi kizariyordu, yalniz cevren
		"acmaz":
			var y: int = [-1, 1].pick_random(); var b := q
			while _ic(b - Vector2i(y, 1)): b -= Vector2i(y, 1)
			while _ic(b): l.append(b); b += Vector2i(y, 1)
			a.rp = [l[0]]
		"ziplat": for y in 5: for x in 8:
			var dx := absi(x - q.x); var dy := absi(y - q.y)
			if (dx <= 1 and dy <= 1) or (dx + dy == 2 and dx != 1) or (dx == 2 and dy == 2): l.append(Vector2i(x, y))
		"zug": for y in 5: for x in 8: if Vector2i(x, y) != q and absi(x - q.x) <= 1 and absi(y - q.y) <= 1: l.append(Vector2i(x, y))      # once etrafin, sonra senin karen
		"sen": l = [q]
		"yildiz":
			for y in 5: for x in 8: if x == q.x or y == q.y or absi(x - q.x) == absi(y - q.y): l.append(Vector2i(x, y))
			a.rp = [q]
	a.kar = l
func _alan_isle(d: float) -> void:
	for a in alan:
		var o: float = a.t; a.t += d * yavas * tempo
		if a.t >= 0.0 and a.has("desen") and not a.has("hazir"): a.hazir = true; _desen(a)
		if a.t < a.uy or a.t >= a.uy + a.sure: continue
		if o < a.uy: sv.ses.cal("firlat", 1.15)
		var m := 99.0
		for q in a.kar:      # sahin merkezi karenin 4 piksel icindeyse vurur
			var k := Rect2(Vector2(q) * KARE, Vector2(KARE, KARE)).grow(-4.0); m = minf(m, Vector2(clampf(yer.x, k.position.x, k.end.x), clampf(yer.y, k.position.y, k.end.y)).distance_to(yer))
		_deg(a, 0.0 if m <= 0.0 else 12.5 + m, d)
	alan = alan.filter(func(a): return a.t < a.uy + a.sure)
## Fil: hedef kareden geriye, kutunun disina kadar gider ve oradan girer.
func _fil(hed: Vector2i, yon: Vector2i, sek: int) -> void:
	var q := hed
	while _ic(q): q -= yon
	_yuru("b", q, 1, yon, sek)
func _yuru(ad: String, k: Vector2i, adim: int, yon := Vector2i.ZERO, sek := 0, resim := "") -> void:
	var y := {"ad": ad, "r": resim if resim != "" else ad, "k": k, "p": _mer(k), "adim": adim, "yon": yon, "sek": sek, "t": 0.0, "git": false, "uz": 0.0, "yol": [], "kar": [], "tp": false, "ilk": true, "h": 0.0, "bit": false, "bos": 0.0, "uzk": []}
	_plan(y); yur.append(y)
## Tasin siradaki hamlesi: yol (noktalar) ve yanacak kareler.
func _plan(y: Dictionary) -> void:
	y.t = 0.0; y.git = false; y.uz = 0.0; y.kar = []; y.yol = [y.p]; var q: Vector2i = y.k; var sah := _kare()
	if y.ad == "n": var on: Vector2 = (yer + kos * ONE[zn] * (_bek(y) + ZIPLA)).clamp(Vector2(8, 9), BOY - Vector2(8, 9)); sah = Vector2i(clampi(int(on.x / KARE), 0, 7), clampi(int(on.y / KARE), 0, 4))
	match y.ad:
		"b":
			var yon: Vector2i = y.yon
			while true:
				q += yon
				if _ic(q): y.kar.append(q); y.yol.append(_mer(q)); continue
				if y.kar.is_empty() and q.y < 4 and q.x > -9 and q.x < 17: y.yol.append(_mer(q)); y.bos += 34.0; continue      # daha kutuya girmedi
				if y.sek <= 0: y.yol.append(_mer(q + yon)); break
				y.sek -= 1; q -= yon
				if q.x + yon.x < 0 or q.x + yon.x > 7: yon.x = -yon.x
				if q.y + yon.y < 0 or q.y + yon.y > 4: yon.y = -yon.y
		"n":
			if y.adim <= 1: y.k = q + Vector2i([-1, 1].pick_random(), -4 - q.y); y.yol.append(_mer(y.k)); return      # kutudan atlayip cikar
			var l := []
			if q.y < -1: l = [sah]
			else: for a in AT: if _ic(q + a): l.append(q + a)
			l = l.filter(func(a): return not yur.any(func(b): return b != y and b.ad == "n" and (b.k == a or a in b.kar)))
			if l.is_empty(): l = [Vector2i(clampi(sah.x + 2, 0, 7), clampi(sah.y + 1, 0, 4))]
			l.sort_custom(func(a, b): return Vector2(a - sah).length_squared() < Vector2(b - sah).length_squared())
			var h: Vector2i = l[1] if l.size() > 1 and randf() < 0.25 else l[0]
			y.kar = [h]; y.yol.append(_mer(h)); y.k = h
		"r":      # once yataydan sutununa kadar gelir, durur; sonra o sutunda sana dogru biner
			var s := _kare()
			if y.ilk:
				var a := Vector2i(1 if q.x < 0 else -1, 0); var b := q + a
				while _ic(b):
					y.kar.append(b); y.yol.append(_mer(b))
					if b.x == s.x: break
					b += a
				y.k = b
			else:
				var a := Vector2i(0, 1 if s.y > q.y or (s.y == q.y and q.y < 2) else -1); var b := q + a
				while _ic(b): y.kar.append(b); y.yol.append(_mer(b)); b += a
				y.yol.append(_mer(b + a)); y.k = b + a
		"q":
			var en := 1e9; var sec_l := []
			for a in ([Vector2i(1 if q.x < 0 else -1, 0)] if y.ilk else [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]):
				var l := []; var b: Vector2i = q + a; var c := 1e9
				while _ic(b): l.append(b); c = minf(c, _mer(b).distance_to(yer)); b += a
				if l.size() > 0 and c + randf() * 8.0 < en: en = c; sec_l = [l, a]
			for b in sec_l[0]: y.kar.append(b); y.yol.append(_mer(b))
			y.k = sec_l[0][-1]
			if y.adim <= 1: y.yol.append(_mer(y.k + sec_l[1] * 2))
func _bek(y: Dictionary) -> float: return uyari * (1.0 if y.ilk else (AT_BEK[zn] if y.ad == "n" else 0.80))      # tas kalkmadan onceki uyari
func _mesafe(y: Dictionary) -> void:      # her yanan karenin yol uzerindeki uzakligi: tas gecince soner
	var c := 0.0; y.uzk = []
	for i in range(1, y.yol.size()): c += (y.yol[i] as Vector2).distance_to(y.yol[i - 1]); if _ic(Vector2i((y.yol[i] / KARE).floor())): y.uzk.append(c)
func _yur_isle(y: Dictionary, d: float) -> void:
	var o: float = y.t; y.t += d * yavas * tempo
	if not y.git:
		if y.t >= _bek(y): y.git = true; y.t = 0.0; y.ilk = false; _mesafe(y); sv.ses.cal("firlat", 1.15 if y.ad != "n" else 1.35)
		return
	var bitti := false
	if y.ad == "n":
		var a: float = minf(y.t / ZIPLA, 1.0); y.p = (y.yol[0] as Vector2).lerp(y.yol[1], a); y.h = sin(a * PI) * 22.0; bitti = a >= 1.0
		if bitti and y.adim > 1:
			sv.ses.cal("kutu_kapa", 1.6)
			if iz_ac and _ic(y.k): _alan_ekle([y.k], 0.0, 0.0, 1.6, "", [])      # at indigi kareyi yanik birakir
	else:
		y.uz += HIZLAR[y.ad] * d * yavas * tempo; var k: float = y.uz; bitti = true
		for i in y.yol.size() - 1:
			var u: float = (y.yol[i] as Vector2).distance_to(y.yol[i + 1])
			if k < u: y.p = (y.yol[i] as Vector2).lerp(y.yol[i + 1], k / u); bitti = false; break
			k -= u
		if bitti: y.p = y.yol[-1]
	if bitti:
		y.h = 0.0; y.adim -= 1
		if y.adim <= 0: y.bit = true
		else: _plan(y)
## Magnus'un son yatayi: taslar karisik dizilir, sirayla ikiser ikiser kendi kurallariyla saldirir. Sah yerinde kalir.
const SAHTE := {"r": "b", "b": "r", "n": "q", "q": "n", "k": "k"}
func _fs_isle(d: float) -> void:
	fs.t += d
	if fs.t < fs.say: return
	fs.say = fs.t + fs.ara * Z.uy
	var kx := _kare().x; var al: bool = fs.alt; var sy := 5 if al else -1; var yy := -1 if al else 1
	for a in 2:
		if a == 0 and fs.i < 8:      # ilki sana en yakin sutundan
			var en: int = fs.i
			for j in range(fs.i, 8): if absi(fs.sr[j] - kx) < absi(fs.sr[en] - kx) and fs.l[fs.sr[j]] != "k": en = j
			var g: int = fs.sr[en]; fs.sr[en] = fs.sr[fs.i]; fs.sr[fs.i] = g
		if fs.i >= 8: fs = {}; return
		var i: int = fs.sr[fs.i]; fs.i += 1; var ad: String = fs.l[i]; fs.l[i] = ""; var yz: String = SAHTE[ad] if fs.sahte else ad
		match ad:
			"k": fs.l[i] = "k"
			"r": tas.append({"t": 0.0, "dik": true, "s": i, "yon": yy, "tp": false, "ad": yz})
			"b": _yuru("b", Vector2i(i, sy), 1, Vector2i(1 if i < 4 else -1, yy), 0, yz)
			"n": _yuru("n", Vector2i(i, sy), 3, Vector2i.ZERO, 0, yz)
			"q": tas.append({"t": 0.0, "dik": true, "s": i, "yon": yy, "tp": false, "ad": yz}); _yuru("b", Vector2i(i, sy), 1, Vector2i(1 if i < 4 else -1, yy), 0, yz)
	atil = 1.0; sv.ses.cal("sec", 0.7)
## Tasin kutu icindeki yeri. Sutunda yukaridan, satirda sagdan ya da soldan gelir.
func _yer(k: Dictionary) -> Vector2:
	var a: float = -60.0 + (k.t - uyari) * HIZ; var o: float = (k.s + 0.5) * KARE
	return Vector2(o, a if k.yon > 0 else BOY.y - a) if k.dik else Vector2(a if k.yon > 0 else BOY.x - a, o)

func _process(d: float) -> void:
	var y := 1.0 - exp(-d * 9.0); z += d
	odak = move_toward(odak, 1.0 if yavas < 0.9 and kim == "arkadas" else 0.0, d * 2.5); _bulan_isle()
	zz += d * ((0.0 if donuk else (2.0 if yarida else 1.0)) + delir * delir * 16.0); can_y = lerpf(can_y, can, y); tp_y = lerpf(tp_y, tp, y); d_can_y = lerpf(d_can_y, d_can, y); dokunulmaz = maxf(0.0, dokunulmaz - d)
	menu_g = move_toward(menu_g, 1.0 if durum != "" else 0.0, d * 5.0)
	atil = move_toward(atil, 0.0, d * 3.5); d_kac = move_toward(d_kac, 0.0, d * 3.0); d_flas = move_toward(d_flas, 0.0, d * 4.0); b_flas = move_toward(b_flas, 0.0, d * 2.5)
	sr = move_toward(sr, 0.0, d * 2.2); sal = (Vector2(randf_range(-1, 1), randf_range(-1, 1)) * sr * 9.0 / 1.8).round() * 1.8
	for s in sayilar: s.t += d
	for k in gpt_kale:
		k.t += d * 2.0
		if k.t >= 1.0 and d_can > 0 and oyun: d_can = maxi(0, d_can - maxi(1, ceili(K.can / 55.0))); d_flas = 0.5; d_kac = 0.6; if randf() < 0.3: sv.ses.cal("darbe", randf_range(0.9, 1.3))
	gpt_kale = gpt_kale.filter(func(k): return k.t < 1.0)
	sayilar = sayilar.filter(func(s): return s.t < 1.0)
	if not ucan.is_empty(): ucan.t += d
	if durum == "nisan":
		nis.t += d; nis.x += d * [6.0, 7.2, 8.6][zn]
		if nis.x > 7.9: durdu.emit()
	if oyun:
		var v := Vector2(_t([KEY_RIGHT, KEY_D]) - _t([KEY_LEFT, KEY_A]), _t([KEY_DOWN, KEY_S]) - _t([KEY_UP, KEY_W])).limit_length(1.0)
		var once := yer; yer += v * (56.0 if _t([KEY_X, KEY_SHIFT]) > 0.0 else 134.0) * d
		if sv.sah.itki != Vector2.ZERO: var m: Vector2 = sv.sah.itki.limit_length(210.0 * d); yer += m; sv.sah.itki -= m
		yer = yer.clamp(Vector2(8, 9), BOY - Vector2(8, 9)); if d > 0.0: kos = kos.lerp((yer - once) / d, 1.0 - exp(-d * 12.0))
		var ses := false
		for k in tas:
			var o: float = k.t; k.t += d * yavas * tempo
			if o < uyari and k.t >= uyari and not ses: ses = true; sv.ses.cal("firlat", 1.15)
			if k.t < uyari: continue
			var u := yer.distance_to(_yer(k))
			_deg(k, u, d)
		for a in yur:
			_yur_isle(a, d)
			if a.t >= 0.0: _deg(a, yer.distance_to(a.p), d, a.ad == "n" and a.git)      # havadaki at vurmaz; sirasini bekleyen (catal) daha yok
		yur = yur.filter(func(y): return not y.bit)
		if not fs.is_empty(): _fs_isle(d * yavas * tempo)
		_alan_isle(d)
		if sv.gpt and not ogretiyor and d_can > 0:
			gpt_s -= d
			if gpt_s <= 0.0: gpt_s = 0.09; gpt_kale.append({"a": ORTA - BOY / 2 + Vector2(KARE / 2, BOY.y - KARE / 2), "b": Vector2(boss_x + randf_range(30, 90), randf_range(70, 150)), "t": 0.0}); if randf() < 0.3: sv.ses.cal("firlat", randf_range(1.1, 1.5))
		sapka = maxf(0.0, sapka - d)
		if suru.n > 0:
			suru.t -= d * yavas * tempo
			if suru.t <= 0.0: suru.n -= 1; suru.t = 0.55 * Z.uy; _yuru("n", Vector2i(_kare().x, -2), 2)
		if not piyon.is_empty():
			piyon.t += d
			if piyon.get("fil", 99.0) < piyon.t: piyon.fil = 99.0; _fil(piyon.k, Vector2i([-1, 1].pick_random(), [-1, 1].pick_random()), 0)
			if yer.distance_to(_mer(piyon.k)) < 16.0: piyon = {}; _tp(12.0); sv.ses.cal("iyilesme", 1.3); var h := clampi(d_can - 1, 0, 6); d_can -= h; d_flas = 1.0; _sayi(Vector2(boss_x + 48.0, 84), str(h), BEYAZ)
			elif piyon.t > piyon.sure:      # askida kaldi: Sloane alir
				piyon = {}; var ar := 2 if yarida else 6; d_can = mini(K.can, d_can + ar); sv.ses.cal("yut"); _sayi(Vector2(boss_x + 48.0, 84), "+%d" % ar, BEYAZ)
		tas = tas.filter(func(k): return k.t < uyari + (BOY.x if not k.dik else BOY.y) / HIZ + 0.3)
	if deli:
		deli_s += d * 9.0
		if deli_s >= 1.0: deli_s = 0.0; deli.material.set_shader_parameter("yuz", randf() * 50.0); deli.rotation = randf_range(-0.05, 0.05) * delir; deli.scale = Vector2(0.50 + randf_range(-0.07, 0.06) * delir, 0.53 + randf_range(-0.04, 0.06) * delir)
		deli.position = Vector2(lerpf(486.0, 466.0, delir), lerpf(135.0, 112.0, delir)); deli.material.set_shader_parameter("guc", delir); deli.material.set_shader_parameter("normal_oran", clampf(1.0 - delir * 1.3, 0.0, 1.0)); deli.material.set_shader_parameter("k", float(Ciz.kt % 50))
	queue_redraw()
func _deg(k: Dictionary, u: float, d: float, hava := false) -> void:      # degdi mi, siyirdi mi
	if dokunulmaz > 0.0 or sv.gpt: return
	if u < 12.5 and not hava:
		var h := int(Z.vur) / (2 if rok else 1)
		can = maxi(0, can - h); toplam_vurulma += 1; dokunulmaz = 0.9; sr = 0.35; b_flas = 1.0; sv.ses.cal("hasar"); sv.mobil.titre(45); _sayi(Vector2(124, 108), str(h), Color8(255, 240, 240))
	elif u < 24.0 and k.get("git", true) and siyir < 35.0:      # yalniz giden tas, dalga basina en cok 35
		siyir += 30.0 * d; tp = minf(100.0, tp + 30.0 * d)
		if not k.tp: k.tp = true; sv.ses.cal("siyir")
func _t(l: Array) -> float:
	for a in l: if Input.is_physical_key_pressed(a): return 1.0
	return 0.0

# ---------------------------------------------------------------- cizim: duz cizgi, sabit harf
func _uyar(o: Vector2, q: Vector2i, kal: float) -> void:      # kal: tasin gelmesine kalan sure
	var k := Rect2(o + Vector2(q) * KARE, Vector2(KARE, KARE))
	if kal < 0.22: draw_rect(k, Color(0.80, 0.10, 0.08)); return
	var sa := 0.45 if sapka > 0.0 else 1.0      # sapka: son an disinda uyari soluk
	draw_rect(k, Color(1, 0.16, 0.12, 0.20 * sa)); draw_rect(k.grow(-1.5), Color(1, 0.16, 0.12, (0.9 if int(kal * 10.0) % 2 == 0 else 0.45) * sa), false, 1.8)
func _y(p: Vector2, s: String, b: float, r: Color) -> void: hik._yazi_c(self, p, s, b, r)
func _oy(x: float, y: float, s: String, b: float, r: Color) -> void: _y(Vector2(x - Ciz.en(s, b) / 2, y), s, b, r)
func _draw() -> void:
	if gor <= 0.0: return
	modulate.a = gor
	var ak := lerpf(1.0, 0.5, clampf(k_ol, 0, 1)) * (1.0 - delir * 0.5); _zemin(ak)
	# rakip ve sen (bir piksel = 1.8; Magnus 2.4: karsinda buyuk durur)
	var ds := boss.get_size() * 1.8      # butun koc portreleri ayni kesim (Flow sahnesinden)
	var dm := Vector2(sin(z * 2.6) * 16.0 * odak, 0) + Vector2(roundf((boss_x - (46.0 if K.ad == "MAGNUS" else 0.0) - atil * 12.0 + d_kac * 16.0) / 1.8) * 1.8, 204.0 - ds.y) + Vector2(sal.x * float(d_flas > 0.0 or d_kac > 0.0), 0); var dr := Color.WHITE * lerpf(0.75, 1.0, ak); dr.a = 1.0
	if boss_a < 1.0: dr.a = floorf(boss_a * 5.0) / 5.0
	if not deli: draw_texture_rect(boss, Rect2(dm, ds), false, dr)
	yuz_r = Rect2(dm, ds)
	if d_flas > 0.0: draw_texture_rect(boss, Rect2(dm, ds), false, Color(1, 0.25, 0.2, d_flas))
	var bs := ben.get_size() * (1.8 if ben.get_width() < 100 else 0.62); var bm := Vector2(96 + sal.x * float(dokunulmaz > 0.0), 204.0 - bs.y)
	var bk := lerpf(1.0, 0.5, clampf(k_ol, 0, 1)); draw_texture_rect(ben, Rect2(bm, bs), false, Color(bk, bk, bk)); if b_flas > 0.0: draw_texture_rect(ben, Rect2(bm, bs), false, Color(1, 0.25, 0.2, b_flas) if dokunulmaz > 0.0 else Color(1.6, 1.6, 1.6, b_flas))
	draw_rect(Rect2(-40, 204, 660, 160), Color.BLACK); draw_rect(Rect2(-40, 203.4, 660, 1.2), Color8(101, 96, 99))
	if boss_a > 0.5 and boss_x < 500.0: _oy(491, 222, K.ad, 19, BEYAZ)
	if bar_a > 0.5: draw_rect(Rect2(449, 228, 84, 7), Color8(30, 30, 30)); draw_rect(Rect2(449, 228, 84.0 * d_can_y / K.can, 7), Color8(120, 112, 124))
	if ruh_yol >= 0.0:      # Magnus'un sahi sana gelir, yolda kizarir
		var rm := Vector2(486, 130).lerp(Vector2(150, 150), ruh_yol) - Vector2(0, sin(ruh_yol * PI) * 60.0); draw_texture_rect(sv.ui.kucuk.k, Rect2(rm - Vector2(16, 16), Vector2(32, 32)), false, BEYAZ.lerp(KIZIL, ruh_yol))
	# TP bari
	if bar_a > 0.5:
		_y(Vector2(14, 52), "TP", 32, BEYAZ); _y(Vector2(14, 76), "%d%%" % int(tp), 20, BEYAZ)
		draw_rect(Rect2(56, 24, 22, 168), Color8(30, 30, 30)); var h := 168.0 * tp_y / 100.0
		if h > 1.0: draw_rect(Rect2(56, 192.0 - h, 22, h), Color8(238, 120, 30) if tp < 100.0 else SARI); draw_rect(Rect2(56, 192.0 - h, 22, 1.8), Color8(255, 236, 190))
		draw_rect(Rect2(56, 24, 22, 168), Color8(101, 96, 99), false, 1.8)
	# kutu
	if k_ol > 0.02:
		draw_set_transform(ORTA + sal + Vector2(sin(z * 13.0), cos(z * 10.0)) * 2.5 * odak, k_aci, Vector2(k_ol, k_ol)); var o := -BOY / 2
		draw_rect(Rect2(o, BOY), Color.BLACK)
		for j in 5: for i in 8: if (i + j) % 2 == 0: draw_rect(Rect2(o + Vector2(i, j) * KARE, Vector2(KARE, KARE)), Color8(24, 24, 24))
		for k in tas:
			if k.t >= uyari + 0.15: continue
			if k.t < 0.0: continue
			for i in (5 if k.dik else 8): _uyar(o, Vector2i(k.s, i) if k.dik else Vector2i(i, k.s), uyari - k.t)
		for y in yur:
			if y.t < 0.0: continue
			for i in y.kar.size():
				var q: Vector2i = y.kar[i]; if y.git and y.ad != "n" and i < y.uzk.size() and y.uz > y.uzk[i] + 6.0: continue
				_uyar(o, q, 0.0 if y.git else _bek(y) - y.t)
		for a in alan:
			if a.t < 0.0: continue
			for q in a.kar:
				if a.t >= a.uy: draw_rect(Rect2(o + Vector2(q) * KARE, Vector2(KARE, KARE)), Color(0.80, 0.10, 0.08, 0.6))      # yanan alan: altindaki tahta seçilsin
				else: _uyar(o, q, a.uy - a.t)
		if not piyon.is_empty():
			var kl: float = piyon.sure - piyon.t; var pm := o + _mer(piyon.k)
			draw_rect(Rect2(pm - Vector2(11, 11), Vector2(22, 22)), SARI if kl > 0.9 or int(kl * 12.0) % 2 == 0 else Color(1, 0.16, 0.12), false, 1.8); draw_texture_rect(sv.ui.kucuk.p, Rect2(pm - Vector2(9, 9), Vector2(18, 18)), false, BEYAZ)
		draw_rect(Rect2(o, BOY).grow(1.5), CERCEVE, false, 3.0)
		if can > 0 and (dokunulmaz <= 0.0 or int(dokunulmaz * 14.0) % 2 == 0): draw_texture_rect(sv.ui.kucuk.k, Rect2(o + yer - Vector2(9, 9.5), Vector2(18, 18)), false, ruh)
		draw_set_transform(Vector2.ZERO)
	for k in tas:
		if k.t < uyari: continue
		var p := _yer(k); var dis := maxf(maxf(-p.x, p.x - BOY.x), maxf(-p.y, p.y - BOY.y)); _tas(k.ad, ORTA - BOY / 2 + p, clampf(1.0 - dis / 18.0, 0.0, 1.0))
	for y in yur:      # sapka varken atlar zor secilir
		var dis := maxf(maxf(-y.p.x, y.p.x - BOY.x), maxf(-y.p.y, y.p.y - BOY.y)); var a := clampf(1.0 - dis / 18.0, 0.0, 1.0) * (clampf(y.t * 5.0, 0.0, 1.0) if y.ilk else 1.0)
		if sapka > 0.0: a *= 0.35
		_tas(y.r, ORTA - BOY / 2 + y.p - Vector2(0, y.h), a)
	for k in gpt_kale: _tas("r", k.a.lerp(k.b, k.t) - Vector2(0, sin(k.t * PI) * 50.0), 0.95)
	for a in alan:      # acik hattaki kale, acmazdaki fil, yildizdaki vezir
		if a.t < 0.0: continue
		for q in a.rp: _tas(a.r, ORTA - BOY / 2 + _mer(q), clampf((a.t - a.uy * 0.4) * 4.0, 0.0, 0.5 if a.get("desen", "") == "yildiz" else 1.0))      # vezir sahini ortmesin
	if not fs.is_empty():
		for i in 8:
			if fs.l[i] == "": continue
			var sl: int = (i + int(fs.t * 16.0)) % 8 if fs.t < 0.6 else i      # dizilirken yer degistirir
			var ft: String = fs.l[sl] if fs.l[sl] != "" else fs.l[i]; _tas(SAHTE[ft] if fs.sahte else ft, ORTA - BOY / 2 + Vector2((i + 0.5) * KARE, BOY.y + 15.0 if fs.alt else -15.0), 1.0, 1.2)
	if sapka > 0.0:
		var sa := minf(1.0, (3.4 - sapka) * 4.0) * minf(1.0, sapka * 4.0); draw_rect(Rect2(ORTA - BOY / 2, BOY), Color(0, 0, 0, 0.0)); var hs := Vector2(78, 34) * 1.8; draw_texture_rect_region(boss, Rect2(ORTA + Vector2(-hs.x / 2, -BOY.y / 2 - hs.y * 0.62 - (1.0 - sa) * 50.0), Vector2(hs.x, 21.0 * 1.8)), Rect2(0, 0, 78, 21), Color(1, 1, 1, sa))
	if not ucan.is_empty():
		var o2: float = clampf(ucan.t / 0.5, 0, 1); draw_set_transform(Vector2(150, 140).lerp(Vector2(486, 130), o2) - Vector2(0, sin(o2 * PI) * 70.0), o2 * 9.0, Vector2.ONE); draw_texture_rect(sv.ui.kucuk.p, Rect2(-14, -14, 28, 28), false); draw_set_transform(Vector2.ZERO)
	# panel
	var ust := roundf(lerpf(220.0, 198.0, ease(menu_g, 0.5)))
	draw_rect(Rect2(148, ust, 276, 265 - ust), Color.BLACK); draw_rect(Rect2(148, ust, 276, 265 - ust), Color8(101, 96, 99), false, 2.4)
	var by := ust + 19.0
	draw_texture_rect(sv.ui.kucuk.k, Rect2(155, by - 10, 18, 18), false, ruh); _y(Vector2(178, by + 7), ben_ad if ben_ad != "" else hik.isim, 25.2, BEYAZ)
	_y(Vector2(296, by + 7), "HP", 17, BEYAZ); draw_rect(Rect2(316, by - 2, 98, 10), Color8(30, 30, 30)); draw_rect(Rect2(316, by - 2, 98.0 * can_y / Z.can, 10), Color8(120, 112, 124) if can > Z.can * 0.3 else Color8(196, 160, 60))
	var cs := "%d / %d" % [can, Z.can]; _y(Vector2(414 - Ciz.en(cs, 17), by - 5), cs, 17, BEYAZ if can > Z.can * 0.3 else SARI)
	if menu_g > 0.5:
		for i in 5:
			var m := Vector2(188 + i * 49.0, 248); var r: Color = SOLUK if not i in izin else TURUNCU
			if i == sec and durum != "": r = (SARI if durum == "menu" else SARI.darkened(0.25)) if i in izin else Color8(140, 130, 130)
			elif i == 3 and i in izin and _razi() and durum == "menu": r = SARI if int(z * 3.0) % 2 == 0 else TURUNCU      # beraberligi kabul edecek
			draw_rect(Rect2(m - Vector2(21, 14), Vector2(42, 28)), Color.BLACK); draw_rect(Rect2(m - Vector2(21, 14), Vector2(42, 28)), r, false, 1.8)
			draw_texture_rect(sv.ui.kucuk[["r", "b", "p", "k", "n"][i]], Rect2(m - Vector2(8.5, 13), Vector2(17, 17)), false, r); _oy(m.x, m.y + 11.5, DUGME[i], 13, r)
	if not nis.is_empty():
		for i in 8: draw_rect(Rect2(152 + i * 34.0, 274, 34, 34), Color8(60, 60, 60) if i % 2 == 0 else Color8(26, 26, 26))
		draw_rect(Rect2(152 + nis.k * 34.0, 274, 34, 34), SARI, false, 1.8); draw_rect(Rect2(152, 274, 272, 34), CERCEVE, false, 1.8)
		_y(Vector2(28, 296), "Tap" if sv.mobil.acik and not sv.mobil.ayar.tuslu else ("Press OK" if sv.mobil.acik else "Press Z"), 22, SARI); _y(Vector2(436, 296), "on the king", 19, Color8(158, 146, 146))
		draw_texture_rect(sv.ui.kucuk.k, Rect2(159 + nis.k * 34.0, 281, 20, 20), false, Color8(140, 140, 140)); _tas("r", Vector2(169 + nis.x * 34.0, 291), 1.0, 1.8)
	for i in liste.size():
		var r: Color = BEYAZ if liste[i][2] else SOLUK
		if i == l_sec: r = SARI if liste[i][2] else r; draw_texture_rect(sv.ui.kucuk.k, Rect2(22 + i / 3 * 138.0, 271 + i % 3 * 18.0, 14, 14), false, BEYAZ)
		_y(Vector2(42 + i / 3 * 138.0, 284 + i % 3 * 18.0), liste[i][0], 22, r)
	if not liste.is_empty():
		var l: PackedStringArray = liste[l_sec][1].split("\n")
		for i in l.size(): _y(Vector2(296, 286 + i * 20.0), l[i], 19, Color8(158, 146, 146))
	for s in sayilar:
		var v: Vector2 = s.p - Vector2(0, 20.0 * ease(minf(s.t * 2.0, 1.0), 0.3)); var r: Color = s.r; r.a = clampf((1.0 - s.t) * 3.0, 0, 1)
		for q in [Vector2(-1.5, 0), Vector2(1.5, 0), Vector2(0, -1.5), Vector2(0, 1.5)]: _y(v + q, s.s, 30, Color(0, 0, 0, r.a))
		_y(v, s.s, 30, r)
## Arka plan: her kocun tasi kendi kuraliyla yurur. David duz, Sloane capraz, Ruben L, Magnus hepsi bir halkada (Levy'nin dagilan halkasinin duzgun hali).
## Her sey 1.8'lik izgaraya oturur, donmez, bukulmez. Yari candan sonra hizlanir.
func _golge(ad: String, b: int, m: Vector2, r: Color) -> void:      # m: alt orta
	var t: Texture2D = tasx[ad + str(b)]; var g := t.get_size() * 1.8; draw_texture_rect(t, Rect2(((m - Vector2(g.x / 2, g.y)) / 1.8).round() * 1.8, g), false, r)
func _dama(kr: float, kay_x: float, r: Color, yanlis := false) -> void:
	for j in 5: for i in range(-1, 14):
		var c := (i + j) % 2 == 0
		if yanlis and posmod(hash(Vector3i(i, j, tur_no)), 9) == 0: c = not c      # freestyle: her turda baska kareler yanlis renk
		if c: draw_rect(Rect2(roundf((i * kr + kay_x) / 1.8) * 1.8, 203.4 - (j + 1) * kr, kr, kr), r)
var serit: ImageTexture; var tur_no := 0; var zz := 0.0
func _zemin(ak: float) -> void:      # ilk VS David'deki gibi: yatik satranc tahtasi, yavasca kayar; saldirida kararir
	var kr := 44.0; var kay := fposmod(z * 5.0, kr * 2.0)
	draw_set_transform(Vector2(288, 110), -0.2, Vector2.ONE)
	for j in range(-5, 6): for i in range(-9, 10):
		if (i + j) % 2 == 0: draw_rect(Rect2(i * kr + kay, j * kr, kr, kr), Color8(30, 29, 29) * ak)
	draw_set_transform(Vector2.ZERO)
	var t2 := Color8(62, 60, 60) * ak; var t3 := Color8(42, 40, 40) * ak; t2.a = 1.0; t3.a = 1.0      # eski surumdeki gibi her kocun kendi tasi gecer
	match kim:
		"david":      # iki sira duz giden kale
			for i in 5: _golge("r", 36, Vector2(674.0 - fposmod(i * 153.0 + 60.0 + zz * 9.0, 765.0), 118), t3)
			for i in 5: _golge("r", 64, Vector2(fposmod(i * 153.0 + zz * 14.0, 765.0) - 90.0, 203.4), t2)
		"sloane":      # caprazda inip cikan filler
			for i in 4: var a := fposmod(i / 4.0 + zz * 0.018, 1.0); _golge("b", 36, Vector2(-60.0 + a * 700.0, 350.0 - a * 330.0), t3)
			for i in 4: var a := fposmod(i / 4.0 + 0.1 + zz * 0.025, 1.0); _golge("b", 64, Vector2(640.0 - a * 700.0, 40.0 + a * 330.0), t2)
		"ruben":      # atlar L cizerek ziplar: iki ileri, bir yana
			var f := zz / 2.3; var n := floorf(f); var u := ease(clampf((f - n) * 4.0, 0.0, 1.0), -2.0)
			var yol := (n + u) * 86.4; var yan := 43.2 * (u if int(n) % 2 == 0 else 1.0 - u); var zip := sin(u * PI) * 25.0
			for i in 5: _golge("n", 36, Vector2(674.0 - fposmod(i * 151.2 + 70.0 + yol, 756.0), 75.0 + yan - zip), t3)
			for i in 5: _golge("n", 64, Vector2(fposmod(i * 151.2 + yol, 756.0) - 90.0, 203.4 - yan - zip), t2)
	var ha := (boss_a if K.ad == "MAGNUS" else delir) if kim == "magnus" else 0.0      # Magnus'un taslari etrafinda doner, Levy delirince geri gelir
	if ha > 0.0:
		var r2 := Color8(84, 82, 82) * ak * ha; r2.a = ha; var r3 := Color8(54, 52, 52) * ak * ha; r3.a = ha
		for i in 16: var a := i * TAU / 16.0 - zz * 0.13; _golge("p", 17, Vector2(462, 136) + Vector2(cos(a), sin(a)) * 138.0, r3)
		for i in 8: var a := i * TAU / 8.0 + zz * 0.22; _golge("rnbqkbnr"[i], 17, Vector2(462, 136) + Vector2(cos(a), sin(a)) * 102.0, r2)
## Dovus taslari 17 piksel; o: piksel boyu (1.8 oyun birimi = uc ekran pikseli)
func _tas(ad: String, m: Vector2, a: float, o := 1.8) -> void:
	if a <= 0.0: return
	var t: Texture2D = tasx[ad + "17"]; var b := t.get_size() * o; draw_texture_rect(t, Rect2((m - b / 2).snapped(Vector2(0.6, 0.6)), b), false, Color(1, 1, 1, a))

## Concentrate: kutunun ve yuzun ustune ekrani bulandiran iki dikdortgen (golge/odak.gdshader).
func _bulan_isle() -> void:
	if odak <= 0.0 and bulan.is_empty(): return
	if bulan.is_empty():
		var m := ShaderMaterial.new(); m.shader = load("res://golge/odak.gdshader")
		for i in 2: var c := ColorRect.new(); c.material = m; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(c); bulan.append(c)
	bulan[0].material.set_shader_parameter("g", odak); bulan[0].material.set_shader_parameter("t", z)
	for c in bulan: c.visible = odak > 0.01
	bulan[0].position = ORTA - BOY / 2 - Vector2(12, 12); bulan[0].size = BOY + Vector2(24, 24)
	bulan[1].position = yuz_r.position - Vector2(12, 4); bulan[1].size = yuz_r.size + Vector2(24, 8)
