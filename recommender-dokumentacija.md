# Trackster sistem preporuke

Trackster preporučuje filmove i serije na dva mjesta u mobilnoj aplikaciji:

| Gdje | Šta prikazuje | Metoda | API |
|---|---|---|---|
| Početni ekran, **Za tebe** | Naslovi odabrani za prijavljenog korisnika, svaki sa razlogom | Kolaborativno filtriranje (user-based), uz rezervne preporuke po žanru i popularnosti | `GET /Media/ForYou?count=10` |
| Ekran naslova, **Slični naslovi** | Naslovi slični onom koji se gleda | Content-based (zajednički žanrovi i tagovi) | `GET /Media/Recommendations/{id}?count=10` |

Oba vraćaju samo naslove koji su vidljivi u aplikaciji (ne `Hidden` ili `Draft`). Kod je u `Trackster/Trackster.Services/RecommendationService.cs` (Za tebe) i u `MediaService.GetRecommendations` u `Trackster/Trackster.Services/MediaService.cs` (Slični naslovi).

## 1. Za tebe (kolaborativno filtriranje/collaborative filtering)

### Podaci iz kojih uči

Korisnik ne mora ništa posebno ocjenjivati. Sistem čita ono što korisnici već rade u aplikaciji i svaki par korisnik–naslov pretvara u jednu ocjenu od 0 do 1:

| Šta je korisnik uradio | Ocjena |
|---|---|
| Napisao recenziju sa ocjenom (1–10) | ocjena / 10 |
| Dodao naslov u omiljene | 1.0 |
| Završio gledanje (lista za gledanje ili statistika gledanja) | 0.75 + do 0.15 za vrijeme gledanja |
| Trenutno gleda | 0.65 |
| Samo planira gledati | 0.55 |

Važi najjači signal: ocjena ima prednost nad omiljenim, a omiljeno nad gledanjem. Vrijeme gledanja dodaje mali bonus na logaritamskoj skali (oko +0.05 za film od 2 sata, +0.10 za 10 sati, najviše +0.15). Naslov sa ocjenom 0.6 ili više smatra se **svidjelim**.

Koriste se i korisnikovi **omiljeni žanrovi** (Profil → Omiljeni žanrovi), za pojačavanje i dopunu liste.

### Koraci

1. **Učitavanje podataka.** Za svakog korisnika se pravi gornja tabela ocjena iz recenzija, omiljenih, obje liste za gledanje i statistike gledanja. Svaki zapis pamti i kada je korisnik posljednji put nešto uradio sa tim naslovom.
2. **Pronalaženje sličnih korisnika.** Prijavljeni korisnik se poredi sa svim ostalima pomoću **kosinusne sličnosti** nad centriranim ocjenama (ocjena − 0.5). Centriranje znači da se računa kao slaganje i kada se obojici naslov svidio i kada se obojici nije svidio, a kao neslaganje kada se jednom svidio, a drugom nije. Ocjene prijavljenog korisnika se ponderišu po **svježini**: današnja aktivnost se računa u potpunosti, a starija postepeno pada prema pola težine (`0.5 + 0.5·e^(−dani/180)`). Tako novija aktivnost više govori o korisnikovom trenutnom ukusu. Zadržavaju se samo korisnici sa pozitivnom sličnošću, najviše 30 najsličnijih.
3. **Prikupljanje kandidata.** Svaki naslov koji se svidio tim sličnim korisnicima, a sa kojim prijavljeni korisnik još nije imao nikakvu aktivnost, postaje kandidat.
4. **Rangiranje.** Svaki kandidat dobija `Σ sličnost × njihova ocjena` po sličnim korisnicima kojima se svidio. Naslovi u nekom od korisnikovih omiljenih žanrova dobijaju 25% više. Kod jednakih vrijednosti prednost ima naslov sa višom ocjenom. Predviđena ocjena uz preporuku je prosjek ocjena tih korisnika, ponderisan sličnošću.
5. **Objašnjenje.** Za svaku preporuku sistem traži korisnikov vlastiti naslov koji mu se svidio, a koji se najviše svidio istim sličnim korisnicima (uz prednost novijim). Taj naslov postaje razlog: "Jer si ocijenio/la *Inception* sa 9/10", "Jer si gledao/la …", "Jer je … među tvojim omiljenim" ili "Jer ti je … na listi za gledanje". Ako takvog naslova nema, razlog je "Svidjelo se korisnicima sličnog ukusa: N".
6. **Dopuna liste.** Ako od sličnih korisnika nema dovoljno preporuka (na primjer kod novog korisnika ili korisnika neobičnog ukusa):
   - **Najgledaniji žanr:** žanr naslova koji su se korisniku najviše svidjeli (ponderisano ocjenom i svježinom), uz omiljene žanrove. Dodaju se najpopularniji naslovi u tom žanru, sa razlogom "Jer najviše gledaš žanr *Drama*" ili "Jer voliš žanr *Drama*".
   - **Popularno:** ostatak čine naslovi koji su se svidjeli najvećem broju korisnika, prvo oni iz omiljenih žanrova. Prikazuju "Jer voliš žanr *žanr*" ili "Popularno među korisnicima Trackstera".

Naslovi koje je korisnik već ocijenio, dodao u omiljene, gledao ili stavio na listu za gledanje nikad se ne preporučuju. I potpuno novi korisnik bez ikakve aktivnosti dobija listu, iz svojih omiljenih žanrova i iz onoga što je popularno.

### Primjer

Korisnik A je ocijenio *Inception* sa 9/10 i *Interstellar* sa 10/10. Korisnik B je oba također visoko ocijenio i uz to dodao *Oppenheimer* u omiljene. Korisniku C se svidio *Barbie*, ali ništa od onoga što se svidjelo korisniku A. A i B imaju visoku sličnost, a A i C nikakvu. Zato lista "Za tebe" korisnika A počinje sa *Oppenheimer*, uz razlog "Jer si ocijenio/la Interstellar sa 10/10".

## 2. Slični naslovi (content-based)

Na stranici naslova slični naslovi se rangiraju po onome što dijele sa njim:

- **sličnost** = zajednički žanrovi + 2 × zajednički tagovi. Tagovi ("heist", "time travel") su precizniji od žanrova, pa se računaju dvostruko.
- Kod jednake sličnosti odlučuje **popularnost** (omiljeni + unosi na listama za gledanje + odobrene recenzije), a zatim ocjena.

Naslovi koji nemaju ništa zajedničko se izostavljaju. Svaka kartica kao razlog prikazuje zajedničke žanrove i tagove.

## 3. Kako se prikazuje u aplikaciji

- **Za tebe** je horizontalna lista na početnom ekranu mobilne aplikacije. Svaka kartica prikazuje poster, naslov i razlog. Razlozi se šalju kao kodovi (`because_rated`, `similar_users`, `top_genre`, …), zajedno sa naslovom, ocjenom ili žanrom na koji se odnose. Aplikacija rečenicu piše na odabranom jeziku (engleski ili bosanski).
- **Slični naslovi** su na dnu ekrana naslova, sa zajedničkim žanrovima i tagovima ispod svakog postera.

Ocjenjivanje, dodavanje u omiljene, gledanje ili dodavanje naslova na listu za gledanje mijenja sljedeću listu "Za tebe". Nema faze treniranja, jer se lista pri svakom zahtjevu računa iz trenutnih podataka.
