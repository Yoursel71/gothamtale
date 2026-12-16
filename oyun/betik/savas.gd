extends Node2D
## Savasin ana akisi: giris, 8 tur, yorulma, Fischer, Rook Sacrifice, 1-0.
## Her tur: [saldiri, zorluk, kisa mi] listesi; liste kutu kapanmadan arka arkaya oynanir.
## Zorluk: 0 Hard, 1 True Levy, 2 Baby, 3 Impossible (acilista secilir; ekrandaki sira SEC_SIRA)
const ZOR_AD := ["Hard", "True Levy", "Baby", "Impossible", "VS Stockfish (beta)", "Story mode"]      # 5: dovus degil, hikayeyi acar (sitede ilk ekran)
const SEC_SIRA := [2, 0, 3, 1, 4, 5]; const SEC_X := [52.0, 150.0, 250.0, 424.0, 184.0, 390.0]      # 5.: Stockfish, alt satirda; 6.: Story mode, yalniz sitede, Stockfish'in saginda
const BEBEK_SOZ := ["* Baby mode?", "* Aww. Did the pawns scare you?", "* Fine. I will move the pieces\n  veeery slowly.", "* Coward."]
const BEBEK_ACILIS := {1: "* Levy has arrived.\n* He brought a juice box.", 2: "* These are called horsies.", 3: "* Big lady pieces. Do not cry.", 4: "* It is almost your nap time.", 5: "* Baby pawns, for a baby.", 6: "* Do not put the rooks in your mouth.", 7: "* Levy is playing with one hand.", 8: "* Two rooks. One baby."}
const AYAR := [
	{"turlar": [
		[["kale", 1, false]], [["at", 2, false]], [["vezir", 1, false]], [["fil", 2, true], ["gecis", 0, true]],
		[["piyon", 1, false], ["terfi", 0, true]], [["izgara", 2, false], ["cek", 0, true]], [["goz", 2, false], ["fil", 2, true]],
		[["kistir", 0, false]]],
	"son": [["at", 1, true], ["fil", 1, true], ["motor", 1, true], ["izgara", 1, true], ["vezir", 1, true]],      # Fischer'dan sonra
	"hiz": [1.0, 1.06, 1.10, 1.12, 1.14, 1.14, 1.14, 1.0], "son_hiz": 1.15,                   # her tur biraz daha hizli
	"hasar": [18, 22, 26, 26, 22, 22, 22, 22], "son_hasar": 26, "su": 60, "mittens": 80},
	{"turlar": [
		[["kale", 2, false], ["cek", 1, true]], [["at", 2, false], ["gecis", 2, true]], [["vezir", 2, false], ["kale", 2, true]], [["fil", 3, false], ["cek", 2, true]],
		[["terfi", 2, false], ["goz", 2, true]], [["izgara", 2, false], ["gecis", 2, true]], [["goz", 2, false], ["fil", 3, true]],
		[["kistir", 0, false]]],
	"son": [["at", 2, false], ["fil", 3, false], ["motor", 3, true], ["izgara", 1, false], ["terfi", 2, true], ["goz", 1, false], ["cek", 2, true], ["vezir", 3, false]],
	"hiz": [1.12, 1.24, 1.28, 1.31, 1.31, 1.33, 1.34, 1.0], "son_hiz": 1.34,
	"hasar": [26, 30, 34, 34, 30, 30, 30, 30], "son_hasar": 27, "su": 45, "mittens": 60},
	{"turlar": [
		[["kale", 0, true]], [["at", 0, true]], [["vezir", 0, true]], [["fil", 0, true]],
		[["piyon", 0, true]], [["izgara", 0, true]], [["cek", 0, true]],
		[["kistir", 0, false]]],
	"son": [["at", 0, true], ["motor", 0, true], ["vezir", 0, true]],
	"hiz": [0.75, 0.75, 0.78, 0.78, 0.80, 0.80, 0.80, 1.0], "son_hiz": 0.80,
	"hasar": [8, 8, 8, 8, 8, 8, 8, 8], "son_hasar": 8, "su": 60, "mittens": 80},
	{"turlar": [
		[["kale", 2, false]], [["at", 2, false], ["gecis", 1, true]], [["vezir", 2, false], ["kale", 2, true]], [["fil", 3, false], ["cek", 1, true]],
		[["piyon", 2, false], ["terfi", 1, true]], [["izgara", 2, false], ["at", 2, true]], [["goz", 2, false], ["fil", 3, true]],
		[["kistir", 0, false]]],
	"son": [["at", 2, false], ["fil", 3, false], ["motor", 2, true], ["izgara", 1, false], ["goz", 1, false], ["cek", 1, true], ["vezir", 3, false]],
	"hiz": [1.12, 1.18, 1.22, 1.25, 1.25, 1.27, 1.28, 1.0], "son_hiz": 1.3,
	"hasar": [26, 30, 34, 34, 30, 30, 30, 30], "son_hasar": 27, "su": 45, "mittens": 60},
	{"turlar": [      # Stockfish: her tur tek, hic durmayan bir saldiri (saldiri_motor.gd BOSS); sonunda beraberligi kabul eder
		[["motor", 0, false]], [["motor", 1, false]], [["motor", 2, false]], [["motor", 3, false]], [["motor", 4, false]], [["motor", 5, false]]],
	"son": [["motor", 3, false]],
	"hiz": [1.06, 1.14, 1.20, 1.25, 1.28, 1.32], "son_hiz": 1.3,
	"hasar": [24, 26, 28, 28, 26, 26], "son_hasar": 30, "su": 60, "mittens": 70}
]      # son atakta olunur
const SOZLU := ["cek", "gecis", "terfi", "motor"]      # kendi repligi olan saldirilar
const TUR_SAYISI := 8
const MOTOR_TUR := 6            # Stockfish dovusu bu kadar tur
static var zor := 0
const SALDIRILAR := {"kale": preload("res://betik/saldiri_kale.gd"), "at": preload("res://betik/saldiri_at.gd"), "vezir": preload("res://betik/saldiri_vezir.gd"),
	"fil": preload("res://betik/saldiri_fil.gd"), "piyon": preload("res://betik/saldiri_piyon.gd"), "izgara": preload("res://betik/saldiri_izgara.gd"), "goz": preload("res://betik/saldiri_goz.gd"), "kistir": preload("res://betik/saldiri_kistir.gd"),
	"cek": preload("res://betik/saldiri_cek.gd"), "gecis": preload("res://betik/saldiri_gecis.gd"), "terfi": preload("res://betik/saldiri_terfi.gd"), "motor": preload("res://betik/saldiri_motor.gd")}
const IPUCU := {
	"kale": ["* Next move: Rook.\n* One goes straight. The rest open and close.", "* Pass above or below while they are closed.\n* Pale ones do no damage. They give you TP."],
	"at": ["* Next move: a whole herd of Knights.\n* There is a gap. Follow it.", "* Three big ones come at the end.\n* Get off the grey lane before they do."],
	"vezir": ["* Next move: 12 Queens.\n* They close in on you in a ring.", "* The middle of the ring is safe.\n* The last ring moves, so move with it."],
	"fil": ["* Next move: Bishops.\n* Diagonals only, obviously.", "* Stand between the grey lanes.\n* If they cross, stand in one of the gaps."],
	"piyon": ["* Next move: it is raining Pawns.\n* Every row has a gap.", "* The shaking ones capture diagonally.\n* Stay out of their diagonals."],
	"izgara": ["* Next move: Rooks on every file and rank.\n* Yes, all of them.", "* One square is always empty.\n* Find it before they land."],
	"goz": ["* Next move: laser eyes.\n* Get off the grey lane before they open.", "* He aims at where you are standing.\n* Just keep taking small steps."],
	"kistir": ["* Next move: the ladder mate.\n* You know how this one ends.", "* You look for a way out.\n* There is none."],
	"cek": ["* Next move: check after check.\n* Every line is aimed at your king.", "* Step off the lines. If it is a knight,\n  do not move at all."],
	"gecis": ["* Next move: a pawn runs past you.\n* Yes, it knows about en passant.", "* It captures sideways, where you were.\n* Move after it stops, not before."],
	"terfi": ["* Next move: Pawns trying to promote.\n* Do not stand on their last rank.", "* Each new queen attacks in 5 directions.\n* Stand between the lines."],
	"motor": ["* Next move: the top engine line.\n* It shows you everything in advance.", "* The arrows are numbered.\n* Dodge them in that order."]}
# --- replikler
const ACILIS_EK := {1: ["* Levy has arrived.", "* Levy sits down and fixes his mic."], 2: [["* Levy: \"Good luck.\"", "levy_sans"], "* You hear hooves.", "* The horses are here."],
	3: ["* You feel like you're about to blunder.", "* Levy brought a few extra queens."], 4: ["* The diagonals are open.", "* A pawn looks at you sideways."], 5: ["* Something is marching.", "* These pawns all want to promote."],
	6: ["* Every file is open now.", "* You are in check.\n* You did not even notice."], 7: ["* He has not blinked since move one.", "* Levy recaps the game so far.\n* It is mostly your blunders."],
	8: [["* Levy: \"These two pieces will\n   terrorize the king.\"", "levy_iki"]]}
## [yazi, ses]: Levy'nin gercekten soyledigi sozler (araclar/replik_kes.py)
const TEHLIKE := [["* Levy: \"This is mate in one.\"", "levy_az_1"], ["* Levy: \"You blink,\n   and now you're losing.\"", "levy_az_2"], "* Your king is in danger.", "* Your king would like a takeback.", "* One more inaccuracy\n  and this becomes a video.", "* Levy has already chosen the thumbnail.", "* Your king is thinking about resigning.", "* This would be a good time to drink water."]
const KACIS := ["* Levy was already on another square.", "* He saw it 11 moves ago.", "* Not even close.", "* You hit an empty square.", ["* Levy: \"What was that?\"", "levy_neydi"], "* You missed.\n* He was busy reading the comments.", "* You hit the board by accident.", "* He dodges and checks his view count.", "* Levy calls that one a brick."]
const RED := ["* Levy laughs at your draw offer.", "* He slides the draw offer\n  back across the table.", "* Levy declines.", "* Levy looks at the draw offer.\n* He declines.", "* The button does nothing.", "* He pretends he did not see it.", "* Draws do not get views.", CIK[0], CIK[1]]
const CIK := [["* Levy: \"Get out of here.\"", "levy_cik_1"], ["* Levy: \"Get out of here.\"", "levy_cik_2"]]      # ilk beraberlik teklifi hep bu
const SONRAKI := ["* Levy: \"See you in the next video.\"", "levy_sonraki"]      # olunce (ilk olumde hep)
const TEKRAR_SOZ := "* Levy: \"Ladies and gentlemen,\n   welcome back to Guess the Elo.\""      # yeniden denemede, levy_tekrar ile
const MATLAR := [["* It's over.", "levy_bitti_1"], ["* It's over.", "levy_bitti_2"], ["* Game over.", "levy_bitti_3"], "* Checkmate.", "* You hung your king.", "* 0-1", "* That was a blunder.", "* Guess the Elo."]
const MOTOR_ACILIS := {1: [["* Levy: \"Look at the evaluation bar.\n   Isn't that fascinating?\"", "levy_mac_bar"]],
	2: ["* Stockfish is now analyzing you.", "* The bar on the right is your HP.\n* Keep it white.", "* It found 14 inaccuracies\n  in your last 10 moves."],
	3: ["* Stockfish is waiting for your move.", "* It has not blinked once.\n* Well, it is a fish."],
	4: ["* It found a better move than yours.\n* It usually does.", ["* Levy: \"No human in history\n   has played that against me.\"", "levy_mac_insan"], "* It guesses where you will go next.\n* Change direction a lot."],
	5: ["* Depth 47 and still counting.", "* It only shows one line now.\n* It is not good for you.", "* Your CPU fan is getting really loud."],
	6: ["* One more line to go.\n* It is a really long one.", ["* Levy: \"The king\n   has nowhere to go.\"", "levy_mac_yersiz"]]}
const MOTOR_TEHLIKE := ["* Mate in %d.\n* It suggests you resign.", "* Mate in %d.\n* It already filled in the scoresheet.", "* Mate in %d.\n* The bar is almost black."]
const MOTOR_KACIS := ["* Refuted.", "* That was the 31st best move.", "* It knew you were going to miss.", "* It moved away before you even attacked.", "* It ruled that move out at depth 3.", ["* Levy: \"...is the top computer move?\n   Get out of here, bro.\"", "levy_mac_hamle"]]
const MOTOR_RED := ["* Evaluation says no.", "* It does not draw won positions.", "* Contempt: 100.", "* It thought about it for 0.01 seconds."]
## Saldiri basinda ve icinde Levy maci anlatir: [yazi, ses]
const MAC := {"bas": [["* Levy: \"The Stockfish lines here\n   are absurd.\"", "levy_mac_bas"], ["* Levy: \"The computer is screaming\n   to play the move G4.\"", "levy_mac_ciglik"]],
	"vur": [["* Levy: \"Are you kidding me?\"", "levy_mac_vur_1"], ["* Levy: \"What are you doing?\"", "levy_mac_vur_2"], ["* Levy: \"That's a blunder,\n   because you blundered.\"", "levy_mac_vur_3"]],
	"dusus": [["* Levy: \"The evaluation\n   fell off a cliff.\"", "levy_mac_dusus"]],
	"az": [["* Levy: \"I wouldn't resign.\n   I would not resign here.\"", "levy_mac_istifa"]],
	"hic": [["Levy: \"Brilliant!\"", "levy_mac_hic_1"], ["Levy: \"Unbelievable.\"", "levy_mac_hic_2"]]}
## Tur sonu isabet notu, vurulma sayisina gore
const NOT := [["It thinks you are cheating.", "Not a single mistake."], ["One inaccuracy. Not bad.", "One of your moves got a \"?!\"."], ["A couple of mistakes.", "You barely got away with that."], ["It stopped counting your blunders.", "A pigeon would have castled."]]
const MOTOR_IPUCU := {1: ["* The pieces follow the arrows.\n* There is no break between lines.", "* The evaluation bar will sweep the box.\n* Black hurts. White is safe."],
	2: ["* It guesses where your king is going\n  and puts a queen there.", "* Wait for its guess, then turn back."],
	3: ["* Zugzwang: you have to keep moving.\n* Standing still hurts.", "* The white part of the bar is your HP.\n* The lower it is, the less room you get."],
	4: ["* It guesses twice as often now.\n* Take short steps and turn back a lot.", "* A yellow arrow changes its target\n  on the way."], 5: ["* Everything at once.\n* Watch the brightest arrow."], 6: ["* This one does not stop.\n* Keep moving."]}
const MITT := ["* Meow. Gaze long into an abyss.\n* You recovered %d HP.", "* Meow. She sits on the board.\n* You recovered %d HP.", "* Mittens knocks a pawn off the board.\n* You recovered %d HP.", "* She bites you. Somehow it helps.\n* You recovered %d HP."]
const LAZER := ["* Your TP bar is all over the floor.\n* You put it back together.", "* You glue the TP bar back together.\n* It looks terrible.", "* The TP bar works again. Mostly."]
const ROK := ["* You castle. The king is safer now.", "* You hide behind your own rook.", "* You castle. Finally."]
const SU := ["* You drink your water.", "* You drink your water. It is warm.", "* You drink your water on your own time."]
const GAMBIT := ["* You play a gambit.\n* It hurts. It is probably sound.", "* You play a gambit.\n* You forgot the theory.", "* You gambit some HP.\n* At least you get TP for it."]
const ACILIS := {2: "* You hear hooves.", 3: "* You feel like you're about to blunder.", 4: "* The diagonals are open.", 5: "* Something is marching.", 6: "* Every file is open now.", 7: "* He has not blinked since move one.", 8: "* Two rooks. One king."}
const YORGUN := 5              # bu turdan itibaren Magnus yorgun: can siniri duser, can bitince oyun bitmez, Fischer gelir
const YORGUN_CAN := {5: 110, 6: 70, 7: 35, 8: 1}
const ARA_TUR := 3             # olunce devam edilebilen tur
const Ciz = preload("res://betik/ciz.gd")
const DUGME_SAYISI := 5
enum D { GIRIS, MENU, LISTE, OKU, BEKLE, SALDIRI, SON, KONUS, SEC, HIKAYE }
static var tekrar := false     # yeniden denemede giris atlanir
static var ara := {}           # ARA_TUR'a ulasinca: kalan esyalar
static var baslik := true      # ilk acilista Story Mode / Free Play sorulur
static var levy_ilk := OS.has_feature("web")      # sitede ilk ekran Levy'nin zorluk secimi; Story mode secilirse baslik ekrani gelir
static var hikayede := false   # Levy'ye hikayeden gelindi: zorluk secilemez, sonunda kapanis sahnesi var
static var sor := false        # "Difficulty": yeniden denemeden once zorluk sorulur
static var gpt := false        # Miraz: serbest oyunda zorluk seciminde Konami kodu; ChatGPT a1'den kale yagdirir
static var olum_say := 0       # ilk olumde Levy "see you in the next video" der
var cik_dedi := false          # ilk beraberlik teklifine "get out of here"
static var aradan := false     # yeniden deneme ARA_TUR'dan baslar

var durum: D = D.BEKLE
var arka; var levy; var magnus; var ui; var kutu; var sah; var yut; var uyari; var ses
var saldiri = null
var firlatma := {}             # havadaki tas
var parca := []                # kirilan tas / sah parcalari
var flas := 0.0
var flas_renk := Color.WHITE
var perde := 1.0               # siyah perde
var giris_metin := ""; var giris_harf := 0.0; var giris_tut := true
var ekran_gm: ShaderMaterial
var sars := 0.0
var ofs := Vector2.ZERO        # telefonda oyunun ekrandaki yeri
var mobil
var gerilim := 0.0; var gerilim_h := 0.0
var zaman := 0.0
var tur := 1
var savun := false             # rok
var mittens := 2
var esya := {"water": 2, "clock": 1, "book": 1, "bishops": 1}
var hiz_carpani := 1.0; var hasar_carpani := 1.0; var kisalt := false
var liste_ad := ""             # "act" | "item" | "son"
var son := {}                  # oyun sonu sahnesi
var ust; var mitt
var balik; var yardim         # Stockfish ve gosterdigi guvenli yer
var motor_hak := 1; var beraber := false
var mitt_k: Control            # Mittens'in gorundugu yer: panelin ust kenarinda kesilir, bardan cikar gibi
var vur_say := 0; var isabet := []; var mac_say := 0.0; var can_bas := 160
var pon := {}; var pon_say := 1.6; var pon_c := Node2D.new()      # Stockfish senin suresinde de dusunur
var feda_sayisi := 0
var coktu := false
var olumsuz := false           # Fischer geldikten sonra
var kolay_say := 0
var bobby: Sprite2D; var bobby_gm := ShaderMaterial.new()

signal onay
var sec_yuz: Sprite2D; var sec_t := 0.0; var sec_a := 0.0; var korkak := -1.0; var sec_soz := "* Coward."; var sec_atla := false
signal tik
static var tiklandi := false; var bekle_tik := false      # tarayicidaki ilk ekran: menu gibi duz

func _ready() -> void:
	Ciz.hazirla(); Engine.time_scale = 1.0
	ses = _ekle(preload("res://betik/ses.gd").new())
	arka = _ekle(preload("res://betik/arkaplan.gd").new())
	balik = preload("res://betik/stockfish.gd").new(); add_child(balik)
	levy = _ekle(preload("res://betik/levy.gd").new()); balik.levy = levy
	magnus = _ekle(preload("res://betik/magnus.gd").new())
	bobby = Sprite2D.new(); bobby.texture = load("res://gorsel/fischer.png"); bobby_gm.shader = load("res://golge/portre.gdshader"); bobby.material = bobby_gm
	bobby.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; bobby.visible = false; add_child(bobby); move_child(bobby, magnus.get_index())
	ui = _ekle(preload("res://betik/arayuz.gd").new())
	kutu = _ekle(preload("res://betik/kutu.gd").new())
	uyari = _ekle(preload("res://betik/uyari.gd").new())
	sah = preload("res://betik/sah.gd").new(); sah.kutu = kutu; sah.z_index = 5; add_child(sah)
	yut = preload("res://betik/yut.gd").new(); yut.levy = levy; yut.z_index = 2; add_child(yut)
	yardim = preload("res://betik/yardim.gd").new(); yardim.sah = sah; yardim.kutu = kutu; yardim.z_index = 4; add_child(yardim)
	move_child(kutu, ui.get_index())      # kutu kapanirken panelin arkasina girer
	mitt_k = Control.new(); mitt_k.size = Vector2(576, 222); mitt_k.clip_contents = true; mitt_k.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(mitt_k); move_child(mitt_k, ui.get_index())
	mitt = Sprite2D.new(); mitt.texture = load("res://gorsel/mittens.png"); mitt.visible = false
	var mm := ShaderMaterial.new(); mm.shader = load("res://golge/portre.gdshader"); mitt.material = mm; mitt_k.add_child(mitt)
	var pm := ShaderMaterial.new(); pm.shader = load("res://golge/buk.gdshader"); pon_c.material = pm; pon_c.z_index = 6; add_child(pon_c); pon_c.draw.connect(_pon_ciz)
	ust = Node2D.new(); ust.z_index = 10; add_child(ust); ust.draw.connect(_ust_ciz)
	var kat := CanvasLayer.new(); kat.layer = 20; add_child(kat)
	var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ekran_gm = ShaderMaterial.new(); ekran_gm.shader = load("res://golge/ekran.gdshader"); r.material = ekran_gm; kat.add_child(r)
	ui.harf_basildi.connect(func(): ses.cal("harf", randf_range(0.92, 1.08)))
	var mk := CanvasLayer.new(); mk.layer = 22; add_child(mk)
	mobil = preload("res://betik/dokunma.gd").new(); mobil.sv = self; mk.add_child(mobil)
	if aradan and not ara.is_empty():
		motor_hak = ara.get("motor", 1); tur = ARA_TUR; mittens = ara.mittens; esya = ara.esya.duplicate(); ui.tp = ara.tp
	aradan = false
	if OS.has_feature("web") and not tiklandi:      # tarayici, ilk dokunustan once ses calmaz
		bekle_tik = true; durum = D.GIRIS; giris_metin = "* Tap to start." if mobil.acik else "* Click to start."; giris_harf = 99.0
		await tik
		tiklandi = true; bekle_tik = false; giris_metin = ""; mobil.iz = []; ses.cal("onay")
		await get_tree().create_timer(0.35).timeout
	if tekrar and sor: sor = false; await _zorluk_sec(); _basla()
	elif tekrar: _basla()
	else: 
		if levy_ilk:
			await _zorluk_sec(true)
			if zor == 5:
				zor = 0
				if await _hikaye(): return
				await _zorluk_sec()
		else:
			if baslik and await _hikaye(): return
			await _zorluk_sec()
		if zor == 1: _basla()      # True Levy: hikaye yok
		else: _giris()

## Baslangic ekrani. Hikaye oynandiysa sonunda basa doner ve true verir; serbest oyunda false.
var hik
func _hikaye() -> bool:
	hik = preload("res://betik/hikaye.gd").new(); hik.sv = self; add_child(hik); durum = D.HIKAYE
	var h: bool = await hik.baslik()
	if h:
		gpt = false      # hile yalniz serbest oyunda: hikayeye tasinip kayda yazmasin
		await hik.oyna()
		if hik.rovans:      # Levy'yi yendin, okulda kaldin: dogrudan rovans
			if await hik.okul(): hik.kaydi_sil()
			_basa_don(); return true
		hikayede = true; tur = 1; ara = {}
		durum = D.BEKLE; zor = 3 if hik.zorluk == 2 else 0; hik.queue_free(); hik = null      # Miraz: Easy ve Medium -> Hard, Hard -> Impossible
		_giris(); return true
	if not await hik.serbest(): get_tree().reload_current_scene(); return true
	durum = D.BEKLE; hik.queue_free(); hik = null; return false
## Hikayede 1-0'dan sonraki son sahne, sonra baslik.
func _kapanis() -> void:
	son = {}; giris_metin = ""; perde = 1.0; hik = preload("res://betik/hikaye.gd").new(); hik.sv = self; add_child(hik); durum = D.HIKAYE; ses.sustur()
	if await hik.kapanis(): hik.kaydi_sil()      # "I'm not": kayit kalir, okuldan devam edilir
	_basa_don()
func _basa_don() -> void: tekrar = false; aradan = false; ara = {}; hikayede = false; get_tree().reload_current_scene()
func kaciyor() -> bool: return durum == D.SALDIRI or (hik != null and hik.kaciyor())
func _ekle(n: Node) -> Node: add_child(n); return n
const TEMPO := 1.5            # yazi ve bekleme hizi
const SALDIRI_HIZI := 1.3
func _bekle(s: float) -> void: await get_tree().create_timer(s / TEMPO).timeout

func _process(d: float) -> void:
	zaman += d
	Ciz.k = int(zaman * 6.0); Ciz.kt = int(zaman * 10.0)
	sars = move_toward(sars, 0.0, d * 2.2)
	_gpt_isle(d)
	gerilim = move_toward(gerilim, gerilim_h, d * 2.5)
	flas = move_toward(flas, 0.0, d * 4.0)
	position = ofs + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * sars * 9.0
	ekran_gm.set_shader_parameter("k", float(Ciz.k % 64)); ekran_gm.set_shader_parameter("t", zaman); ekran_gm.set_shader_parameter("dalga", 0.0 if durum == D.HIKAYE or bekle_tik else 1.0)
	ekran_gm.set_shader_parameter("gerilim", gerilim); ekran_gm.set_shader_parameter("sars", sars)
	var kr := Color.WHITE.lerp(Color(0.60, 0.50, 0.50), gerilim)
	magnus.bak = lerpf(magnus.bak, clampf(sah.yer.x / 90.0, -1, 1) if durum == D.SALDIRI else 0.0, 1.0 - exp(-d * 7.0)); magnus.zor_an = ui.can <= 40 and durum != D.SON
	mac_say -= d
	if bobby.visible: bobby.offset.y = sin(zaman * 1.4) * 5.0      # Fischer havada asili durur
	arka.modulate = Color.WHITE.lerp(Color(0.66, 0.54, 0.54), gerilim); levy.modulate = kr; magnus.modulate = kr
	ui.karart = gerilim
	bobby_gm.set_shader_parameter("k", float(Ciz.k % 50))
	if durum in [D.GIRIS, D.KONUS] and giris_harf < giris_metin.length():
		var o := int(giris_harf); giris_harf += d * 36.0
		if int(giris_harf) != o: ses.cal("harf", 0.7)
	if not firlatma.is_empty():
		firlatma.t += d
		firlatma.iz.push_front(firlatma.p); if firlatma.iz.size() > 5: firlatma.iz.pop_back()
		if firlatma.t < 0.46:
			var o: float = firlatma.t / 0.46
			firlatma.p = Vector2(150, 130).lerp(Vector2(378, 40), o) + Vector2(0, -70.0 * sin(o * PI) * 0.75)
			firlatma.r += d * 13.0
		else:
			firlatma.p = Vector2(378 + sin(zaman * 9.0) * 1.5, 40 + sin(zaman * 5.0) * 2.5); firlatma.r = lerp_angle(firlatma.r, 0.35, d * 8.0)
			if yut.t < 0.8: firlatma.p += Vector2(randf_range(-3, 3), randf_range(-3, 3)); firlatma.r += randf_range(-0.12, 0.12)      # kale isinda titrer ama kirilmaz
	for p in parca:
		p.t += d; p.v.y += float(p.g) * d; p.p += p.v * d; p.r += p.w * d
	parca = parca.filter(func(p): return p.t < p.o)
	if balik.gor_h > 0.0 and not balik.sabit:
		balik.oran = ui.can_yumusak / float(ui.max_can); balik.mat = ceili(ui.can / float(_hasar()))
		balik.derin_h = 47.0 if durum != D.SALDIRI or not is_instance_valid(saldiri) else minf(99.0, 41.0 + tur * 6.0 + saldiri.t * 0.45)
	if durum == D.SALDIRI and is_instance_valid(saldiri):
		if "oran" in saldiri:
			saldiri.oran = ui.can / float(ui.max_can)
			if saldiri.donuk >= 0.0 and not balik.sabit: balik.sabit = true; balik.derin_h = 99.0; ui.yaz("* Evaluation: 0.00")
		_carpisma(d)
	_dusun(d)
	if not son.is_empty(): son.t += d
	if durum == D.SEC: _sec_isle(d)
	ust.queue_redraw()

# ---------------------------------------------------------------- zorluk secimi
## Gezinirken sah kayar, renkler yumusak gecer, secenegin yuzu belirir. Secince digerleri harf harf dokulur,
## secilen ortaya gelir; sonra Levy laf atar (Hard, Baby) ya da yuz ekrana dalar ve kararir.
const SEC_RENK := [Color8(255, 232, 70), Color8(255, 60, 40), Color8(255, 165, 200), Color8(255, 130, 30), Color8(92, 235, 189), Color8(140, 190, 255)]
const SEC_AC := ["Hard, but you can win this.", "Skips the story. You will probably lose.", "For people who just learned the rules.", "Like Hard, but two attacks per turn.", "Just you and the engine. Still being tested.", "The full game. Coaches first, Levy at the end."]
const SEC_SORU := "How do you want to lose?"
const SEC_DAL := 0.45; const SEC_DAL_SUR := 0.62      # dalis: secimden kac sn sonra, ne kadar surer
var sec_balik: Sprite2D; var sec_f := 0.0      # baligin gorunurlugu
var sec_p := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]; var sec_hik := false; var sec_k := Vector2.ZERO; var sec_y := 120.0
var sec_on := -1.0; var sec_cik := 0.0; var sec_ac := 0.0; var sec_son := 0; var sec_harf := []
func _sec_yer(i: int) -> Vector2: return Vector2(70.0 if sec_hik and i == 4 else SEC_X[SEC_SIRA.find(i)], 270.0 if i >= 4 else 228.0)
func _sec_liste() -> Array: return SEC_SIRA if sec_hik else SEC_SIRA.slice(0, 5)
func _sec_yuz(gorsel: String, golge: String) -> Sprite2D:
	var y := Sprite2D.new(); y.texture = load(gorsel); y.z_index = 11; y.modulate.a = 0.0; y.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var g := ShaderMaterial.new(); g.shader = load(golge); y.material = g; add_child(y); return y
func _zorluk_sec(hik_var := false) -> void:
	sec_hik = hik_var
	sec_yuz = _sec_yuz("res://gorsel/levy.png", "res://golge/levy.gdshader"); sec_balik = _sec_yuz("res://gorsel/stockfish.png", "res://golge/balik.gdshader")
	perde = 1.0; zor = 0; sec_t = 0.0; sec_on = -1.0; sec_k = _sec_yer(0) - Vector2(17.5, 6.5); sec_p = [1.0, 0.0, 0.0, 0.0, 0.0, 0.0]; sec_harf = []; durum = D.SEC; ses.sakin_baslat()
	await onay
	ses.cal("kutu_kapa", 0.8); sars = 0.3
	_sec_dok(SEC_SORU, Vector2(288 - Ciz.en(SEC_SORU, 24) / 2, sec_y), 24, Color8(214, 202, 202)); _sec_dok(SEC_AC[zor], Vector2(288 - Ciz.en(SEC_AC[zor], 17) / 2, 304), 17, Color(0.62, 0.57, 0.57))
	for i in _sec_liste(): if i != zor: _sec_dok(ZOR_AD[i], _sec_yer(i), 30, Color8(150, 138, 138))
	await get_tree().create_timer(SEC_DAL).timeout
	if zor == 5:      # Story mode: Levy karanliga gomulur, baslik ekrani gelir
		var w := create_tween(); w.tween_property(self, "sec_cik", 1.0, 0.45); await w.finished
		durum = D.BEKLE; sec_yuz.queue_free(); sec_yuz = null; sec_balik.queue_free(); sec_balik = null; sec_harf = []; sec_hik = false; sec_cik = 0.0; ses.sustur()
		await get_tree().create_timer(0.3).timeout; return
	if zor in [1, 3, 4]:      # yuz ekrana dalar
		ses.cal("motor_ac" if zor == 4 else "yorulma"); sars = 0.6
		await get_tree().create_timer(SEC_DAL_SUR).timeout
	else:
		await get_tree().create_timer(0.12).timeout
		_sec_dok(ZOR_AD[zor], _sec_orta(), 38, SEC_RENK[zor]); ses.cal("yorulma")
		if zor == 2:      # Baby: uzun uzun dalga gecer, sonra oynatir
			for l in BEBEK_SOZ:
				sec_soz = l; korkak = 0.3; sec_atla = false
				if l == "* Coward.": ses.cal("levy_korkak"); sars = 0.35
				var bit: float = 0.45 + l.length() / 24.0 + 1.3
				while korkak < bit and not sec_atla: await get_tree().process_frame
		else:      # Hard: laf atar ama oynatir
			korkak = 0.0; get_tree().create_timer(0.45).timeout.connect(func(): ses.cal("levy_korkak")); sars = 0.35
			await get_tree().create_timer(2.1).timeout
		var t := create_tween(); t.tween_property(self, "sec_cik", 1.0, 0.45); await t.finished      # Levy karanliga gomulur
	durum = D.BEKLE; sec_yuz.queue_free(); sec_yuz = null; sec_balik.queue_free(); sec_balik = null; sec_harf = []; sec_hik = false
	await get_tree().create_timer(0.4).timeout
func _sec_orta() -> Vector2: return Vector2(288.0 - Ciz.en(ZOR_AD[zor], 38) / 2 + 12.0, 222.0 if zor in [1, 4] else 190.0)
## Yaziyi harflerine ayirip doker.
func _sec_dok(s: String, p: Vector2, boy: float, r: Color) -> void:
	for i in s.length():
		if s[i] != " ": sec_harf.append({"c": s[i], "p": p + Vector2((i + 0.5) * boy * 0.44, -boy * 0.3), "v": Vector2(randf_range(-35, 35), randf_range(-70, -10)), "r": 0.0, "w": randf_range(-5, 5), "b": boy, "k": r, "t": -randf() * 0.14})
func _sec_isle(d: float) -> void:
	sec_t += d; if korkak >= 0.0: korkak += d
	if sec_on >= 0.0: sec_on += d
	if zor != sec_son: sec_son = zor; sec_ac = 0.0
	sec_ac += d * 75.0
	for i in sec_p.size(): sec_p[i] = lerpf(sec_p[i], 1.0 if zor == i else 0.0, 1.0 - exp(-d * 13.0))
	sec_k = sec_k.lerp(_sec_yer(zor) - Vector2(17.5, 6.5), 1.0 - exp(-d * 15.0))
	sec_y = lerpf(sec_y, 176.0 if zor in [1, 4] else 120.0, 1.0 - exp(-d * 11.0))
	for l in sec_harf:
		l.t += d
		if l.t > 0.0: l.v.y += 520.0 * d; l.p += l.v * d; l.r += l.w * d
	var dal := clampf((sec_on - SEC_DAL) / SEC_DAL_SUR, 0, 1) if sec_on >= 0.0 and zor in [1, 3, 4] else 0.0; var b := dal * dal * dal; var kara := smoothstep(0.62, 0.98, dal)
	var h := 1.0 if zor == 1 or (zor == 3 and sec_on >= 0.0) or korkak > 0.25 else 0.0
	var sert := zor == 1 or dal > 0.0; var tit := Vector2(Ciz.h(Ciz.kt, 3.0), Ciz.h(Ciz.kt, 6.0))
	sec_a = move_toward(sec_a, h, d * 5.0); sec_f = move_toward(sec_f, 1.0 if zor == 4 else 0.0, d * 5.0)
	sec_yuz.modulate = Color(Color.WHITE.lerp(Color.BLACK, maxf(kara, sec_cik)), sec_a * (1.0 - sec_cik)); sec_yuz.scale = Vector2(0.50, 0.53) * (1.0 + b * 7.0)
	sec_yuz.position = Vector2(288, 92.0 + (1.0 - ease(sec_a, 0.4)) * 12.0 + b * 110.0) + tit * ((2.0 if sert else 0.7) + dal * 5.0)
	sec_yuz.material.set_shader_parameter("yuz", float(Ciz.kt / (1 if sert else 5) % 50)); sec_yuz.material.set_shader_parameter("k", float(Ciz.kt % 50))
	# balik: sagdan suzulerek girer, secince gozunun icine dalinir
	var o := Vector2(0.40, 0.46) * (1.0 + b * 13.0); var goz := Vector2(-173, -6) * o
	sec_balik.modulate = Color(Color.WHITE.lerp(Color.BLACK, kara), sec_f); sec_balik.scale = o
	sec_balik.position = Vector2(288.0 + (1.0 - ease(sec_f, 0.4)) * 46.0, 92.0).lerp(Vector2(288, 162) - goz, smoothstep(0.0, 0.8, dal)) + tit * (0.8 + dal * 4.0)
	sec_balik.material.set_shader_parameter("yuz", float(Ciz.kt / 2 % 50)); sec_balik.material.set_shader_parameter("k", float(Ciz.kt % 50)); sec_balik.material.set_shader_parameter("guc", 0.7 + dal * 0.8)
func _sec_sah(m: Vector2, r: float, o: float, a: float) -> void:
	ust.draw_set_transform(m, r + Ciz.h(Ciz.k, 1.0) * 0.07, Vector2(o, o)); ust.draw_texture_rect(ui.kucuk.k, Rect2(-10.5, -10.5, 21, 21), false, Color(1, 0.05, 0.06, a)); ust.draw_set_transform(Vector2.ZERO)
func _sec_ciz() -> void:
	for i in sec_harf.size():
		var l: Dictionary = sec_harf[i]; var g := clampf(1.5 - l.t * 1.7, 0, 1)
		if g > 0.0: Ciz.yazi(ust, Vector2(-l.b * 0.22, l.b * 0.3), l.c, l.b, Color(l.k, g), i * 3.0, 1.0, Transform2D(l.r, l.p))
	if sec_on >= 0.0:      # secilen ortaya gelir; laf atilacaksa dokulur, dalista yuzun altinda kalir
		var o := ease(clampf(sec_on / 0.40, 0, 1), 0.3); var boy := lerpf(32.0, 38.0, o); var p := _sec_yer(zor).lerp(_sec_orta(), o); var g := 1.0 - smoothstep(0.50, 0.75, sec_on)
		if korkak < 0.0 and g > 0.0: Ciz.yazi(ust, p, ZOR_AD[zor], boy, Color(SEC_RENK[zor], g), zor * 9.0, 1.0 + o)
		if g > 0.0: _sec_sah(p + Vector2(-19.0, -8.0), 0.0, 1.0 + o * 0.3 + 0.25 * exp(-sec_on * 9.0), g)
	if korkak >= 0.0:
		var kalan := int(maxf(0.0, korkak - 0.45) * 24.0); var boy := 34.0 if sec_soz == "* Coward." else 26.0
		var x := 288.0 - Ciz.en(sec_soz.split("\n")[0], boy) / 2; var y := 222.0
		for l in sec_soz.split("\n"):
			Ciz.yazi(ust, Vector2(x, y), l.substr(0, maxi(0, kalan)), boy, Color(Color8(225, 212, 212), 1.0 - sec_cik), 2.0, 1.5); kalan -= l.length(); y += 30.0
	if sec_on >= 0.0: return
	Ciz.yazi(ust, Vector2(288 - Ciz.en(SEC_SORU, 24) / 2, sec_y), SEC_SORU, 24, Color(Color8(214, 202, 202), clampf(sec_t * 2.5, 0, 1)), 4.0)
	var sl := _sec_liste()
	for j in sl.size():      # sirayla belirirler
		var i: int = sl[j]; var a := clampf(sec_t * 3.5 - 0.5 - j * 0.25, 0, 1); var s: float = sec_p[i]
		Ciz.yazi(ust, _sec_yer(i) + Vector2(0, (1.0 - ease(a, 0.4)) * 12.0 - s * 2.0), ZOR_AD[i], 30.0 + s * 2.0, Color(Color8(150, 138, 138).lerp(SEC_RENK[i], s), a), i * 9.0, 1.0 + (1.2 * s if i == 1 else 0.0))
	var f := _sec_yer(zor) - Vector2(17.5, 6.5) - sec_k; var u := minf(f.length(), 70.0)
	_sec_sah(sec_k - Vector2(0, u * 0.22), clampf(f.x * 0.006, -0.5, 0.5), 1.0 + u * 0.003, clampf(sec_t * 3.5 - 0.8, 0, 1))      # kucuk bir yay cizerek kayar
	var ac: String = SEC_AC[zor]
	Ciz.yazi(ust, Vector2(288 - Ciz.en(ac, 17) / 2, 304), ac.substr(0, int(sec_ac)), 17, Color(0.62, 0.57, 0.57, clampf(sec_t * 2.5 - 1.0, 0, 1)), 14.0, 0.8)

# ---------------------------------------------------------------- giris
func _giris() -> void:
	durum = D.GIRIS
	if not hikayede: ses.sakin_baslat()      # hikayeden sessiz gelinir
	if zor == 4:
		for s in ["* Levy is not playing today.\n  He is commentating.", "* Stockfish has analyzed\n  every game you ever played.", "* It found a better move\n  in every single one.", "* Now it wants to play you."]:
			giris_metin = s; giris_harf = 0.0
			await onay
		giris_metin = ""; _basla(); return
	if hikayede: _basla(); return      # hikayede Levy zaten delirdi, dogrudan dovus
	for s in ["* There was a man who taught\n  millions of people to play.", "* People sent him their games.\n  Most of them were terrible.", "* He watched every single one.", "* One day, he saw\n  one blunder too many.",
			"* The king is still on the board.\n  So the game is not over.", "* Someone has to finish it."]:
		giris_metin = s; giris_harf = 0.0
		await onay
	giris_metin = ""
	_basla()

## True Levy: READY yazar, Levy menu acilmadan saldirir.
var hazir := false
func _hazir() -> void:
	durum = D.BEKLE; perde = 1.0; ses.sus(); hazir = true; ses.cal("vurus"); sars = 0.6
	await get_tree().create_timer(1.3).timeout
	hazir = false; ses.patlat(); ses.cal("levy_giris"); perde = 0.0; flas = 1.0; flas_renk = Color(1, 0.1, 0.1); sars = 1.0
	await get_tree().create_timer(0.35).timeout
	await _saldiri()
## Ilk saldiridan sonra Levy butun dugmeleri ve TP barini lazerler; yalniz MERCY kalir.
func _yok_et() -> void:
	durum = D.BEKLE; ui.secili = 3; ui.menu_acik = true; ui.yaz("* You're about to get lasered.")
	while not ui.bitti(): await get_tree().process_frame
	levy.delirme = 0.8
	for i in [0, 1, 2, 4, 9]:
		var m := Vector2(185 + i * 49.0, 246) if i < 9 else Vector2(66, 126)
		ses.cal("yut"); yut.basla("p", m, false); levy.kararma = 1.0; sars = 0.7
		if i == 9: ui.tp_catla(); ses.cal("sah_catla"); await get_tree().create_timer(0.30).timeout
		await get_tree().create_timer(0.16).timeout
		if i < 9: ui.yok.append(i); ui.dugme_kir(i, m + Vector2(12, -20))
		else: ui.tp_kir(m); ui.tp = 0.0; ui.tp_yok = true; ses.cal("sah_kiril"); sars = 1.0
		ses.cal("vurus")
		await get_tree().create_timer(0.30).timeout
	create_tween().tween_property(levy, "kararma", 0.0, 0.5); create_tween().tween_property(levy, "delirme", 0.0, 0.6)
	await get_tree().create_timer(0.7).timeout

func _basla() -> void:
	if zor == 1 and tur == 1: _hazir(); return
	if zor == 1: ui.yok = [0, 1, 2, 4]; ui.tp = 0.0; ui.tp_yok = true; ui.secili = 3
	if zor == 4:
		levy.visible = false; ses.levy_sus = true; yut.levy = balik; balik.arkada = false; balik.gor = 1.0; balik.gor_h = 1.0
		balik.zay_h = (tur - 1) / 5.0
	durum = D.BEKLE; perde = 1.0
	ses.sus()
	await get_tree().create_timer(1.1).timeout      # tam sessizlik, siyah ekran
	ses.patlat()                                    # sert giris: ekran ayni anda acilir
	var donus := tekrar and zor != 4      # oldukten sonra: yeni video gibi baslar
	if donus: ses.cal("levy_tekrar")
	elif tur == 1: ses.cal("levy_giris")
	perde = 0.0; flas = 1.0; flas_renk = Color(1, 0.25, 0.2); sars = 0.9
	await _bekle(0.5)
	_menu(TEKRAR_SOZ if donus else _acilis(tur))

# ---------------------------------------------------------------- menu
func _acilis(n: int) -> String:
	if zor == 4: return _soyle(MOTOR_ACILIS.get(n, ["* Stockfish is waiting for your move."]).pick_random())
	if zor != 2 and ACILIS_EK.has(n): return _soyle(ACILIS_EK[n].pick_random())
	return (BEBEK_ACILIS if zor == 2 else ACILIS).get(n, "* Levy stares at the board.")
func _soyle(x) -> String:      # sesli sozse calar, yazisini verir
	if x is Array: ses.cal(x[1]); return x[0]
	return x
func _rakip() -> String: return "Stockfish" if zor == 4 else "Levy"
func _menu(s: String) -> void:
	durum = D.MENU
	ui.menu_acik = true; ui.yaz(s)
	gerilim_h = 0.0; arka.cekilsin = false

func _liste_ac(ad: String) -> void:
	liste_ad = ad; ui.liste_sec = 0; durum = D.LISTE
	if ad == "act" and olumsuz:      # Fischer'dan sonra tek parlayan secenek
		ui.liste = []
		for a in ["Check", "Sacrifice", "Mittens", "Gambit", "Analyze"]: ui.liste.append([a, "Not this time.", false])
		ui.liste.append(["Rook Sacrifice", "He can not destroy this one.\n100% TP", true, true]); ui.liste_sec = 5
		return
	if ad == "act":
		ui.liste = [["Check", "Look up your opponent", true], ["Sacrifice", "Throws a random piece", true], ["Mittens", "Calls Mittens for some strength\n50%% TP   %d left" % mittens, ui.tp >= 50.0 and mittens > 0],
			["Gambit", "Give 20 HP to gain 25% TP", ui.can > 20], ["Analyze", "Find the next move", true],
			["Engine", "It will not help you beat itself" if zor == 4 else "Stockfish shows you where to stand. One attack\n30% TP" if motor_hak > 0 else "You already got caught once", ui.tp >= 30.0 and motor_hak > 0 and zor != 4]]
	else:
		ui.liste = [["Water x%d" % esya.water, "Magnus's water. Heals %d HP" % AYAR[zor].su, esya.water > 0], ["Clock x%d" % esya.clock, "A chess clock. The next attack runs out of time", esya.clock > 0],
			["Book x%d" % esya.book, "A chess book. Slows the next attack", esya.book > 0], ["11 Bishops", "You do not need these", esya.bishops > 0]]

var konami := ""; var gpt_yazi := 0.0; var gpt_kale := []; var gpt_t := 0.0; var gpt_s := 0.0; var gpt_bitti := false
const GPT_SURE := 9.0
func _konami_yer() -> bool: return (durum == D.SEC and not hikayede and sec_on < 0.0) or (durum == D.HIKAYE and hik != null and hik.e == hik.E.SOR and hik.soru == "How hard?")
func _input(e: InputEvent) -> void:      # yukari yukari asagi asagi sol sag sol sag, geri, tamam
	if not (e is InputEventKey) or not e.pressed or e.echo or not _konami_yer(): return
	var t: int = e.physical_keycode; var c := ""
	if t in [KEY_UP, KEY_W]: c = "U"
	elif t in [KEY_DOWN, KEY_S]: c = "D"
	elif t in [KEY_LEFT, KEY_A]: c = "L"
	elif t in [KEY_RIGHT, KEY_D]: c = "R"
	elif t in [KEY_X, KEY_SHIFT, KEY_ESCAPE, KEY_BACKSPACE]: c = "B"
	elif t in [KEY_Z, KEY_ENTER, KEY_SPACE]: c = "A"
	if c == "": return
	konami = (konami + c).right(10)
	if c == "B" and konami.ends_with("UUDDLRLRB"): get_viewport().set_input_as_handled()      # geri tusu menuden cikarmasin
	elif c == "A" and konami == "UUDDLRLRBA":
		get_viewport().set_input_as_handled(); konami = ""; gpt = not gpt; gpt_yazi = 2.6; flas = 0.7; flas_renk = Color.WHITE; ses.cal("onay" if gpt else "geri")
func _gpt_ciz() -> void:      # yalniz yazi: acilinca ustte, acikken sag ust kosede
	if gpt_yazi > 0.0:
		var a := clampf(gpt_yazi, 0.0, 1.0); var y := "* ChatGPT joined the game." if gpt else "* ChatGPT left the game."
		Ciz.yazi(ust, Vector2(288 - Ciz.en(y, 20) / 2, 14), y, 20, Color(1, 1, 1, a), 0.0, 0.0)
	elif gpt: Ciz.yazi(ust, Vector2(568 - Ciz.en("ChatGPT", 16), 12), "ChatGPT", 16, Color(0.75, 0.75, 0.75, 0.9), 0.0, 0.0)
	for k in gpt_kale:
		var p: Vector2 = k.a.lerp(k.b, k.t) - Vector2(0, sin(k.t * PI) * 60.0)
		ust.draw_set_transform(p, k.t * 9.0); ust.draw_texture_rect(ui.kucuk.r, Rect2(-10, -10, 20, 20), false, Color(1, 1, 1, 0.95)); ust.draw_set_transform(Vector2.ZERO)
## Levy dovusunde: saldiri boyunca a1'den Levy'ye kale ucar; GPT_SURE saniye sonra oyun biter.
func _gpt_isle(d: float) -> void:
	gpt_yazi = maxf(0.0, gpt_yazi - d)
	for k in gpt_kale:
		k.t += d * 2.0
		if k.t >= 1.0: levy.atil = 1.0; sars = maxf(sars, 0.25); if randf() < 0.3: ses.cal("darbe", randf_range(0.9, 1.3))
	gpt_kale = gpt_kale.filter(func(k): return k.t < 1.0)
	if not gpt or gpt_bitti or durum != D.SALDIRI: return
	gpt_t += d; gpt_s -= d
	if gpt_s <= 0.0:
		gpt_s = 0.08; var hed: Vector2 = (balik.position if zor == 4 else levy.position) + Vector2(randf_range(-30, 30), randf_range(-20, 30))
		gpt_kale.append({"a": kutu.dunya(Vector2(-kutu.boy.x / 2 + 12, kutu.boy.y / 2 - 12)), "b": hed, "t": 0.0}); if randf() < 0.35: ses.cal("firlat", randf_range(1.1, 1.5))
	if gpt_t >= GPT_SURE: _gpt_son()
const GPT_SON := ["* ChatGPT played Ra1. Again.\n* It does not have a rook on a1.", "* Levy: \"WHAT IS THIS? That's not\n   a legal move! GET OUT OF HERE!\"", "* %s resigns anyway."]
func _gpt_son() -> void:
	gpt_bitti = true; durum = D.BEKLE
	if is_instance_valid(saldiri): uyari.s = null; yardim.s = null; saldiri.queue_free()
	sah.aktif = false; levy.delirme = 0.0; ses.bitir(); await kutu.kapa(); ui.yaz("")
	for l in GPT_SON: await _oku(l % _rakip() if "%s" in l else l)
	var t := create_tween(); t.tween_property(self, "perde", 1.0, 1.2); await t.finished
	durum = D.SON; _karart(); ses.cal("bir_sifir"); ara = {}
	son = {"t": 0.0, "p": Vector2.ZERO, "a": 9, "sec": false, "i": 0, "l": ["Play again", "Difficulty", "Resign"]}
	if hikayede: son.l = ["Continue"]
	await _bekle(5.5)
	son.sec = true
func _unhandled_input(e: InputEvent) -> void:
	if OS.has_feature("web") and not tiklandi:
		if (e is InputEventMouseButton or e is InputEventKey or e is InputEventScreenTouch) and e.is_pressed(): tik.emit()
		return
	if not (e is InputEventKey) or not e.pressed or e.echo: return
	var t: int = e.physical_keycode
	var ok := t in [KEY_Z, KEY_ENTER, KEY_SPACE]
	var iptal := t in [KEY_X, KEY_SHIFT, KEY_ESCAPE, KEY_BACKSPACE]
	var yon := Vector2i(int(t in [KEY_RIGHT, KEY_D]) - int(t in [KEY_LEFT, KEY_A]), int(t in [KEY_DOWN, KEY_S]) - int(t in [KEY_UP, KEY_W]))
	match durum:
		D.HIKAYE: if hik: hik.tus(e, ok, iptal, yon)
		D.SEC:
			if korkak >= 0.0:
				if ok: sec_atla = true
				return
			if sec_t < 0.4 or sec_on >= 0.0: return
			var sl := _sec_liste()
			var yeni: int = (4 if yon.y > 0 and zor < 4 else (0 if yon.y < 0 and zor >= 4 else (zor if yon.y != 0 else sl[clampi(sl.find(zor) + yon.x, 0, sl.size() - 1)])))
			if yeni != zor: zor = yeni; ses.cal("sec")
			elif ok: sec_on = 0.0; onay.emit()
		D.GIRIS, D.KONUS:
			if giris_harf < giris_metin.length():
				if ok or iptal: giris_harf = giris_metin.length()
			elif ok and giris_metin != "": onay.emit()
		D.MENU:
			if yon.x != 0:
				for i in DUGME_SAYISI:      # yok edilmis dugmeleri atla
					ui.secili = posmod(ui.secili + yon.x, DUGME_SAYISI)
					if not ui.secili in ui.yok: break
				ses.cal("sec")
			elif ok:
				ses.cal("onay")
				match ui.secili:
					0: _eylem("fight")
					1: _liste_ac("act")
					2: _liste_ac("item")
					3: _eylem("mercy")
					4: _eylem("defend")
			elif iptal: ui.tamamla()
		D.LISTE:
			var n: int = ui.liste.size()
			if yon.y != 0: ui.liste_sec = clampi(ui.liste_sec + yon.y, 0, n - 1); ses.cal("sec")
			elif yon.x != 0:
				var h: int = ui.liste_sec + yon.x * 3
				if h >= 0 and h < n: ui.liste_sec = h
				elif yon.x > 0 and ui.liste_sec < 3 and n > 3: ui.liste_sec = n - 1
				ses.cal("sec")
			elif ok:
				if ui.liste[ui.liste_sec][2]: ses.cal("onay"); _eylem(liste_ad + str(ui.liste_sec))
				else: ses.cal("geri")
			elif iptal:
				ui.liste = []; ui.tamamla(); durum = D.MENU; ses.cal("geri")
		D.OKU:
			if not ui.bitti():
				if ok or iptal: ui.tamamla()
			elif ok: onay.emit()
		D.SON:
			if son.get("sec", false):
				if yon.x != 0 or yon.y != 0: son.i = posmod(int(son.i) + yon.x + yon.y, son.l.size()); ses.cal("sec")
				elif ok:
					if son.l[son.i] == "Continue": _kapanis()
					elif son.l[son.i] == "Title screen": _basa_don()      # kayit Levy'de durur
					elif son.l[son.i] == "Resign":
						if not OS.has_feature("web"): get_tree().quit(); return
						tekrar = false; aradan = false; ara = {}; get_tree().reload_current_scene()      # tarayicida pencere kapanmaz: basa doner
					else:
						tekrar = true; sor = son.l[son.i] == "Difficulty"; aradan = son.l[son.i].begins_with("From")
						if sor: ara = {}
						get_tree().reload_current_scene()

## Telefonda oyunun icine dogrudan dokunma (576x324 koordinati).
func dokun(p: Vector2) -> void:
	var k := KEY_Z
	match durum:
		D.HIKAYE: if not hik or not hik.dokun(p): return
		D.MENU:
			var i := roundi((p.x - 185.0) / 49.0)
			if i < 0 or i > 4 or i in ui.yok or p.y < 222 or p.y > 272: return
			ui.secili = i
		D.LISTE:
			if p.y < 262: k = KEY_X
			else:
				var i := clampi(int((p.x - 24.0) / 132.0), 0, 1) * 3 + clampi(int((p.y - 264.0) / 18.0), 0, 2)
				if i >= ui.liste.size() or p.x > 310: return
				if i != ui.liste_sec: ui.liste_sec = i; ses.cal("sec"); return      # ilk dokunus secer (aciklama gorunur), ikinci onaylar
		D.SEC:
			if korkak < 0.0 and (p.y < 190 or p.y > 290 or sec_on >= 0.0): return
			var i: int = (5 if sec_hik and p.x > 340 else 4) if p.y > 250 else SEC_SIRA[0 if p.x < 122 else (1 if p.x < 222 else (2 if p.x < 396 else 3))]
			if i != zor and korkak < 0.0: zor = i; ses.cal("sec"); return      # ilk dokunus secer, ikinci onaylar
		D.SON:
			if not son.get("sec", false): return
			var sx := _son_x(); var b := 0
			for i in sx.size(): if p.x > sx[i] - 26.0: b = i
			son.i = b
	var e := InputEventKey.new(); e.physical_keycode = k; e.pressed = true; _unhandled_input(e)

func _son_x() -> Array:      # oyun sonu seceneklerinin yerleri: ortali, aralari esit
	var w := 0.0; var l := []
	for s in son.l: w += Ciz.en(s, 23) + 38.0
	var x := 288.0 - w / 2 + 26.0
	for s in son.l: l.append(x); x += Ciz.en(s, 23) + 38.0
	return l

func _oku(s: String) -> void:      # yaz ve onay bekle
	ui.yaz(s); durum = D.OKU
	await onay
	durum = D.BEKLE

# ---------------------------------------------------------------- eylemler
func _eylem(ad: String) -> void:
	durum = D.BEKLE; ui.liste = []; ui.menu_acik = false
	savun = false
	match ad:
		"fight":
			ui.yaz("* You attack."); magnus.ez = Vector2(1.35, 0.8)
			await _bekle(0.45)
			var t := create_tween()
			t.tween_property(levy, "kac", 58.0 if randf() < 0.5 else -70.0, 0.09).set_trans(Tween.TRANS_EXPO)
			t.tween_interval(0.35); t.tween_property(levy, "kac", 0.0, 0.25)
			firlatma = {}; _cizik()
			ses.cal("iska"); var kz = (MOTOR_KACIS if zor == 4 else KACIS).pick_random()
			if zor == 4: balik.atil = 0.6
			get_tree().create_timer(0.3).timeout.connect(func(): if not kz is Array: ses.cal("levy_kacis")); ui.sayi(Vector2(448, 92), "MISS", Color8(200, 190, 190))
			await _bekle(0.8)
			await _oku(_soyle(kz))
		"mercy":
			ui.yaz("* You offer a draw."); await _bekle(1.1)
			if beraber: await _berabere(); return
			var r = (MOTOR_RED if zor == 4 else RED).pick_random()
			if zor != 4 and not cik_dedi: r = CIK.pick_random()
			cik_dedi = true; levy.delirme = 0.5
			if not r is Array: ses.cal("levy_red")
			await _oku(_soyle(r))
			levy.delirme = 0.0
		"defend":
			savun = true; ses.cal("rok"); _tp(16.0); magnus.parlama = Color(0.6, 0.75, 1.0, 0.55); magnus.ez = Vector2(0.8, 1.12)
			await _bekle(0.5); ses.cal("levy_korkak")
			await _oku(ROK.pick_random() + "\n* " + (["Evaluation: no change.", "It castled ten moves ago.", "It saw that coming."].pick_random() if zor == 4 else "Levy: \"Coward.\""))
		"act0" when zor == 4: await _oku("* STOCKFISH: ATK 3600  DEF 3600\n* Your rating is about 800 points lower."); await _oku("* You can not beat it.\n* But you might get a draw.")
		"act0": await _oku("* LEVY: ATK 20  DEF 64\n* He has watched too many of your games."); await _oku("* That is not really Levy anymore.\n* Hitting him does not seem to help.")
		"act1": await _feda()
		"act2": await _mittens()
		"act3":
			_can(-20, false); _tp(25.0); ses.cal("hasar"); magnus.sars = 0.5
			if zor == 4 and randf() < 0.6: await _oku(_soyle(["* Levy: \"I don't care if the computer\n   is blessing it.\"", "levy_mac_umur"]))
			else: await _oku(GAMBIT.pick_random())
		"act4":
			for m in (MOTOR_IPUCU[clampi(tur, 1, MOTOR_TUR)] if zor == 4 else IPUCU[_siradaki()]): await _oku(m)
			if _plan().size() > 1: await _oku("* And he will not stop there.")
		"act5":
			if olumsuz: await _final(); return
			motor_hak -= 1; ui.tp_harca(30.0); yardim.acik = true; ses.cal("motor_ac"); hiz_carpani *= 1.10
			await _oku("* You check your phone under the table.\n* Stand on the green mark.")
			levy.delirme = 0.8; sars = 0.4; ses.cal("levy_hile")
			await _oku("* Levy: \"I think this is a cheater.\n   I said it out loud.\"")
		"item0": esya.water -= 1; _can(AYAR[zor].su, ui.max_can > 1); magnus.parlama = Color(0.4, 0.8, 1, 0.8); ses.cal("iyilesme"); await _oku(SU.pick_random() + "\n* You recovered %d HP." % AYAR[zor].su if ui.max_can > 1 else "* You drink your water.\n* You still have 1 HP.")
		"item1": esya.clock -= 1; kisalt = true; await _oku("* You press the clock.\n* %s is in time trouble." % _rakip())
		"item2": esya.book -= 1; hiz_carpani = 0.72; await _oku("* You open the book on page 1.\n* %s slows down to correct it." % _rakip())
		"item3": esya.bishops = 0; await _on_bir_fil()
	if durum == D.SON: return
	await _saldiri()

func _tp(m: float) -> void: ui.tp = clampf(ui.tp + m, 0.0, 100.0)
func _yorgun_mu() -> bool: return zor != 4 and tur >= YORGUN and tur < TUR_SAYISI
func _can(m: int, goster := true) -> void:
	ui.can = clampi(ui.can + m, 1 if (olumsuz and not zor in [1, 3]) or _yorgun_mu() else 0, ui.max_can)
	if goster or m < 0: ui.sayi(magnus.taban + Vector2(-12 + randf_range(-8, 8), -92), ("+%d" % m) if m > 0 else str(-m), Color8(90, 235, 100) if m > 0 else Color8(255, 235, 235))

func _cizik() -> void:
	for i in 7: parca.append({"tex": null, "p": Vector2(440 + i * 8, 70 + i * 12), "v": Vector2(40, 30), "r": 0.9, "w": 0.0, "g": 0.0, "t": -i * 0.015, "o": 0.22, "b": Vector2(13, 2.5), "c": Color(1, 0.95, 0.95)})

func _feda() -> void:
	var tas: Array = [["p", "pawn", 8], ["n", "knight", 16], ["b", "bishop", 16], ["q", "queen", 32]][[0, 0, 0, 1, 1, 1, 2, 2, 3][randi() % 9]]
	if OS.has_environment("GE_TAS"): tas = ["n", "knight", 16]
	feda_sayisi += 1
	ui.yaz("* You sacrifice a %s." % tas[1])
	ses.cal("firlat"); create_tween().tween_property(magnus, "yassi", 1.0, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _bekle(0.10)
	firlatma = {"p": Vector2(150, 130), "r": 0.0, "t": 0.0, "ad": tas[0], "iz": []}
	await _bekle(1.25)
	# videodaki gibi: Levy bir anda kararir, tas kafasinin ustunde bozulup erir
	ui.yaz("* %s destroys it." % _rakip()); ses.cal("yut"); balik.atil = 1.0      # once bicak, sesi bitince soz
	get_tree().create_timer(0.55).timeout.connect(func(): ses.cal("levy_feda_" + tas[0] if randf() < 0.45 else "levy_feda"))
	if zor == 4 and tas[0] == "q": ui.yaz(_soyle(["* Levy: \"Don't hang your queen.\"", "levy_mac_vezir"]))
	yut.basla(firlatma.ad, firlatma.p); firlatma = {}; levy.kararma = 1.0; sars = 0.4
	var t := create_tween(); t.tween_interval(0.12); t.tween_property(levy, "kararma", 0.0, 0.75).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	await _bekle(0.75)
	_tp(tas[2]); ui.sayi(Vector2(66, 60), "+%d%%" % tas[2], Color8(255, 170, 60))
	await _bekle(0.75)

func _kir(m: Vector2, yol: String, boy: float, r: Color, hiz: float, n := 5, omur := 1.1) -> void:
	var tx: Texture2D = load(yol)
	var c := float(tx.get_width()) / n
	for y in n:
		for x in n:
			var yer := (Vector2(x, y) - Vector2(n - 1, n - 1) / 2.0) * boy / n
			parca.append({"tex": tx, "bol": Rect2(x * c, y * c, c, c), "p": m + yer, "v": yer.normalized().rotated(randf_range(-0.5, 0.5)) * hiz * randf_range(0.3, 1.1) + Vector2(0, -50), "r": 0.0, "w": randf_range(-9, 9), "g": 330.0, "t": 0.0, "o": omur * randf_range(0.6, 1.0), "b": Vector2(boy, boy) / n * 1.1, "c": r})

func _mittens() -> void:
	mittens -= 1; ui.tp_harca(50.0); ui.yaz("* You call Mittens.")
	# kopan TP parcalari alttaki bara duser, Mittens bardan cikar ve isi bitince bara geri girer
	var yer := Vector2(236, 220)
	for i in 14:
		var p0 := Vector2(randf_range(54, 78), randf_range(110, 200)); var o := randf_range(0.30, 0.46); var g := 620.0
		parca.append({"tex": null, "p": p0, "v": (yer + Vector2(randf_range(-22, 22), 0) - p0) / o - Vector2(0, 0.5 * g * o), "r": randf() * 6.0, "w": randf_range(-9, 9), "g": g, "t": 0.0, "o": o, "b": Vector2(randf_range(5, 11), 3), "c": Color8(255, 150, 50)})
	await get_tree().create_timer(0.42).timeout
	ui.hop = 1.0; sars = 0.35; ses.cal("mittens"); _toz(yer)
	mitt.visible = true; mitt.position = yer + Vector2(0, 56); mitt.scale = Vector2(0.48, 0.80); mitt.rotation = -0.10
	var t := create_tween()
	t.tween_property(mitt, "position", yer + Vector2(0, -40), 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(mitt, "scale", Vector2(0.64, 0.62), 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(mitt, "rotation", 0.0, 0.34)
	await t.finished
	await _bekle(0.45)
	magnus.parlama = Color(0.3, 1.0, 0.4, 1.0); ses.cal("iyilesme"); _can(AYAR[zor].mittens, ui.max_can > 1)
	await _bekle(0.55)
	var ms: String = "* Mittens hisses at Stockfish.\n* You recovered %d HP." if zor == 4 and mittens == 1 else MITT.pick_random()
	await _oku(ms % AYAR[zor].mittens if ui.max_can > 1 else "* Mittens looks at the board.\n* She goes back to sleep.")
	t = create_tween()      # once dikilir, sonra bara dalar
	t.tween_property(mitt, "position", yer + Vector2(0, -47), 0.12).set_ease(Tween.EASE_OUT); t.parallel().tween_property(mitt, "scale", Vector2(0.56, 0.70), 0.12)
	t.tween_property(mitt, "position", yer + Vector2(0, 62), 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.parallel().tween_property(mitt, "scale", Vector2(0.50, 0.84), 0.20)
	await t.finished
	mitt.visible = false; ui.hop = 1.0; _toz(yer); ses.cal("kutu_kapa", 1.35)
	await _bekle(0.25)

func _toz(m: Vector2) -> void:      # panelin kenarindan kopan kirintilar
	for i in 10: parca.append({"tex": null, "p": m + Vector2(randf_range(-26, 26), 0), "v": Vector2(randf_range(-70, 70), randf_range(-130, -40)), "r": randf() * 6.0, "w": randf_range(-8, 8), "g": 420.0, "t": 0.0, "o": randf_range(0.35, 0.6), "b": Vector2(randf_range(3, 7), 2.4), "c": Color8(150, 140, 144)})

func _on_bir_fil() -> void:
	ui.yaz("* You put 11 bishops on the board.")
	await _bekle(1.5)
	create_tween().tween_property(levy, "delirme", 1.0, 0.3)
	ses.cal("levy_11fil"); sars = 0.8
	await _oku("* Stockfish tries to evaluate 11 bishops.\n* It needs a moment." if zor == 4 else "* Levy: \"WHAT ARE WE WATCHING?!\n   WHAT IS THIS?!\""); await ses.soz_bitsin()
	hiz_carpani = 1.45 if zor == 4 else 2.0; hasar_carpani = 1.5
	await _oku("* It is thinking much faster now.\n* This helped nobody." if zor == 4 else "* Levy has gone completely crazy.\n* This helped nobody.")

# ---------------------------------------------------------------- saldiri
var AYAR_DENE := []      # yalniz test
func _plan() -> Array:
	if not AYAR_DENE.is_empty(): return AYAR_DENE
	if olumsuz and kolay_say == 0: return AYAR[zor].son
	if olumsuz: return [["piyon", 0, false]] if kolay_say % 2 == 0 else [["kale", 0, true]]
	var l: Array = AYAR[zor].turlar[clampi(tur, 1, TUR_SAYISI) - 1]
	return l.slice(-2) if kisalt and l.size() > 1 else l      # satranc saati
func _siradaki() -> String: return _plan()[0][0]

func _saldiri() -> void:
	durum = D.BEKLE
	gerilim_h = 1.0; arka.cekilsin = true; ses.cal("kutu_ac")
	var ilk: String = _plan()[0][0]; ses.cal("levy_" + ilk if ilk in SOZLU else "levy_saldiri")
	sah.yer = Vector2(-8, 20)
	get_tree().create_timer(0.95).timeout.connect(func(): sah.aktif = true)
	await kutu.ac()
	ui.yaz(""); vur_say = 0; can_bas = ui.can; mac_say = 3.0
	if zor == 4 and (tur == 1 or randf() < 0.45): _mac("bas")
	for p in _plan():
		saldiri = SALDIRILAR[p[0]].new()
		saldiri.kutu = kutu; saldiri.sah = sah; saldiri.levy = levy; saldiri.ses = ses; sah.ust = -INF
		saldiri.hiz = hiz_carpani * SALDIRI_HIZI * ((0.8 if kolay_say > 0 else AYAR[zor].son_hiz) if olumsuz else AYAR[zor].hiz[clampi(tur, 1, TUR_SAYISI) - 1])
		if p[0] == "kistir": saldiri.hiz = 1.0; saldiri.adim.connect(func(): ses.cal("vurus"); sars = 0.7)
		saldiri.zorluk = p[1]; saldiri.kisalt = kisalt or p[2]
		if olumsuz and kolay_say > 0 and "kolay" in saldiri: saldiri.kolay = true
		if p[0] == "motor": saldiri.tek = zor == 4; saldiri.oran = ui.can / float(ui.max_can)
		saldiri.z_index = 3; saldiri.kur(); uyari.s = saldiri; add_child(saldiri)
		yardim.s = saldiri if p[0] != "kistir" else null
		if p[0] in SOZLU and p != _plan()[0]: ses.cal("levy_" + p[0])
		balik.atil = 1.0; levy.atil = 1.0      # her saldiri one atilarak baslar
		durum = D.SALDIRI
		await saldiri.bitti
		if durum != D.SALDIRI: return
		uyari.s = null; saldiri.queue_free()
	durum = D.BEKLE
	hiz_carpani = 1.0; hasar_carpani = 1.0; kisalt = false; yardim.acik = false; yardim.s = null
	create_tween().tween_property(levy, "delirme", 0.0, 0.5)
	ses.cal("kutu_kapa")
	get_tree().create_timer(0.25).timeout.connect(func(): sah.aktif = false)
	await kutu.kapa()
	sah.aktif = false
	await _tur_arasi()

const LAZER_TP := 35.0; const LAZER_SANS := 0.35
## Saldiri bitince bazen: Levy soyler ve soz biter bitmez TP barini gozleriyle vurur, TP sifirlanir.
func _tp_lazer() -> void:
	durum = D.BEKLE; ui.yaz("* You're about to get lasered.")
	while not ui.bitti(): await get_tree().process_frame
	ses.cal("yut"); yut.basla("p", Vector2(66, 126), false); levy.kararma = 1.0; levy.delirme = 0.6; sars = 0.5
	var t := create_tween(); t.tween_interval(0.12); t.tween_property(levy, "kararma", 0.0, 0.75); t.parallel().tween_property(levy, "delirme", 0.0, 0.75)
	await get_tree().create_timer(0.12).timeout
	ui.tp_catla(); ses.cal("sah_catla"); sars = 0.6      # once catlar...
	await get_tree().create_timer(0.42).timeout
	var m: float = ui.tp
	ui.tp_kir(Vector2(70, 126)); ui.tp = 0.0; ui.tp_yumusak = 0.0      # ...sonra parcalanir, parcalar yere dokulur
	ui.sayi(Vector2(66, 60), "-%d%%" % int(round(m)), Color8(255, 70, 50)); ses.cal("vurus"); ses.cal("sah_kiril"); sars = 1.0; flas = 0.7; flas_renk = Color(1, 0.12, 0.08)
	await get_tree().create_timer(1.05).timeout
	ui.yaz(LAZER.pick_random()); await get_tree().create_timer(0.55).timeout
	ui.tp_topla(); await get_tree().create_timer(0.50).timeout
	ses.cal("sah_birles"); sars = 0.3
	while not ui.bitti(): await get_tree().process_frame
	await get_tree().create_timer(0.7).timeout

# ---------------------------------------------------------------- VS Stockfish
## Levy'nin mac anlatimi: yazi alt seritte, saldiri surerken de cikar.
func _mac(ad: String) -> void:
	if zor != 4 or ses.saat < ses.sus_t: return
	ui.yaz(_soyle(MAC[ad].pick_random())); mac_say = 6.5
func _isabet() -> String:
	var i := clampf(100.0 - vur_say * 8.7 - (randf_range(0.2, 3.4) if vur_say else 0.0), 11.3, 100.0); isabet.append(i)
	var s := "* Accuracy: %.1f\n* " % i
	if vur_say == 0: return s + _soyle(MAC.hic.pick_random())
	return s + NOT[mini(vur_say, 5) / 2 + 1 if vur_say > 1 else 1].pick_random()
## Sen menude dusunurken o da dusunur: 3. turdan sonra uzerinde durdugun dugmeyi isaretler ve vurur. Oldurmez.
const PON_TUR := 3; const PON_UYAR := 1.15
func _dusun(d: float) -> void:
	if not (zor == 4 and tur >= PON_TUR and not beraber and durum in [D.MENU, D.LISTE]):
		if not pon.is_empty(): pon = {}; pon_c.queue_redraw()
		pon_say = 1.5; return
	var l: bool = durum == D.LISTE; var su: int = ui.liste_sec if l else ui.secili
	if pon.is_empty():
		pon_say -= d
		if pon_say <= 0.0: pon = {"i": su, "l": l, "t": 0.0, "vur": false, "n": randi() % 24, "ad": ["r", "q", "b"].pick_random()}; ses.cal("siyir", 0.6); balik.atil = 0.35
		return
	if pon.l != l: pon = {}; pon_say = 0.7; pon_c.queue_redraw(); return
	pon.t += d; pon_c.material.set_shader_parameter("t", zaman); pon_c.queue_redraw()
	if pon.t >= PON_UYAR and not pon.vur:
		pon.vur = true; ses.cal("vurus"); sars = maxf(sars, 0.35); _toz(_pon_yer() + Vector2(0, 8))
		if su == pon.i and ui.can > 1:
			_can(-mini(8, ui.can - 1)); ui.vurus = 1.0; magnus.sars = 0.7; magnus.geri = 0.7; ses.cal("hasar"); mobil.titre(30)
			ui.sayi(_pon_yer() + Vector2(6, -14), "??", Color8(255, 70, 60))
	elif pon.t > PON_UYAR + 0.45: pon = {}; pon_say = [1.5, 1.2, 0.95, 0.7][clampi(tur - PON_TUR, 0, 3)]
func _pon_yer() -> Vector2: return Vector2(52.0 + (int(pon.i) / 3) * 132.0, 275.0 + (int(pon.i) % 3) * 18.0) if pon.l else Vector2(185 + int(pon.i) * 49.0, 246)
func _pon_ciz() -> void:      # yukaridan inen lanetli tas
	if pon.is_empty() or pon.t < PON_UYAR - 0.13: return
	var b: float = pon.t - PON_UYAR; var m := _pon_yer() + Vector2(0, 12.0 + minf(b / 0.13, 0.0) * 280.0)
	for i in 2:
		pon_c.draw_set_transform(m - Vector2(0, (1 - i) * 26.0))
		pon_c.draw_texture_rect(load("res://gorsel/tas_%s.png" % pon.ad), Rect2(-34, -62, 68, 64), false, Color(1.0, 0.85, pon.n / 50.0, (1.0 if i else 0.25) * (1.0 - smoothstep(0.2, 0.45, b))))
func _pon_ok() -> void:      # balIgin gozunden dugmeye ok + hedef halkasi
	if pon.is_empty() or pon.t > PON_UYAR: return
	var g := clampf(pon.t / 0.2, 0, 1); var o := clampf(pon.t / PON_UYAR, 0, 1); var m := _pon_yer(); var r := Color(0.36, 0.92, 0.74, 0.75 * g).lerp(Color(1.0, 0.22, 0.16, 0.9), smoothstep(0.55, 0.8, o))
	var a: Vector2 = balik.position + balik.gozler()[0]; var y: Vector2 = (m - a).normalized(); var uc := a.lerp(m - y * 24.0, ease(g, 0.4)); var dik := y.orthogonal()
	var q := [a + dik * 1.4, uc + dik * 2.8, uc - dik * 2.8, a - dik * 1.4]; var b := [uc + dik * 8.0, uc + y * 14.0, uc - dik * 8.0]
	for l in [q, b]:
		var pa := PackedVector2Array(l)
		for i in pa.size(): pa[i] += Vector2(Ciz.h(i + 3.0, Ciz.k), Ciz.h(i + 8.0, Ciz.k)) * 1.8
		ust.draw_primitive(pa, PackedColorArray([r]), PackedVector2Array())
	var h := PackedVector2Array(); var ra := lerpf(40.0, 22.0, o) if not pon.l else lerpf(26.0, 12.0, o)
	for i in 16: h.append(m + Vector2.from_angle(i * TAU / 16) * Vector2(ra, ra * 0.8) + Vector2(Ciz.h(i, Ciz.k), Ciz.h(i + 20.0, Ciz.k)) * 1.4)
	Ciz.cizgi(ust, h, r, 1.8)
func _hasar() -> int: return int(round(float(AYAR[zor].son_hasar if olumsuz else AYAR[zor].hasar[clampi(tur, 1, AYAR[zor].hasar.size()) - 1]) * hasar_carpani * (0.5 if savun else 1.0)))

func _tur_arasi() -> void:
	tur = TUR_SAYISI if coktu else tur + 1      # yorgunken can biterse olunmez: dogrudan son tura
	coktu = false; sah.ust = -INF
	if olumsuz:
		kolay_say += 1; ui.tp = 100.0; balik.gor_h = 0.0
		_menu("* The engine says the rook sac loses.\n* You want to do it anyway." if kolay_say == 1 else "* Fischer points at the rook.")
		return
	gerilim_h = 0.0; arka.cekilsin = false
	if zor == 4:
		if tur == ARA_TUR: ara = {"mittens": mittens, "esya": esya.duplicate(), "tp": ui.tp, "motor": motor_hak}
		balik.zay_h = minf((tur - 1) / 5.0, 1.0); savun = false
		await _oku(_isabet())
		if tur > MOTOR_TUR:
			beraber = true; balik.sabit = true; ui.yok = [0, 1, 2, 4]; ui.secili = 3
			await _oku("* Evaluation: 0.00"); await _oku("* It is looking for a win.\n* It can not find one.")
			_menu("* There is nothing left to calculate.")
		else:
			if tur == PON_TUR: await _oku("* It thinks on your time now.\n* Keep moving between the buttons.")
			var mt := ceili(ui.can / float(_hasar()))
			if mt > 2: _menu(_acilis(tur))
			elif randf() < 0.5: _menu(_soyle(MAC.az[0]))
			else: _menu(MOTOR_TEHLIKE.pick_random() % mt)
		return
	if zor == 1 and ui.yok.is_empty() and tur <= TUR_SAYISI: await _yok_et()
	if tur <= TUR_SAYISI and not ui.tp_yok and ui.tp > LAZER_TP and (randf() < LAZER_SANS or OS.has_environment("GE_LAZER")): await _tp_lazer()
	if tur == ARA_TUR: ara = {"mittens": mittens, "esya": esya.duplicate(), "tp": ui.tp, "motor": motor_hak}
	if tur > TUR_SAYISI:      # butun turlari atlatan oyuncu da Fischer'a ulasir
		magnus.sars = 0.6; await _oku("* You try to lift your hand.\n* It does not move.")
		await _oku("* Your king falls over.")
		_fischer(); return
	if YORGUN_CAN.has(tur):
		var ilk: bool = tur == YORGUN
		if ilk:
			magnus.yorgun = true; magnus.sars = 0.8; sars = 0.4
			await _oku("* You have been playing for hours.\n* Your hands are shaking.")
		create_tween().tween_property(ui, "max_can", YORGUN_CAN[tur], 0.6); ui.can = mini(ui.can, YORGUN_CAN[tur])
		ses.cal("yorulma")
		if tur == TUR_SAYISI: await _oku("* You can barely hold a piece.\n* Max HP fell to 1.")
		else: await _oku(("* Magnus is getting tired.\n* Max HP fell to %d." if ilk else "* You are so tired.\n* Max HP fell to %d.") % YORGUN_CAN[tur])
	_menu(_acilis(tur) if ui.can > 40 or tur == 8 else _soyle(TEHLIKE.pick_random()))

func _carpisma(d: float) -> void:
	if saldiri.siyir > 0.0 and sah.dokunulmaz <= 0.0:      # kil payi: yalniz TP verir, efekti yok (kullanici kapattirdi)
		_tp(saldiri.siyir * 5.0 * d)
	if saldiri.vurdu and sah.dokunulmaz <= 0.0 and not gpt:
		_can(-_hasar()); vur_say += 1
		if zor == 4 and ui.can > 0 and mac_say <= 0.0: _mac("dusus" if can_bas - ui.can > 70 and randf() < 0.6 else "vur")
		sah.dokunulmaz = 0.7; magnus.sars = 1.0; magnus.parlama = Color(1, 0.9, 0.9, 0.85); ui.vurus = 1.0; sars = maxf(sars, 0.5)
		mobil.titre(45); magnus.geri = 1.0
		ses.cal("hasar"); if ui.can > 0 and randf() < 0.35: ses.cal("levy_hasar")
		if _yorgun_mu() and ui.can <= 1 and not coktu: coktu = true; saldiri.t = saldiri.son
		if ui.can <= 0:
			if tur >= YORGUN and not olumsuz and zor != 4: _fischer()
			else: _son()

# ---------------------------------------------------------------- oyun sonu
func _karart() -> void:          # her sey gider, yalniz sah kalir
	if is_instance_valid(saldiri): saldiri.set_process(false); saldiri.visible = false; saldiri.queue_free()
	uyari.s = null; sah.aktif = false; kutu.oynasin = false; levy.kararma = 0.0
	yardim.acik = false; yardim.s = null; balik.gor = 0.0; balik.gor_h = 0.0
	for n in [arka, levy, magnus, ui, kutu, uyari, yut, sah, mitt, bobby]: n.visible = false
	parca = []; gerilim = 0.0; gerilim_h = 0.0; perde = 1.0; sars = 0.0

func _son() -> void:
	durum = D.SON
	var yer: Vector2 = sah.position
	ses.olum(); _karart()
	son = {"t": 0.0, "p": yer, "a": 0, "sec": false, "i": 0, "l": ["Play again", "Difficulty", "Resign"] if ara.is_empty() or tur < ARA_TUR else ["Play again", "From turn %d" % ARA_TUR, "Difficulty", "Resign"]}
	if hikayede: son.l.erase("Difficulty"); son.l[-1] = "Title screen"
	create_tween().tween_property(self, "son:p", Vector2(288, 146), 0.9).set_trans(Tween.TRANS_SINE)
	await _bekle(1.35 * TEMPO)
	son.a = 1; son.t = 0.0; ses.cal("sah_catla"); sars = 0.5      # ortadan ikiye ayrilir
	await _bekle(1.9 * TEMPO)
	son.a = 2; ses.cal("sah_kiril"); sars = 0.8
	for s in [-1, 1]: _kir(Vector2(288 + s * 13, 146), "res://gorsel/kucuk_k.png", 22.0, Color(1, 0.05, 0.06), 150.0, 4, 1.7)
	await _bekle(1.5 * TEMPO)
	son.a = 3; son.t = 0.0; giris_metin = "* Mate. As announced." if zor == 4 else _soyle(SONRAKI if olum_say == 0 or randf() < 0.3 else MATLAR.pick_random()); olum_say += 1; giris_harf = 0.0
	await _bekle(1.1 * TEMPO)
	son.sec = true

# ---------------------------------------------------------------- Fischer
func _konus(l: Array) -> void:
	for m in l:
		giris_metin = m; giris_harf = 0.0
		await onay
	giris_metin = ""

func _fischer() -> void:
	durum = D.KONUS; giris_metin = ""
	var yer: Vector2 = sah.position if sah.gorunur > 0.5 else Vector2(288, 146)
	ses.olum(); _karart()
	son = {"t": 0.0, "p": yer, "a": 0}
	create_tween().tween_property(self, "son:p", Vector2(288, 146), 0.9).set_trans(Tween.TRANS_SINE)
	await _bekle(2.0)
	son.a = 1; son.t = 0.0; ses.cal("sah_catla"); sars = 0.5
	await _bekle(2.6)                                   # catlak durur; kirilmaz
	create_tween().tween_property(self, "son:p", Vector2(360, 236), 0.9).set_trans(Tween.TRANS_SINE)
	bobby.z_index = 11; bobby.position = Vector2(104, 178); bobby.scale = Vector2(0.92, 0.92); bobby.modulate = Color(1, 1, 1, 0); bobby.visible = true
	ses.cal("fischer_gel"); create_tween().tween_property(bobby, "modulate:a", 1.0, 1.4)
	await _bekle(2.2)
	await _konus(["* You are tipping your king?\n  In this position?", "* I was thirteen when I gave up\n  my queen. They all laughed.", "* Twenty-four moves later\n  nobody was laughing.",
		"* He destroys everything\n  you throw at him.", "* So throw the one piece\n  he would never expect.", "* The rook, Magnus."])
	son.a = 5; son.t = 0.0; ses.cal("sah_birles")        # iki yari birlesir
	await _bekle(0.75)
	son.a = 6; son.t = 0.0; sars = 0.5; flas = 1.0; flas_renk = Color(1, 0.9, 0.7)
	await _konus(["* You are filled with\n  determination."])
	# geri donus: bogukluk kalkar, artik olunmez
	durum = D.BEKLE; son = {}; ses.canlan()
	if zor == 1: ui.yok = [0, 2, 3, 4]; ui.tp_yok = false; ui.secili = 1; ui.tp_topla()      # Fischer ACT'i geri getirir, TP bari yerden toplanir
	olumsuz = true; kolay_say = 0; hiz_carpani = 1.0; hasar_carpani = 1.0; kisalt = false; savun = false
	for n in [arka, levy, magnus, ui, uyari, yut, sah]: n.visible = true
	sah.gorunur = 0.0; sah.dokunulmaz = 0.0; kutu.visible = false
	magnus.yorgun = false; ui.max_can = 160; ui.can = 160; ui.can_yumusak = 1.0
	perde = 0.0; flas = 1.0; flas_renk = Color(1, 0.85, 0.5); sars = 0.9; magnus.parlama = Color(1, 0.85, 0.5, 1.0)
	bobby.z_index = 0; bobby.position = Vector2(104, 122); bobby.scale = Vector2(0.50, 0.50); bobby.modulate = Color(0.85, 0.9, 1.0, 0.62)
	await _oku("* Bobby Fischer stands behind you.\n* " + ("He holds your king up, but you have to dodge." if zor in [1, 3] else "You cannot lose anymore."))
	ses.cal("levy_son"); levy.delirme = 1.0
	await _oku("* Levy: \"You are not\n   checkmating me, Magnus!\""); await ses.soz_bitsin()
	ses.cal("levy_motor_ac"); await _oku("* Levy: \"Gonna turn on Stockfish\n   in the middle of the game.\""); await ses.soz_bitsin()
	balik.arkada = true; balik.zay_h = 0.35; balik.gor_h = 1.0; ses.cal("motor_ac"); flas = 0.9; flas_renk = Color(0.3, 1.0, 0.8); sars = 0.5
	await _oku("* Levy is using an engine now.")
	levy.delirme = 1.0; ui.yaz("* They attack with everything they have.")
	await _saldiri()

# ---------------------------------------------------------------- final
func _final() -> void:
	ui.yaz("* You sacrifice... THE ROOK."); ui.tp_harca(ui.tp); feda_sayisi += 1
	ses.cal("firlat"); magnus.parlama = Color(1, 0.85, 0.5, 1.0)
	create_tween().tween_property(magnus, "yassi", 1.0, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _bekle(0.10)
	firlatma = {"p": Vector2(150, 130), "r": 0.0, "t": 0.0, "ad": "r", "iz": []}
	await _bekle(1.9)
	for m in ["* Levy tries to destroy it.", "* Levy tries to destroy it again.", "* It is still there."]:
		ui.yaz(m); ses.cal("yut"); yut.basla("r", firlatma.p, false); levy.kararma = 1.0; levy.delirme = minf(levy.delirme + 0.4, 1.0); sars = 0.6
		create_tween().tween_property(levy, "kararma", 0.0, 0.8).set_delay(0.1)
		await _bekle(1.7)
	ses.cal("levy_kale"); levy.delirme = 1.0
	await _oku("* Levy: \"HE SACRIFICES...\n   THE ROOOOOOK!\""); await ses.soz_bitsin()
	# kale patlar, lanet dagilir, muzik kesilir
	ses.bitir(); ses.cal("lanet_kir"); sars = 1.0; flas = 2.6; flas_renk = Color(1, 1, 1)
	_kir(firlatma.p, "res://gorsel/kucuk_r.png", 40.0, Color(1, 0.95, 0.9), 210.0, 5, 1.6); firlatma = {}
	levy.delirme = 0.0; levy.duzel()
	create_tween().tween_property(levy, "dagil", 1.0, 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ui.yaz(""); await _bekle(3.6)
	ses.sakin_baslat()
	ses.cal("iyi_levy_uyanis")
	await _oku("* Levy: \"...What?\""); await ses.soz_bitsin()
	ses.cal("iyi_levy_kale")
	await _oku("* Levy: \"Sacrificed...\n   THE ROOK ON F3!\""); await ses.soz_bitsin()
	ses.cal("iyi_levy_kanal")
	await _oku("* Levy: \"Peace out.\n   Get out of here!\""); await ses.soz_bitsin()
	create_tween().tween_property(bobby, "modulate", Color(1, 1, 1, 0.95), 0.6)
	await _oku("* Fischer: \"Not bad.\n   I would have played it faster.\"")
	ses.cal("fischer_git"); create_tween().tween_property(bobby, "modulate:a", 0.0, 1.6)
	create_tween().tween_property(bobby, "position:y", bobby.position.y - 26.0, 1.6)
	await _oku("* You turn around.\n* Fischer is gone.")
	await _oku("* Levy stops the clock.\n* He shakes your hand.")
	var t := create_tween(); t.tween_property(self, "perde", 1.0, 1.2); await t.finished
	durum = D.SON; _karart(); ses.cal("bir_sifir"); ara = {}
	son = {"t": 0.0, "p": Vector2.ZERO, "a": 9, "sec": false, "i": 0, "l": ["Play again", "Difficulty", "Resign"]}
	if hikayede: son.l = ["Continue"]
	await _bekle(5.5)
	son.sec = true

## Stockfish'in sonu: yenilmez, ama beraberligi kabul eder.
func _berabere() -> void:
	ses.bitir(); await _oku("* It checks the position one last time.")
	await _oku("* Stockfish accepts.")
	await _oku(_soyle(["* Levy: \"How is it a draw?\"", "levy_mac_ber"])); await ses.soz_bitsin()
	ses.sakin_baslat(); balik.gor_h = 0.0; ses.cal("fischer_git")
	await _oku("* Your CPU fan finally calms down.")
	await _oku(_soyle(["* Levy: \"Look at the evaluation plummet,\n   right? This is a draw.\"", "levy_mac_son"])); await ses.soz_bitsin()
	await _oku("* You drew against Stockfish.\n* Nobody is going to believe you.")
	var t := create_tween(); t.tween_property(self, "perde", 1.0, 1.2); await t.finished
	durum = D.SON; _karart(); ses.cal("bir_sifir"); ara = {}
	son = {"t": 0.0, "p": Vector2.ZERO, "a": 9, "sec": false, "i": 0, "l": ["Play again", "Difficulty", "Resign"], "yari": true}
	await _bekle(5.5)
	son.sec = true

# ---------------------------------------------------------------- en ust cizim
func _ust_ciz() -> void:
	var kt: Texture2D = ui.kucuk.k
	if not firlatma.is_empty():
		var tx: Texture2D = ui.kucuk[firlatma.ad]
		for i in range(firlatma.iz.size() - 1, -1, -1):
			ust.draw_set_transform(firlatma.iz[i], firlatma.r - i * 0.3); ust.draw_texture_rect(tx, Rect2(-17, -17, 34, 34), false, Color(1, 0.9, 0.9, 0.16 if i > 0 else 0.0))
		ust.draw_set_transform(firlatma.p, firlatma.r, Vector2(1.0 + Ciz.h(Ciz.k) * 0.12, 1.0 + Ciz.h(Ciz.k, 4.0) * 0.12))
		ust.draw_texture_rect(tx, Rect2(-17, -17, 34, 34), false, Color(1, 0.93, 0.93))
		ust.draw_set_transform(Vector2.ZERO)
	if flas > 0.0: ust.draw_rect(Rect2(-40, -40, 660, 410), Color(flas_renk, flas * 0.35))
	if perde > 0.0: ust.draw_rect(Rect2(-40, -40, 660, 410), Color(0, 0, 0, perde))
	for p in parca:
		if p.t < 0.0: continue
		var c: Color = p.c; c.a = clampf((p.o - p.t) / 0.3, 0, 1)
		ust.draw_set_transform(p.p, p.r)
		if p.tex: ust.draw_texture_rect_region(p.tex, Rect2(-p.b / 2, p.b), p.bol, c)
		else: ust.draw_rect(Rect2(-p.b / 2, p.b), c)
	ust.draw_set_transform(Vector2.ZERO)
	_pon_ok()
	if durum == D.SEC: _sec_ciz()
	_gpt_ciz()
	if hazir: Ciz.yazi(ust, Vector2(288 - Ciz.en("READY", 84) / 2, 186), "READY", 84, Color8(255, 60, 40), 3.0, 2.0)
	if durum in [D.GIRIS, D.KONUS]:
		var gx := 130.0 if durum == D.GIRIS else 212.0
		var y := 138.0
		for s in giris_metin.substr(0, int(giris_harf)).split("\n"):
			Ciz.yazi(ust, Vector2(gx, y), s, 24, Color8(214, 202, 202), y, 0.0 if bekle_tik else 1.0); y += 28
		if giris_metin != "" and giris_harf >= giris_metin.length() and int(zaman * 2.5) % 2 == 0:
			ust.draw_texture_rect(kt, Rect2(440 if durum == D.GIRIS else 520, 210, 18, 18), false, Color8(225, 212, 212) if bekle_tik else Color(1, 0.07, 0.08))
	if not son.is_empty():
		var kr := Color(1.0, 0.05, 0.06); var m: Vector2 = son.p
		if son.a == 0:
			ust.draw_set_transform(m, Ciz.h(Ciz.k) * 0.05); ust.draw_texture_rect(kt, Rect2(-12, -12, 24, 24), false, kr.darkened(0.35 if son.t < 0.5 else 0.0))
		elif son.a == 6:
			for i in 3: ust.draw_set_transform(m, 0.0, Vector2.ONE * (1.15 + i * 0.22 + 0.06 * sin(zaman * 5.0))); ust.draw_texture_rect(kt, Rect2(-12, -12, 24, 24), false, Color(1, 0.55, 0.2, 0.20))
			ust.draw_set_transform(m, Ciz.h(Ciz.k) * 0.05); ust.draw_texture_rect(kt, Rect2(-12, -12, 24, 24), false, kr)
		elif son.a in [1, 5]:
			var o := ease(clampf(son.t / 0.35, 0, 1), 0.4)
			if son.a == 5: o = 1.0 - smoothstep(0.0, 0.42, son.t)
			for s in [-1, 1]:
				var ti := Ciz.h(Ciz.k, s) * (0.4 if son.t < 1.3 or durum == D.KONUS else 2.2)
				ust.draw_set_transform(m + Vector2(s * (6 + 8 * o) + ti, -2 * o), s * 0.5 * o)
				ust.draw_texture_rect_region(kt, Rect2(-6, -12, 12, 24), Rect2(0 if s < 0 else 12, 0, 12, 24), kr)
		ust.draw_set_transform(Vector2.ZERO)
		if son.a == 3:
			var n := mini(int(son.t * 16.0), giris_metin.length())
			Ciz.yazi(ust, Vector2(288 - Ciz.en(giris_metin, 34) / 2, 130), giris_metin.substr(0, n), 34, Color8(225, 212, 212), 2.0, 1.5)
		if son.a == 9:
			var g := clampf(son.t / 0.5, 0, 1); var b := 112.0 + 60.0 * (1.0 - ease(g, 0.3))
			var bs: String = "1/2-1/2" if son.has("yari") else "1-0"
			if son.has("yari"): b *= 0.8
			Ciz.yazi(ust, Vector2(288 - Ciz.en(bs, b) / 2, 130), bs, b, Color(0.94, 0.89, 0.88, g), 2.0, 2.2)
			var yz := ["Draw by exhaustion" if son.has("yari") else ("%s wins by sacrifice" % load("res://betik/hikaye.gd").isim if hikayede else "Magnus wins by sacrifice"), "%s     Turns: %d     Accuracy: %.1f" % [ZOR_AD[zor], MOTOR_TUR, isabet.reduce(func(x, z): return x + z, 0.0) / maxi(1, isabet.size())] if son.has("yari") else "%s     Turns: %d     Pieces sacrificed: %d" % [ZOR_AD[zor], tur, feda_sayisi], "inspired by @rice.the.shoplifter"]
			for i in 3:
				var ya := clampf((son.t - 1.0 - i * 0.7) * 2.0, 0, 1); var by: float = [24.0, 18.0, 16.0][i]
				if gpt_bitti: yz[0] = "ChatGPT wins by illegal moves"; yz[1] = "%s     Rooks from a1: too many" % ZOR_AD[zor]
				if ya > 0.0: Ciz.yazi(ust, Vector2(288 - Ciz.en(yz[i], by) / 2, [172, 198, 304][i]), yz[i], by, Color(0.72, 0.64, 0.64, ya * (1.0 if i == 0 else 0.75)), i * 5.0)
		if son.get("sec", false):
			var sx := _son_x()
			for i in sx.size():
				var v := Vector2(sx[i], 206 if son.a == 3 else 252); var sc: bool = son.i == i
				if sc: ust.draw_texture_rect(kt, Rect2(v.x - 24, v.y - 15, 19, 19), false, kr)
				Ciz.yazi(ust, v, son.l[i], 23, Color8(255, 232, 70) if sc else Color8(150, 138, 138), i * 9.0)
