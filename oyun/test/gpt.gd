extends "res://test/ekran.gd"
## ChatGPT modu: serbest oyunda Konami kodu, sonra David dovusu ve Levy dovusu ne kadar suruyor. GE_RESIM=<klasor>
func konami() -> void:
	for k in [KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_LEFT, KEY_RIGHT, KEY_X, KEY_Z]: await tus(k); await sn(0.12)
func _initialize() -> void:
	var sv = load("res://betik/savas.gd"); sv.baslik = true; sv.gpt = false; change_scene_to_file("res://ana.tscn"); await sn(2.5); s = current_scene
	var h = s.hik; await tus(KEY_Z); await sn(1.5); await tus(KEY_RIGHT); await sn(0.4); await tus(KEY_Z); await sn(1.6)
	await tus(KEY_DOWN); await tus(KEY_Z); await sn(1.2); print("soru ", h.soru, " gpt ", sv.gpt)
	await konami(); await sn(0.3); print("konami sonrasi: soru ", h.soru, " gpt ", sv.gpt); await cek("a_konami")
	await sn(1.0); await tus(KEY_Z); await sn(2.0); var d = h.ders; print("ders ", d != null, " ", d.kim if d else "")
	var t := 0; var bas := -1; var son := ""
	while is_instance_valid(h) and current_scene == s and t < 60 * 120:
		await process_frame; t += 1
		if h.e == h.E.SOR and h.soru == "Good game.": print("KOC bitti, sure ", t / 60, " s, ilk saldiridan beri ", (t - bas) / 60 if bas >= 0 else -1, " s, sonuc ", son); break
		if is_instance_valid(d) and d.oyun and bas < 0: bas = t
		if is_instance_valid(d): son = d.sonuc + " vurulma %d" % d.toplam_vurulma
		if is_instance_valid(d) and d.oyun and t % 40 == 0: await cek("b_dovus_%04d" % t)
		if t % 12 == 0: await tus(KEY_Z)
	await sn(0.8); await tus(KEY_DOWN); await sn(0.2); await tus(KEY_DOWN); await sn(0.2); await tus(KEY_Z); await sn(3.0); s = current_scene; h = s.hik
	print("baslik, gpt hala ", sv.gpt)
	await tus(KEY_Z); await sn(1.5); await tus(KEY_RIGHT); await sn(0.4); await tus(KEY_Z); await sn(1.6)
	h = s.hik; print("soru ", h.soru); h.sec = 0; await tus(KEY_Z); await sn(1.5)
	var g := 0
	while s.durum != s.D.SEC and g < 600: await process_frame; g += 1
	await sn(0.6); print("levy secim durum ", s.durum, " ", s.D.SEC); await konami(); print("SEC'te konami: gpt ", sv.gpt, " (kapandi mi)"); await konami(); print("tekrar: gpt ", sv.gpt)
	await tus(KEY_Z); t = 0
	while t < 60 * 90:
		await process_frame; t += 1
		if s.durum == s.D.SON: print("LEVY bitti, sure ", t / 60, " s, can ", s.ui.can); await sn(2.0); await cek("d_son"); break
		if s.durum == s.D.SALDIRI and t % 45 == 0: await cek("c_levy_%04d" % t)
		if t % 20 == 0 and s.durum != s.D.SALDIRI: await tus(KEY_Z)
	quit()
