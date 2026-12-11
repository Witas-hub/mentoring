# BKS Warta Międzychód – treningi indywidualne boksu olimpijskiego

Jednostronicowa strona trenera Dawida Wittchena: zajęcia indywidualne z boksu olimpijskiego w Międzychodzie.

Strona to zwykły HTML + CSS + odrobina JavaScriptu – bez instalowania czegokolwiek.
Żeby ją obejrzeć, otwórz `index.html` w przeglądarce.

## Pliki

| Plik | Co to jest |
|---|---|
| `index.html` | treść strony: baner, O mnie, Oferta, Przebieg treningu, Cennik, FAQ, Kontakt |
| `style.css` | wygląd (czerń + czerwień, czcionki Bebas Neue i Inter); wersja na telefon w jednym bloku na końcu |
| `script.js` | menu na telefonie, animacja pojawiania się sekcji, rok w stopce |
| `img/logo-white.png` | logo klubu, białe – używane na stronie |
| `img/logo-black.png` | logo klubu, czarne – do druku i grafik |
| `img/favicon.png` | ikonka w karcie przeglądarki (64×64) |
| `img/trener.jpg` | zdjęcie trenera w sekcji O mnie |
| `narzedzia/logo.ps1` | skrypt, który z oryginalnego logo zrobił wersje z wyrównanym napisem |

## Do uzupełnienia – dane przykładowe

Te informacje są **wymyślone** i trzeba je podmienić na prawdziwe w `index.html`:

- historia w sekcji O mnie (ponad 60 walk, medal mistrzostw okręgu, uprawnienia),
- „150+ podopiecznych” w banerze,
- ceny w cenniku (60 / 110 / 400 / 720 zł, trening w parze 150 zł),
- telefon `+48 600 100 200`, e-mail `kontakt@bkswarta.pl`, adres `ul. Sportowa 1`, godziny treningów,
- link do Facebooka (teraz prowadzi na ogólną stronę facebook.com).

Prawdziwe już są: imię i nazwisko, 17 lat stażu, zdjęcie, logo, Instagram `@witas_92`.

## Logo – jak odtworzyć

Oryginalne logo jest w historii repozytorium (pierwszy commit, `img/logo-oryginal.jpg`).
Skrypt przenosi oryginalne litery napisu „BKS WARTA / MIĘDZYCHÓD” na równy, symetryczny łuk,
powiększa je o 12% i odsuwa od grafiki o 30 px. W PowerShellu:

```powershell
git checkout b16cde0 -- img/logo-oryginal.jpg     # wyciąga oryginał z historii
.\narzedzia\logo.ps1 -src img\logo-oryginal.jpg -outDir img
git rm --cached img/logo-oryginal.jpg              # oryginał nie wraca do repozytorium
```

Skrypt nadpisuje `img/logo-white.png` i `img/logo-black.png`.

Parametry: `-scale` (wielkość napisu, domyślnie 1.12), `-margin` (odstęp od grafiki w px, domyślnie 30).
