extends Node2D
## Baslangic ekrani (Story Mode / Free Play) ve hikayenin acilisi (Miraz'in metni, 14.12.2026).
## Sahneler: gorsel/hikaye/*.png, 160x90, 5 ton. Yazi alttaki siyah seritte; reklamda telefonun solunda.
## Arayuz burada DUZ durur (Miraz, 14.12.2026): titrek yazi ve cizgi yalniz Levy dovusunde. Yalniz cizimler kipirdar, koc ekrani haric.
## Koc secimi hareketli: isik hunisi secili koca kayar. Sira (Miraz): David zorunlu, sonra Sloane ve Ruben istenen sirayla, sonra Magnus. Levy cevap vermez.
const Ciz = preload("res://betik/ciz.gd")
const BEYAZ := Color8(225, 212, 212); const SOLUK := Color8(150, 138, 138); const SARI := Color8(255, 232, 70); const KIZIL := Color(1, 0.05, 0.06)
const AD_BOY := 8
const KOC := ["David", "Sloane", "Ruben", "Magnus", "Levy"]; const KOC_X := [25.5, 59.0, 86.0, 113.0, 140.0]
const KOC_AC := ["Your first coach.", "She doesn't look impressed.", "He brought his own hat.", "He looks busy.", "He's looking right at you."]
const KOC_SOZ := ["* David: \"Alright, %s, let's turn\n  those blunders into brilliancies!\"", "* Sloane: \"Okay, %s. First we learn\n  how to stop hanging pieces.\"", "* Ruben: \"Relax, %s. Nobody gets mated\n  in four moves twice.\""]
## Mod secme ekrani: duzen ve yazilar kullanicinin cizdigi rehberden (14.12.2026). Ekran capraz bolunur.
const MOD := [["STORY MODE", "Play the game while\nwatching the story unfold.\nPlay this on your first\nplaythrough."], ["FREE PLAY", "Skip the cutscenes\nand challenge\nyourself with just\nthe bosses."]]
var mod_sol: Texture2D = load("res://gorsel/hikaye/mod_sol.png"); var mod_sag: Texture2D = load("res://gorsel/hikaye/mod_sag.png")
const IZGARA := ["ABCDEFG", "HIJKLMN", "OPQRSTU", "VWXYZ"]      # alt satirin sonu: BACK ve DONE
enum E { YOK, MENU, AD, SAHNE, KOC, DERS, MOD, SOR, TEL }
const LOGO1 := [[0, 21], [23, 21], [46, 21], [69, 21], [92, 22], [116, 27]]      # baslik_1.png icindeki harfler (hikaye/baslik_yap.py)
const ZOR_L := [["Easy", "More HP. Slower attacks."], ["Medium", "The way David teaches it."], ["Hard", "Less HP. Faster attacks. Levy gets worse too."]]
const BOSS_L := [["Levy", "The main event. Stockfish is in there too."], ["Magnus", "Freestyle. Nothing is where it should be."], ["Ruben", "Knights. And a hat."], ["Sloane", "Bishops. Don't hang your pawn."], ["David", "Rooks in straight lines."], ["Friend", "The one who beat you in four moves."]]
const KAYIT := "user://hikaye.cfg"
const KILIT := ["", "Locked. David teaches the first lesson.", "Locked. David teaches the first lesson.", "Locked. Finish all three lessons first."]
static var isim := ""; static var bitti := []; static var zorluk := 1; static var skor := {}; static var dost_ad := ""      # dost_ad: seni 4 hamlede yenen arkadas, adini sen koyarsin      # bitti: yenilen rakipler, sirayla. Kayitta durur
var logo1: Texture2D = load("res://gorsel/hikaye/baslik_1.png"); var logo2: Texture2D = load("res://gorsel/hikaye/baslik_2.png")
var tel := []; var tel_hazir := false; var tel_gec := false; var tel_saat := ""; var tel_a := 0.0      # E.TEL: telefondaki bildirimler [kimden, yazi, yas]
var yuzler := []; var sor_geri := false; var soru := ""; var sl := []      # E.SOR: soru ve [ad, aciklama]
var sv                         # savas.gd
var e := E.YOK; var t := 0.0
var resim := TextureRect.new(); var gm := ShaderMaterial.new()
var sec := 0; var kay := 0.0   # menude secilen ve imlecin yumusak yeri
var hc := Vector2i.ZERO        # isim ekraninda secili kutu
var izgara := false            # isim ekraninda oklarla geziliyor: Z/X tus gibi, harf degil
var metin := ""; var harf := 0.0; var yer := "alt"; var perde_ses := 0.7; var gecildi := false
var koc_i := 0; var koc_x := 25.5; var koc_v := 0.0; var kacir := 0.0
var ders                       # ders.gd: David dovusu, yazisini burasi yazar
var isik_ac := false
var basildi := -1.0            # reklamda dugmeye basilan an
var ad_soru := "What is your name?"; var upg := 0.0; var rovans := false      # upg: bos koc listesindeki Upgrade dugmesi; rovans: Levy bitti, sira okulda
signal onay

func _ready() -> void:
	for i in BOSS_L.size(): yuzler.append(load("res://gorsel/hikaye/%s_yuz.png" % _boss(i)))      # bellekte kalmali: cizimde yuklenen resim hemen silinir
	z_index = 12; gm.shader = load("res://golge/hikaye.gdshader")
	resim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; resim.stretch_mode = TextureRect.STRETCH_SCALE; resim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resim.size = Vector2(576, 324); resim.material = gm; resim.show_behind_parent = true; resim.visible = false; resim.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(resim)

# ---------------------------------------------------------------- akis
## Baslangic ekrani. true: hikaye, false: serbest oyun.
func baslik() -> bool:
	_kes("menu"); gm.set_shader_parameter("isik", 0.0); gm.set_shader_parameter("levy", load("res://gorsel/levy.png")); isik_ac = false
	e = E.MENU; t = 0.0; sec = 0; kay = 0.0
	await onay
	sv.ses.cal("onay"); e = E.YOK; gm.set_shader_parameter("yuz", 0.0); 
	await _parla(0.0); resim.visible = false
	e = E.MOD; t = 0.0; sec = 0; kay = 0.0
	await onay
	sv.ses.cal("onay"); t = 100.0      # secilen taraf ekrani kaplar
	await _sn(0.55); e = E.YOK
	return sec == 0
## Secenek ekrani: secilenin sirasini verir.
func _sor(q: String, l: Array, i := 0, geri := false) -> int:      # geri: X ile cikilir, -1 doner
	sor_geri = geri; e = E.SOR; soru = q; sl = l; sec = i; t = 0.0; harf = 0.0
	await onay
	sv.ses.cal("onay"); var c := sec; e = E.YOK; await _sn(0.35); return c
## Dovus aralarinda telefon: bildirimler tek tek duser. l: [kimden, yazi]
func _telefon(saat: String, l: Array, isik := 0.8) -> void:      # yatak odasi arkada, her gece biraz daha karanlik
	_kes("oda"); resim.position.x = -130.0; gm.set_shader_parameter("isik", isik)
	tel = []; tel_saat = saat; tel_a = 0.0; tel_hazir = false; e = E.YOK; sv.ses.calgi("hikaye", -12.0); await _sn(0.9)
	e = E.TEL; await _sn(0.7)
	for i in l.size():
		var a: Array = l[i]
		tel.append([a[0], a[1], 0.0]); t = 0.0; tel_gec = false; sv.ses.cal("sec", 1.5); sv.mobil.titre(20)
		if a[0] == "Levy": sv.ses.kis(0.1)
		if i == l.size() - 1: break
		var bek := 2.4 if l[i + 1][0] == "Levy" or a[1] == "Levy is typing..." else 1.3      # bildirimler kendiliginden duser, OK hizlandirir
		while t < bek and not (tel_gec and t > 0.3): await get_tree().process_frame
	await _sn(0.5); tel_hazir = true; t = 0.0
	await onay
	sv.ses.cal("geri"); e = E.YOK; resim.visible = false; await _sn(0.5)
func _kaydet() -> void:
	var c := ConfigFile.new(); c.set_value("hikaye", "isim", isim); c.set_value("hikaye", "bitti", bitti); c.set_value("hikaye", "zorluk", zorluk); c.set_value("hikaye", "skor", skor); c.set_value("hikaye", "dost", dost_ad); c.save(KAYIT)
func _kayit_oku() -> bool:
	var c := ConfigFile.new()
	if c.load(KAYIT) != OK or str(c.get_value("hikaye", "isim", "")) == "": return false
	isim = str(c.get_value("hikaye", "isim")).left(AD_BOY); zorluk = clampi(int(c.get_value("hikaye", "zorluk", 1)), 0, 2)
	var sk = c.get_value("hikaye", "skor", {}); skor = sk if sk is Dictionary else {}      # {koc: {s: mat|baris, v: vurulma}}; eski kayitta yok
	dost_ad = str(c.get_value("hikaye", "dost", "")).left(AD_BOY)
	bitti = Array(c.get_value("hikaye", "bitti", [])).filter(func(a): return a in ["david", "sloane", "ruben", "magnus", "levy"]); return true
static func kaydi_sil() -> void: DirAccess.remove_absolute(KAYIT)
func _siradaki() -> String:
	var l := ["sloane", "ruben"].filter(func(a): return not a in bitti)
	if "levy" in bitti: return "the rematch"
	return "David" if not "david" in bitti else (("Sloane or Ruben" if l.size() == 2 else l[0].capitalize()) if l.size() > 0 else ("Magnus" if not "magnus" in bitti else "Levy"))
## Hikaye: Levy dovusune kadar. Bitince savas.gd Levy'yi acar.
func oyna() -> void:
	var yeni := true
	if _kayit_oku(): yeni = await _sor("%s, you left a game open." % isim, [["Continue", "Next: %s." % _siradaki()], ["New game", "Starts over. Your old game is lost."]]) == 1
	if yeni: await _acilis()
	if "levy" in bitti: rovans = true; metin = ""; e = E.YOK; return      # savas.gd okul() cagirir
	if bitti.size() >= 4:
		ders = preload("res://betik/ders.gd").new(); ders.hik = self; ders.sv = sv; ders.kur("magnus", zorluk); add_child(ders); await ders.devir(); ders.queue_free(); ders = null
	while bitti.size() < 4:
		await _koc_sec()
		var ad: String = KOC[koc_i].to_lower()
		await _ac(ad)
		if ad == "magnus":
			for l in ["* Magnus: \"So you beat all three of them.\"", "* Magnus: \"I have been waiting for a player\n  who can fill my shoes.\"", "* Magnus: \"I am done with normal chess.\n  After this I only play freestyle.\"", "* Magnus: \"So I challenge you, %s.\"" % isim]: await _soz(l, 0.85)
		else: await _soz(KOC_SOZ[koc_i] % isim, 1.05)
		await _kapa(); resim.visible = false
		var bil := false
		if ad == "david": metin = ""; e = E.YOK; bil = await _sor("Do you know how to play?", [["Teach me", "David explains the buttons."], ["I know this", "Straight to the fight."]]) == 1
		await _dovus(ad, true, not bil)
		if bitti.size() < 4: await _ara(bitti.size())
	metin = ""; e = E.YOK
## Koclar arasi: hayat devam ediyor, hedef hep ayni arkadas.
func _ara(n: int) -> void:
	match n:
		1:
			_kes("oda"); var w := create_tween(); w.tween_method(func(v): gm.set_shader_parameter("isik", v), 0.0, 0.55, 0.6); await w.finished      # gece: oda karanlik
			for l in ["* That night.", "* You play one more game.\n* You lose it.", "* You play one more game."]: await _soz(l, 0.7)
		2:
			await _ac("sinif")
			for l in ["* Next day. Math class.", "* You do knight puzzles\n  under the desk.", "* The teacher takes your phone."]: await _soz(l, 0.7)
		3:
			await _ac("koridor")
			for l in ["* You see him in the hallway.", "* \"Hey, %s. Still four moves?\"" % isim, "* You walk past him.\n* You open the app."]: await _soz(l, 0.7 if l[2] != "\"" else 1.0)
	await _kapa(); resim.visible = false
func kazandi(d) -> void: skor[d.kim] = {"s": d.sonuc, "v": d.toplam_vurulma}; bitti.append(d.kim); _kaydet()      # ders.gd cagirir
func _dovus(ad: String, hik_mi: bool, anlat := true) -> void:
	ders = preload("res://betik/ders.gd").new(); ders.hik = self; ders.sv = sv; ders.ogret = hik_mi; ders.anlat = anlat
	ders.kalan = ["sloane", "ruben"].filter(func(a): return a != ad and not a in bitti) if hik_mi else []
	ders.kur(ad, zorluk); add_child(ders)
	await ders.oyna()
	sv.ses.kis(0.5); ders.queue_free(); ders = null; metin = ""; await _sn(0.4)
## Serbest oyun: rakip secilir. true: Levy, yani eski oyunun tamami.
func _boss(i: int) -> String: return "arkadas" if BOSS_L[i][0] == "Friend" else BOSS_L[i][0].to_lower()      # Friend: rovanstaki arkadas
func serbest() -> bool:
	var i := 0
	while true:
		i = await _sor("Who do you want to play?", BOSS_L, maxi(i, 0), true)
		if i < 0: return false
		if i == 0: return true
		var z: int = await _sor("How hard?", ZOR_L.slice(0, 2) + [["Hard", "Less HP. Faster attacks."]], 1, true)
		if z < 0: continue
		zorluk = z; isim = "YOU"
		while true:
			await _dovus(_boss(i), false); sv.ses.calgi("hikaye", -9.0)
			var k: int = await _sor("Good game.", [["Play again", "Same opponent."], ["Other opponent", "Back to the list."], ["Title screen", "Back to the title."]], 0)
			if k == 2: return false
			if k == 1: break
	return false
func _acilis() -> void:
	e = E.AD; t = 0.0; hc = Vector2i.ZERO; izgara = false; isim = ""; bitti = []; skor = {}
	await onay
	sv.ses.cal("onay"); e = E.YOK; resim.visible = false; await _sn(0.4)
	metin = ""; e = E.YOK; await _sn(0.2)
	zorluk = await _sor("Choose your difficulty.", ZOR_L, 1); await _sn(0.4)
	# 1: arkadaslar
	await _ac("arkadaslar")
	await _soz("* You are hanging out with your friends.", 0.7)
	await _soz("* \"Hey, %s. How good are you at chess?\"" % isim, 1.0)
	await _soz("* \"Eh, you know.\"", 0.55)
	await _soz("* \"Not TOO good.\"", 0.55)
	await _soz("* \"Let's duel and see what you've got!\"", 1.0)
	# 2: duello, hizli kesmeler, bir anda mat
	await _ac("duello")
	await _soz("* You sit down. You get the white pieces.", 0.7)
	metin = ""
	for p in [Vector3(0.17, 0.17, 0.34), Vector3(0.33, 0.42, 0.34), Vector3(0.60, 0.14, 0.34), Vector3(0.36, 0.46, 0.25), Vector3(0.22, 0.20, 0.25), Vector3(0.64, 0.18, 0.25), Vector3(0.37, 0.48, 0.16)]:
		gm.set_shader_parameter("kes", p); sv.ses.cal("firlat", randf_range(0.9, 1.25))
		await _sn(0.42 - p.z * 0.15 if p.z > 0.3 else 0.24)
	_kes("mat"); sv.ses.sus(); sv.ses.cal("vurus"); sv.sars = 0.9
	await _sn(0.9)
	await _soz("* Checkmate.", 0.6)
	await _soz("* It took four moves.", 0.7)
	await _kapa()
	# 4: eve donus
	await _ac("donus")
	await _soz("* You walk home.", 0.7)
	await _soz("* Your ego is a little behind you.", 0.7)
	await _kapa()
	# 5: yatak odasi
	await _ac("oda")
	await _soz("* You pull out your phone.", 0.7)
	await _soz("* You are going to learn this game.", 0.7)
	await _kapa()
	# 6: reklam
	sv.ses.calgi("hikaye", -9.0)
	basildi = -1.0; yer = "sol"
	await _ac("reklam")
	await _soz("Chess.com\n\nExperience\nchess like\nnever before.", 1.1)
	basildi = t; sv.ses.cal("onay"); await _sn(0.7)
	await _kapa(); yer = "alt"; await _sn(0.5)
	_kaydet()
## 7: koc secimi. Yenilenler ve kilitliler secilemez (_acik).
func _koc_sec() -> void:
	sv.ses.calgi("hikaye", -9.0); _kocu_kur(); koc_i = 0 if bitti.is_empty() else {1: 1, 2: 1 if not "sloane" in bitti else 2, 3: 3}[bitti.size()]
	if bitti.size() >= 2:      # isik bir an Levy'nin ustunde kalir, sonra siradaki koca kayar
		var hed := koc_i; koc_i = 4; koc_x = KOC_X[4]; _levy_golge(); await _parla(1.0); await _sn(0.9); koc_i = hed; _levy_golge(); await _sn(0.6)
	else: koc_x = KOC_X[koc_i]; await _parla(1.0)
	var l: Array = {0: ["* Pick a coach."], 1: ["* Two coaches left. Pick one."], 2: ["* One coach left."], 3: ["* Magnus is unlocked."]}[bitti.size()]
	for m in l: await _soz(m, 0.7)
	metin = ""; e = E.KOC; harf = 0.0; t = 0.0
	await onay
	sv.ses.cal("onay"); e = E.SAHNE
	await _sn(0.5); await _kapa(); gm.set_shader_parameter("koc", 0.0)
func _levy_golge() -> void: sv.ses.perde(0.7 - 0.05 * bitti.size() if koc_i == 4 else 1.0, 0.6)      # isik Levy'deyken muzik agirlasir
func _acik(i: int) -> bool:
	if i == 4 or KOC[i].to_lower() in bitti: return false
	return i == 0 or (i < 3 and "david" in bitti) or (i == 3 and bitti.size() == 3)
## 1-0'dan sonra (Miraz): bos koc listesi ve paywall, uyku, sabah arkadasi arar, okulda rovans. true: oyun bitti, kayit silinir.
func kapanis() -> bool:
	if isim == "": _kayit_oku()
	if not "levy" in bitti: bitti.append("levy"); _kaydet()
	await _sn(0.6); sv.ses.calgi("hikaye", -12.0)
	e = E.SAHNE; resim.visible = false; metin = ""
	var w := create_tween(); w.tween_property(self, "upg", 1.0, 1.2); await w.finished
	await _soz("* The coach list is empty.", 0.7)
	await _soz("* Upgrade to get the full adventure!", 1.3)
	await _soz("* You turn off your phone.\n* You go to sleep.", 0.7)
	w = create_tween(); w.tween_property(self, "upg", 0.0, 0.5); await w.finished; metin = ""; await _sn(0.6)
	await _ac("sabah")
	await _soz("* The next morning.", 0.7)
	await _soz("* You open your contacts.", 0.7)
	if dost_ad == "": await _soz("* You look for the friend who beat you\n  in four moves.", 0.7)      # isim sorusu kimi sordugunu belli etsin
	await _kapa(); resim.visible = false
	if dost_ad == "":      # adini oyuncu koyar (Miraz)
		var ben := isim; isim = ""; ad_soru = "Who are you calling?"; e = E.AD; t = 0.0; hc = Vector2i.ZERO; izgara = false
		await onay
		sv.ses.cal("onay"); dost_ad = isim; isim = ben; ad_soru = "What is your name?"; e = E.YOK; _kaydet(); await _sn(0.4)
	await _ac("sabah")
	await _soz("* You call %s." % dost_ad.capitalize(), 0.7)
	await _soz("* \"I'm ready for a rematch.\"", 0.55)
	await _soz("* %s: \"You bet. Meet me\n  by the school at two.\"" % dost_ad.capitalize(), 1.0)
	await _kapa(); resim.visible = false
	return await okul()
## Okul: hazir misin, iki hak, sonlar. Kayittan devam edince de buradan baslar.
func okul() -> bool:
	if isim == "": _kayit_oku()
	var d := dost_ad.capitalize(); sv.ses.calgi("hikaye", -9.0)
	await _ac("okul")
	await _soz("* %s is already there.\n* Wooden board. A real clock." % d, 0.7)
	await _soz("* %s: \"So, are you ready\n  for our match?\"" % d, 1.0)
	await _kapa(); resim.visible = false; metin = ""; e = E.YOK
	var c: int = await _sor("Are you ready?", [["I was born ready.", "A harder match."], ["Yes, all ready.", "A normal match."], ["I'm not.", "Saves the game.\nCome back when you're ready."]], 1)
	if c == 2:
		await _soz("* %s: \"I'll be here.\"" % d, 1.0); metin = ""; e = E.YOK; await _sn(0.4); return false
	var z := mini(zorluk + 1, 2) if c == 0 else zorluk; var son := ""
	for hak in 2:      # Miraz: en fazla iki deneme
		son = await _rovans_dovus(z)
		if son == "mat" or hak == 1: break
		sv.ses.calgi("hikaye", -12.0)
		if await _sor("Checkmate.", [["Try One Last Time", "The last attempt."], ["Accept Defeat", "%s wins." % d]], 0) == 1: break
	if son == "mat":      # ZAFER: mat, el sikisma, eve yuruyus; acilistaki ego satirinin tersi
		await _ac("okul_zafer"); sv.ses.sus(); sv.ses.cal("vurus")      # Miraz: rovans okulda, acilisin ic mekan resimleri degil
		await _soz("* Checkmate.", 0.6)
		await _soz("* %s stares at the board." % d, 0.7)
		await _soz("* %s: \"Okay. You actually got good.\"" % d, 1.0)
		await _soz("* %s shakes your hand.\n* %s: \"Same time tomorrow?\"" % [d, d], 1.0)
		await _kapa(); resim.visible = false
		sv.ses.calgi("son", -8.0); await _ac("donus")
		await _soz("* You walk home.", 0.7)
		await _soz("* Your ego is right next to you.", 0.7)
	else:      # YENILGI: acilis tekrar eder, oyunu ogrenmeye bastan baslarsin
		await _ac("okul_yenilgi"); sv.ses.sus(); sv.ses.cal("vurus")
		await _soz("* Checkmate.", 0.6)
		await _soz("* %s: \"Good game, %s.\"" % [d, isim], 1.0)
		await _kapa(); resim.visible = false
		sv.ses.calgi("son", -8.0); await _ac("donus")
		await _soz("* You walk home.", 0.7)
		await _soz("* Your ego is a little behind you.", 0.7)
		await _kapa(); resim.visible = false
		await _ac("oda")
		await _soz("* You pull out your phone.", 0.7)
		await _soz("* You are going to learn this game.\n* Again.", 0.7)
	await _kapa(); resim.visible = false
	await _sn(0.6)
	await _soz("* The end.", 0.7)
	metin = ""; e = E.YOK; await _sn(0.5); return true
func _rovans_dovus(z: int) -> String:
	ders = preload("res://betik/ders.gd").new(); ders.hik = self; ders.sv = sv; ders.ogret = false; ders.anlat = true
	ders.kur("arkadas", z); add_child(ders)
	await ders.oyna(); var s: String = ders.sonuc
	sv.ses.kis(0.5); ders.queue_free(); ders = null; metin = ""; await _sn(0.4); return s
## Bos listedeki tek dugme: koyu yesil, nefes alir gibi parlar.
func _upgrade() -> void:
	var a := upg; var p := 0.5 + 0.5 * sin(t * 3.0); var r := Rect2(288 - 150, 96, 300, 70)
	_orta("Pick a coach.", 40, 24, Color(SOLUK, a * 0.6))
	for i in 3: draw_rect(r.grow(4.0 + i * 5.0 * p), Color(0.25, 0.55, 0.15, a * (0.22 - i * 0.06) * p))
	draw_rect(r, Color(Color8(46, 92, 30), a)); draw_rect(r, Color(Color8(120, 190, 80), a), false, 1.8)
	_orta("Upgrade to get", 124, 22, Color(BEYAZ, a)); _orta("the full adventure!", 150, 22, Color(BEYAZ, a))

func _sn(s: float) -> void: await get_tree().create_timer(s).timeout
func _kes(ad: String) -> void:      # sahneyi aninda degistir
	e = E.SAHNE; metin = ""; resim.texture = load("res://gorsel/hikaye/%s.png" % ad); resim.visible = true
	gm.set_shader_parameter("kes", Vector3(0, 0, 1)); gm.set_shader_parameter("isik", 1.0)
	gm.set_shader_parameter("BOY", resim.texture.get_size()); gm.set_shader_parameter("guc", 0.0 if ad in ["koc_isik", "menu"] else 1.0); resim.position.x = 0.0; resim.position.y = {"donus": -26.0, "menu": -34.0}.get(ad, 0.0)
func _ac(ad: String) -> void: _kes(ad); await _parla(1.0)
func _kapa() -> void: metin = ""; await _parla(0.0)
func _parla(h: float) -> void:
	var w := create_tween(); w.tween_method(func(v): gm.set_shader_parameter("isik", v), 1.0 - h, h, 0.6); await w.finished
func _soz(s: String, p: float) -> void:
	e = E.SAHNE; metin = s; harf = 0.0; perde_ses = p
	await onay
func _kocu_kur() -> void:
	_kes("koc_isik"); gm.set_shader_parameter("isik", 0.0); gm.set_shader_parameter("koyu", load("res://gorsel/hikaye/koc_koyu.png")); gm.set_shader_parameter("koc", 1.0); koc_x = KOC_X[0]; koc_v = 0.0; koc_i = 0

# ---------------------------------------------------------------- tuslar
func _yaz(c: String) -> void:
	if isim.length() < AD_BOY: isim += c; sv.ses.cal("sec")
	else: sv.ses.cal("geri")
func _sil() -> void:
	if isim != "": isim = isim.left(-1); sv.ses.cal("geri")
func _bitti() -> void:
	if isim == "": sv.ses.cal("geri")
	else: onay.emit()
func kaciyor() -> bool: return ders != null and ders.oyun
func tus(ev: InputEventKey, ok: bool, iptal: bool, yon: Vector2i) -> void:
	match e:
		E.MENU:
			if t < 1.9: t = maxf(t, 1.9) if ok else t; return      # OK girisi atlar
			if ok: onay.emit()
		E.MOD:
			if t < 0.5 or t >= 100.0: return
			var y := clampi(sec + yon.x + yon.y, 0, 1)
			if y != sec: sec = y; sv.ses.cal("sec")
			elif ok: onay.emit()
		E.SOR:
			if t < 0.3: return
			if iptal and sor_geri: sec = -1; onay.emit(); return
			if yon.y != 0 or yon.x != 0: sec = posmod(sec + yon.y + yon.x, sl.size()); harf = 0.0; sv.ses.cal("sec")
			elif ok: onay.emit()
		E.TEL:
			if ok and tel_hazir: onay.emit()
			elif ok: tel_gec = true
		E.AD:
			# klavyeden dogrudan yazilir (unicode dolu gelir); ekran tuslari ve oklar izgarada gezer
			var c := char(ev.unicode).to_upper() if ev.unicode > 32 else ""
			if izgara and ok and t >= 0.5: _kutu_bas()      # oklarla geziyorsa Z basar, X siler (harf yazmaz)
			elif izgara and iptal and ev.physical_keycode != KEY_SHIFT: _sil()
			elif c != "" and "ABCDEFGHIJKLMNOPQRSTUVWXYZ".contains(c): _yaz(c); hc = Vector2i(6, 3); izgara = false
			elif ev.physical_keycode == KEY_BACKSPACE or (iptal and ev.physical_keycode != KEY_SHIFT): _sil()
			elif yon != Vector2i.ZERO:
				izgara = ev.physical_keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]; hc.y = posmod(hc.y + yon.y, 4)
				hc.x = posmod(hc.x + yon.x, 7); sv.ses.cal("sec")
			elif ok and t >= 0.5: _kutu_bas()
		E.SAHNE:
			if metin == "": return
			if harf < metin.length():
				if ok or iptal: harf = metin.length()
			elif ok: onay.emit()
		E.DERS: if ders: ders.tus(ok, iptal, yon)
		E.KOC:
			if t < 0.5: return
			if yon.x != 0:
				var y := clampi(koc_i + yon.x, 0, 4)
				if y != koc_i: koc_i = y; harf = 0.0; kacir = 0.0; sv.ses.cal("sec"); _levy_golge()
			elif ok:
				if _acik(koc_i): onay.emit()
				else: kacir = 2.2; harf = 0.0; sv.ses.cal("geri")      # kilitli ya da cevap vermez
## Baslikta sag alt: eski surum (yalniz Levy dovusu) sitesine gider.
const ESKI := "Old version"; const ESKI_URL := "https://yoursel71.github.io/gotham-exe/old/"
func _eski_r() -> Rect2: var w := Ciz.en(ESKI, 16); return Rect2(568.0 - w - 16.0, 294.0, w + 16.0, 28.0)
func _eski() -> void:
	sv.ses.cal("onay")
	if OS.has_feature("web"): JavaScriptBridge.eval("window.location.href = '%s'" % ESKI_URL)
	else: OS.shell_open(ESKI_URL)
func _input(ev: InputEvent) -> void:      # fare: baslikta yalniz eski surum yazisi tiklanir (dokunma dokun() ile gelir)
	if e != E.MENU or t < 1.9 or sv.mobil.acik: return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT and _eski_r().has_point(get_local_mouse_position()): get_viewport().set_input_as_handled(); _eski()
func _kutu_bas() -> void:
	if hc.y == 3 and hc.x == 5: _sil()
	elif hc.y == 3 and hc.x == 6: _bitti()
	else: _yaz(IZGARA[hc.y][hc.x])
## Telefonda dogrudan dokunma (576x324).
func dokun(p: Vector2) -> bool:      # true: OK sayilir
	match e:
		E.MENU:
			if t >= 1.9 and _eski_r().has_point(p): _eski(); return false
			return true
		E.MOD:
			var i := 0 if p.x < _cizgi(p.y) else 1
			if t < 0.5 or t >= 100.0: return false
			if i != sec: sec = i; sv.ses.cal("sec"); return false
			return true
		E.SOR:
			if sor_geri and t > 0.3 and p.y < 60.0 and p.x < 130.0: sec = -1; onay.emit(); return false
			var i := roundi((p.y - _sor_y(0)) / _sor_y(-1))
			if t < 0.3 or i < 0 or i >= sl.size(): return false
			if i != sec: sec = i; harf = 0.0; sv.ses.cal("sec"); return false
			return true
		E.AD:
			if t < 0.5: return false
			var b := Vector2i(roundi((p.x - 288.0) / 46.0) + 3, roundi((p.y - 178.0) / 34.0))
			if b.x < 0 or b.x > 6 or b.y < 0 or b.y > 3: return false
			hc = b; _kutu_bas(); return false
		E.DERS: return ders != null and ders.dokun(p)
		E.KOC:
			if t < 0.5: return false
			if p.y > 257.0 and p.x > 470.0:      # cizili < ve >
				var y := clampi(koc_i + (1 if p.x > 514.0 else -1), 0, 4)
				if y != koc_i: koc_i = y; harf = 0.0; kacir = 0.0; sv.ses.cal("sec"); _levy_golge()
				return false
			var en := 0
			for i in 5: if absf(p.x / 3.6 - KOC_X[i]) < absf(p.x / 3.6 - KOC_X[en]): en = i
			if en != koc_i: koc_i = en; harf = 0.0; kacir = 0.0; sv.ses.cal("sec"); _levy_golge(); return false
			return true
	return true

# ---------------------------------------------------------------- cizim
func _process(d: float) -> void:
	if e == E.YOK and not resim.visible: queue_redraw(); return
	t += d; kacir = maxf(0.0, kacir - d)
	kay = lerpf(kay, float(sec), 1.0 - exp(-d * 15.0))
	gm.set_shader_parameter("k", float(Ciz.k % 64))
	if e == E.MENU: _menu_isik()
	# isik yay gibi kayar: biraz tasar, geri oturur
	koc_v += ((KOC_X[koc_i] - koc_x) * 150.0 - koc_v * 17.0) * minf(d, 0.033); koc_x += koc_v * minf(d, 0.033); gm.set_shader_parameter("koc_x", koc_x)
	var o := int(harf)
	if e in [E.SAHNE, E.DERS] and harf < metin.length():
		harf += d * (36.0 if o == 0 or not metin[mini(o, metin.length()) - 1] in [".", ",", "!", "?"] else 9.0)
		if int(harf) != o and metin[mini(o, metin.length() - 1)] != " ": sv.ses.cal("harf", perde_ses)
	elif e in [E.KOC, E.SOR]: harf += d * 60.0
	elif e == E.TEL:
		tel_a = minf(1.0, tel_a + d * 3.0)
		for a in tel: a[2] += d
	queue_redraw()
## Menu isigi: karanlikta bir anda yanar. Arada bir soner, o anda Levy gorunur.
func _menu_isik() -> void:
	if t < 0.7: return
	if not isik_ac: isik_ac = true; sv.ses.cal("vurus"); sv.ses.calgi("hikaye", -9.0)
	var z := fposmod(t - 0.7, 9.0); var i := 1.0
	if t < 1.2: i = 1.0 if int(t * 22.0) % 3 != 1 else 0.4
	elif z > 8.2: i = 0.4 if z < 8.28 or z > 8.85 else (0.0 if z > 8.4 else 1.0)
	var kara := z > 8.4 and z < 8.85 and t > 2.0
	gm.set_shader_parameter("isik", i); gm.set_shader_parameter("yuz", 1.0 if kara else 0.0)
## Titremeyen yazi: her harf ekran pikseline oturur.
func _yazi(p: Vector2, s: String, boy: float, r: Color) -> void: _yazi_c(self, p, s, boy, r)
func _yazi_c(c: Node2D, p: Vector2, s: String, boy: float, r: Color) -> void:
	var fs := int(round(boy * 5.0 / 3.0)); c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.6, 0.6))
	for i in s.length(): if s[i] != " ": c.draw_char(Ciz.font, Vector2(round((p.x + i * boy * 0.44) / 0.6), round(p.y / 0.6)), s[i], fs, r)
	c.draw_set_transform(Vector2.ZERO)
func _orta(s: String, y: float, boy: float, r: Color) -> void: _yazi(Vector2(288 - Ciz.en(s, boy) / 2, y), s, boy, r)
func _sah(m: Vector2, o := 1.0, r := BEYAZ) -> void:      # hikayede beyaz: ruh ancak Magnus'tan sonra kizarir
	draw_set_transform(m, 0.0, Vector2(o, o)); draw_texture_rect(sv.ui.kucuk.k, Rect2(-10.5, -10.5, 21, 21), false, r); draw_set_transform(Vector2.ZERO)
func _serit() -> void:      # alttaki siyah yazi seridi, ustu ince cizgi
	draw_rect(Rect2(-40, 258, 660, 120), Color.BLACK); draw_rect(Rect2(-40, 257.4, 660, 1.2), Color8(140, 130, 130))
## Capraz cizginin y'deki x'i. Secilen taraf biraz genisler; onaylaninca ekrani kaplar.
func _cizgi(y: float) -> float:
	var b := clampf((t - 100.0) * 2.4, 0.0, 1.0); b = b * b * 700.0 if t >= 100.0 else 0.0
	return lerpf(372.0, 317.0, y / 324.0) + lerpf(10.0, -14.0, kay) + (b if sec == 0 else -b)
func _golgeli(p: Vector2, s: String, boy: float, r: Color, g := 1.8) -> void:
	for o in [Vector2(-g, 0), Vector2(g, 0), Vector2(0, -g), Vector2(0, g)]: _yazi(p + o, s, boy, Color(0, 0, 0, r.a))
	_yazi(p, s, boy, r)
func _mod_ciz() -> void:
	var g := ease(clampf(t * 2.2, 0.0, 1.0), 0.3); var p0 := 1.0 - kay; var p1 := kay      # p: tarafin parlakligi
	var ren := func(p: float) -> Color: return Color.WHITE * lerpf(0.34, 1.0, p) + Color(0, 0, 0, 1)
	var kap := clampf((t - 100.0) * 2.4, 0.0, 1.0); kap = kap * kap * 700.0 if t >= 100.0 else 0.0      # secince kapanan tarafin yazisi da cizgiyle gider (Miraz'in buldugu: bir an takili kaliyordu)
	var kap0 := -kap if sec == 1 else 0.0; var kap1 := kap if sec == 0 else 0.0
	# sag: boss'lar, siyah zemin. Once o cizilir, sol taraf ustune biner
	draw_rect(Rect2(-40, -40, 660, 400), Color.BLACK)
	var bs := mod_sag.get_size() * 1.8; draw_texture_rect(mod_sag, Rect2(Vector2(roundf((330.0 - p1 * 3.0 + (1.0 - g) * 260.0) / 1.8) * 1.8, 262.0 - bs.y), bs), false, ren.call(p1))
	var y := 18.0
	for l in MOD[1][1].split("\n"): _golgeli(Vector2(392 + (1.0 - g) * 220.0 + kap1, y), l, 20, SOLUK.lerp(BEYAZ, p1)); y += 16.0
	_golgeli(Vector2(570.0 - Ciz.en(MOD[1][0], 58) + (1.0 - g) * 260.0 + kap1, 308), MOD[1][0], 58, SOLUK.lerp(SARI, p1), 2.6)
	# sol: hikaye, gri zemin
	var kay0 := (1.0 - g) * -380.0
	var pol := PackedVector2Array([Vector2(-420, 0), Vector2(_cizgi(0) + kay0, 0), Vector2(_cizgi(324) + kay0, 324), Vector2(-420, 324)]); var uv := PackedVector2Array()
	draw_colored_polygon(pol, Color8(46, 45, 45) * lerpf(0.4, 1.0, p0) + Color(0, 0, 0, 1))
	var mx := roundf((-122.0 - p1 * 12.0 + kay0) / 3.6) * 3.6; var pr := PackedVector2Array([Vector2(mx, 0), Vector2(minf(_cizgi(0) + kay0, mx + 576.0), 0), Vector2(minf(_cizgi(324) + kay0, mx + 576.0), 324), Vector2(mx, 324)])
	for v in pr: uv.append(Vector2((v.x - mx) / 576.0, v.y / 324.0))
	if pr[2].x > mx + 1.0: draw_colored_polygon(pr, ren.call(p0), uv, mod_sol)      # Free Play secilince sol taraf kapanir
	for q in [232.0, 239.2]: draw_colored_polygon(PackedVector2Array([Vector2(-420, q), Vector2(_cizgi(q) + kay0, q), Vector2(_cizgi(364) + kay0, 364), Vector2(-420, 364)]), Color(0, 0, 0, 0.45))      # yazinin arkasi
	draw_line(Vector2(_cizgi(-40) + kay0, -40), Vector2(_cizgi(364) + kay0, 364), BEYAZ, 3.0)
	_golgeli(Vector2(10 + kay0 + kap0, 62), MOD[0][0], 74, SOLUK.lerp(SARI, p0), 2.6)
	y = 254.0
	for l in MOD[0][1].split("\n"): _golgeli(Vector2(12 + kay0 + kap0, y), l, 23, SOLUK.lerp(BEYAZ, p0)); y += 20.0
func _logo(x: Texture2D, k: Array, m: Vector2, o: float, r: Color) -> void:      # siyah kenar, sonra harf
	for q in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(1, 1), Vector2(-1, 1), Vector2(0, 2)]: draw_texture_rect_region(x, Rect2(m + q * o, Vector2(k[1], 26) * o), Rect2(k[0], 0, k[1], 26), Color(0, 0, 0, r.a))
	draw_texture_rect_region(x, Rect2(m, Vector2(k[1], 26) * o), Rect2(k[0], 0, k[1], 26), r)
## Telefon: koyu ekran, saat, dusen bildirim kartlari. Bes karttan eskisi yukari kacar.
func _telefon_ciz() -> void:
	var k := Rect2(236, 10 + (1.0 - ease(tel_a, 0.3)) * 330.0, 312, 400); draw_rect(k.grow(3.6), Color8(66, 66, 66)); draw_rect(k, Color8(16, 16, 16))
	_yazi(k.position + Vector2(156 - Ciz.en(tel_saat, 40) / 2, 46), tel_saat, 40, BEYAZ)
	if tel_a < 1.0: return
	var n := tel.size(); var y := 72.0; var ilk := 0; var top := 0.0
	for i in range(n - 1, -1, -1):
		top += 30.0 + 18.0 * (str(tel[i][1]).count("\n") + 1)
		if top > 244.0: ilk = i + 1; break
	for i in range(ilk, n):
		var l: PackedStringArray = str(tel[i][1]).split("\n"); var b := 24.0 + 18.0 * l.size(); var a := clampf(tel[i][2] * 6.0, 0.0, 1.0); var x := 246.0
		draw_rect(Rect2(x, y, 292, b), Color(Color8(40, 40, 40), a)); draw_rect(Rect2(x, y, 3.6, b), Color(Color8(255, 60, 40) if tel[i][0] == "Levy" else (BEYAZ if i == n - 1 else Color8(90, 90, 90)), a))
		_yazi(Vector2(x + 12, y + 14), tel[i][0], 16, Color(Color8(255, 60, 40) if tel[i][0] == "Levy" else SOLUK, a))
		for j in l.size(): _yazi(Vector2(x + 12, y + 32 + j * 18.0), l[j], 20, Color(BEYAZ, a))
		y += b + 6.0
	if tel_hazir and int(t * 2.5) % 2 == 0: _sah(Vector2(528, 304), 0.85)
func _ders_yaz() -> void:      # dovuste yazi yeri Levy dovusuyle ayni
	var y := 290.0
	for l in metin.substr(0, int(harf)).split("\n"): _yazi(Vector2(24, y), l, 23, BEYAZ); y += 22.0
	if e == E.SAHNE and metin != "" and harf >= metin.length() and int(t * 2.5) % 2 == 0: _sah(Vector2(550, 304), 0.85)
func _sor_y(i: int) -> float:      # -1: satir araligi
	var ar := 46.0 if sl.size() < 4 else 33.0
	return ar if i < 0 else 172.0 - (sl.size() - 1) * ar / 2.0 + i * ar
func _draw() -> void:
	if upg > 0.0: _upgrade()
	match e:
		E.MENU:
			if not isik_ac: return
			# isikta suzulen tozlar (3.6 = sahnenin bir pikseli)
			for i in 16:
				var y := fposmod(Ciz.h(i) * 130.0 + t * (5.0 + absf(Ciz.h(i, 2.0)) * 7.0), 215.0); var x := 288.0 + Ciz.h(i, 5.0) * (22.0 + y * 0.16) + sin(t * 0.5 + i) * 6.0
				draw_rect(Rect2(floorf(x / 3.6) * 3.6, floorf(y / 3.6) * 3.6, 1.8, 1.8), Color(1, 1, 1, 0.5))
			# baslik: kale burclu harfler tek tek iner, sonra sari TALE yanip soner (3.6 = sahnenin bir pikseli)
			for i in LOGO1.size():
				var a := clampf((t - 0.95 - i * 0.09) * 4.0, 0, 1)
				if a > 0.0: _logo(logo1, LOGO1[i], Vector2(288.0 - 143 * 1.8 + LOGO1[i][0] * 3.6, 30.0 - roundf((1.0 - ease(a, 0.3)) * 12.0) * 3.6), 3.6, Color(1, 1, 1, a))
			if t > 1.65 and (t > 2.1 or int(t * 20.0) % 2 == 0): _logo(logo2, [0, 87], Vector2(288.0 + 143 * 1.8 - 87 * 1.8, 131.0), 1.8, SARI)
			if t < 1.9: return
			_serit()
			if int(t * 1.6) % 5 != 4: _orta("Tap to start" if sv.mobil.acik else "Press Z to start", 293, 26, SARI)
			var ek := _eski_r(); _yazi(ek.position + Vector2(8, 22), ESKI, 16, SARI if ek.has_point(get_local_mouse_position()) and not sv.mobil.acik else SOLUK)
		E.MOD: _mod_ciz()
		E.AD:
			var a := clampf(t * 2.5, 0, 1)
			_orta(ad_soru, 62, 28, Color(BEYAZ, a))
			var s := isim + ("_" if isim.length() < AD_BOY and int(t * 2.5) % 2 == 0 else (" " if isim.length() < AD_BOY else ""))
			_yazi(Vector2(288 - Ciz.en("_".repeat(AD_BOY), 40) / 2, 122), s, 40, Color(SARI, a))
			for y in 4: for x in 7:
				var kt: String = IZGARA[y][x] if x < IZGARA[y].length() else ("BACK" if x == 5 else "DONE")
				var r := SARI if hc == Vector2i(x, y) else SOLUK; var boy := 28.0 if kt.length() == 1 else 19.0
				_yazi(Vector2(288 + (x - 3) * 46.0 - Ciz.en(kt, boy) / 2, 186 + y * 34.0), kt, boy, Color(r, a))
			if not sv.mobil.acik: _orta("Enter: done     Backspace: delete", 314, 16, Color(SOLUK, a * 0.8))      # klavyeyle yazinca Z/X harf olur
		E.SAHNE:
			if basildi >= 0.0 and yer == "sol" and resim.visible and int((t - basildi) * 12.0) % 2 == 0: draw_rect(Rect2(235, 245, 112, 26), Color(0, 0, 0, 0.75))
			if yer == "sol" and resim.visible and gm.get_shader_parameter("isik") == 1.0:
				_yazi(Vector2(291 - Ciz.en("INSTALL", 24) / 2, 265), "INSTALL", 24, BEYAZ if basildi >= 0.0 and int((t - basildi) * 12.0) % 2 == 0 else Color8(20, 20, 20))
			if metin == "": return
			var sol := yer == "sol"; var alt := resim.visible or upg > 0.0; var y := 92.0 if sol else (282.0 if alt else 170.0); var boy := 26.0 if sol else 23.0      # alt: resim ya da Upgrade ekrani varken yazi alttaki seritte
			if ders: _ders_yaz(); return
			if not sol and alt: _serit()
			var x := 24.0 if sol else (46.0 if alt else 288.0 - Ciz.en(metin, boy) / 2)
			for l in metin.substr(0, int(harf)).split("\n"): _yazi(Vector2(x, y), l, boy, SARI if sol and y < 93.0 else BEYAZ); y += 25.0
			if harf >= metin.length() and int(t * 2.5) % 2 == 0: _sah(Vector2(48, 250) if sol else Vector2(546, 302 if alt else 200), 0.85)
		E.DERS: _ders_yaz()
		E.TEL: _telefon_ciz()
		E.SOR:
			if sec < 0: return
			var a := clampf(t * 3.0, 0, 1); _orta(soru, 70, 28, Color(BEYAZ, a))
			if sor_geri: _yazi(Vector2(24, 32), "< Back" if sv.mobil.acik else "X  Back", 19, Color(SOLUK, a))
			if sl == BOSS_L:      # secilen rakip sagda durur
				var yt: Texture2D = yuzler[sec]; var yb := yt.get_size() * 2.4; var ya := clampf(harf / 8.0, 0.0, 1.0); draw_texture_rect(yt, Rect2(Vector2(540.0 - yb.x, 264.0 - yb.y), yb), false, Color(ya, ya, ya, a)); draw_rect(Rect2(540.0 - yb.x, 263.4, yb.x, 1.2), Color(SOLUK, a))
			var en := 0.0
			for l in sl: en = maxf(en, Ciz.en(l[0], 32))
			for i in sl.size():
				var y := _sor_y(i) + 10.0; _yazi(Vector2(288.0 - en / 2, y), sl[i][0], 32, Color(SARI if i == sec else SOLUK, a))
				if i == sec: _sah(Vector2(288.0 - en / 2 - 24.0, y - 9.0), 0.95, Color(BEYAZ, a))
			var ac: String = sl[sec][1]; _yazi(Vector2(288.0 - Ciz.en(ac, 20) / 2, 292), ac.substr(0, int(harf)), 20, Color(SOLUK, a))
		E.KOC:
			_serit()
			var ad: String = KOC[koc_i]
			_yazi(Vector2(46, 284), ad, 30, SARI if _acik(koc_i) else (SOLUK if koc_i < 4 else Color8(255, 60, 40)))
			var ac: String = KOC_AC[koc_i] if kacir <= 0.0 else ("The app is not responding." if koc_i == 4 else ("You already finished this one." if KOC[koc_i].to_lower() in bitti else KILIT[koc_i]))
			_yazi(Vector2(46, 307), ac.substr(0, int(harf)), 19, BEYAZ)
			var ok := 0.5 + 0.5 * absf(sin(t * 3.0))
			if koc_i > 0: _yazi(Vector2(490, 290), "<", 30, Color(SOLUK, ok))
			if koc_i < 4: _yazi(Vector2(526, 290), ">", 30, Color(SOLUK, ok))
