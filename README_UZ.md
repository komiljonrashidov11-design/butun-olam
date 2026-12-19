# PITNAK TAXI UZBEKISTAN

Bu Godot 4 uchun boshlang‘ich o‘yin loyihasi. Hozircha unda:
- Damas 2 uchun soddalashtirilgan 3D GLB model;
- sinov maydoni va yo‘l;
- oddiy avtomobil harakat skripti;
- klaviatura boshqaruvi mavjud.

## Ochish
1. Godot 4.3 yoki undan yangi versiyasini o‘rnating.
2. Godot Project Manager → Import tugmasini bosing.
3. Shu papkadagi `project.godot` faylini tanlang.
4. Loyihani ishga tushiring.

## Boshqaruv
- W / yuqori strelka: gaz
- S / pastki strelka: tormoz-orqaga
- A / chap strelka: chapga burilish
- D / o‘ng strelka: o‘ngga burilish
- Space: qo‘l tormozi
- Telefon: ekrandagi 4 ta tugma (chap, o‘ng, tormoz, gaz). Kompyuterda sichqoncha bilan ham bosib sinash mumkin (`mobile_controls.gd` → `always_visible`).

## Muhim
Bu hali to‘liq tayyor o‘yin emas, balki davom ettirish uchun starter loyiha. Damas modeli prototip bo‘lib, haqiqiy avtomobilning aniq CAD nusxasi emas. Pitnakning haqiqiy ko‘chalari, bino geometriyasi, mobil sensorli boshqaruv, missiyalar, tovushlar va Android eksporti keyingi bosqichlarda qo‘shiladi.

## Claude Code uchun topshiriq
`CLAUDE_TASK.md` faylini o‘qing va shu loyiha ichida vazifalarni bosqichma-bosqich bajaring.

## v2: o'ynaladigan sinov shahri
Kodda quriladigan kichik shahar (ko'chalar, binolar, daraxtlar), tezlik va pul ko'rsatkichi, "yo'lovchini oling -> manzilga olib boring" vazifasi. Bu Pitnakning haqiqiy xaritasi emas.

## v3: realistik yangilanish
G'ildiraklar aylanadi va buriladi, kuzov egiladi, dvigatel tovushi (4 uzatma), yo'lakli kvartallar (bordyur), zebra, ko'cha chiroqlari, yo'ldagi 10 ta boshqa mashina (o'ng tomonlama harakat, chorrahada yo'l berish), tuman va kinematografik yorug'lik.

## v4: bosh menyu
Bosh menyu (`scenes/menu.tscn`): BOSHLASH, SOZLAMALAR, TIL, CHIQISH. Til (O'zbek/Русский/English) va sozlamalar `user://settings.cfg` ga saqlanadi (`scripts/settings.gd` — autoload). O'yin ichida pauza tugmasi va bosh menyuga qaytish bor.
