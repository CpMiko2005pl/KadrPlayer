<p align="center">
  <img src="build/icon.png" width="92" height="92" alt="Logo Kadr Player">
</p>

<h1 align="center">Kadr Player</h1>

<p align="center">
  <b>Odtwarzacz filmów na Windows 10/11, macOS i Debiana</b><br>
  Otwórz film, dopasuj brzmienie dialogów i wygeneruj napisy z jego ścieżki dźwiękowej.<br>
  <i>A video player for Windows, macOS and Debian with FFmpeg playback, audio controls and subtitles.</i>
</p>

<p align="center">
  <a href="https://github.com/CpMiko2005pl/KadrPlayer/releases/latest"><img alt="Pobierz instalator na Windows x64" src="https://img.shields.io/badge/Pobierz_na_Windows-x64-D94F38?style=for-the-badge"></a>
  <a href="#instalacja-na-debianie"><img alt="Pobierz pakiet na Debiana amd64" src="https://img.shields.io/badge/Debian-.deb_amd64-A81D33?style=for-the-badge"></a>
  <a href="#instalacja-na-macu"><img alt="Pobierz na Maca" src="https://img.shields.io/badge/Pobierz_na_Maca-Apple_Silicon_%7C_Intel-555555?style=for-the-badge&amp;logo=apple"></a>
  <a href="https://github.com/CpMiko2005pl/KadrPlayer/releases"><img alt="Najnowsze wydanie na GitHubie" src="https://img.shields.io/github/v/release/CpMiko2005pl/KadrPlayer?style=for-the-badge&amp;label=Wydanie&amp;color=363449"></a>
</p>

<p align="center"><img src="docs/screenshots/odtwarzacz.png" width="960" alt="Film z górskim krajobrazem w Kadr Playerze. Pod kadrem są oś czasu, głośność, wybór napisów i ustawienia jakości."></p>

## Instalacja na Windows

1. Przejdź do [najnowszego wydania](https://github.com/CpMiko2005pl/KadrPlayer/releases/latest) i pobierz plik `Kadr-Player-Setup-…exe` z sekcji **Assets**.
2. Uruchom instalator. Przy pierwszym otwarciu aplikacja poprosi o kod licencyjny.

## Instalacja na Debianie

Pobierz [Kadr Player 1.4.5 dla Debiana 12 amd64 (.deb)](https://github.com/CpMiko2005pl/KadrPlayer/releases/download/v1.4.5/kadr-player_1.4.5_amd64.deb). W katalogu z pobranym plikiem uruchom:

```bash
sudo apt install ./kadr-player_1.4.5_amd64.deb
```

APT doinstaluje FFmpeg i biblioteki okienkowe. Wybierz **Kadr** z menu aplikacji lub wpisz `kadr-player` w terminalu. Przy pierwszym uruchomieniu podaj kod licencyjny. Aby zaktualizować aplikację, zainstaluj nowszy plik `.deb` z [wydań projektu](https://github.com/CpMiko2005pl/KadrPlayer/releases).

Lokalne generowanie napisów wymaga FFmpeg z filtrem `whisper`. Sprawdzisz jego dostępność poleceniem `ffmpeg -hide_banner -filters | grep -w whisper`. Standardowy FFmpeg z Debiana 12 pozwala odtwarzać filmy i korzystać z plików napisów. Transkrypcja przez Groq jest dostępna z własnym kluczem API.

## Instalacja na Macu

Z sekcji **Assets** [najnowszego wydania](https://github.com/CpMiko2005pl/KadrPlayer/releases/latest) pobierz `Kadr-Player-…-mac-arm64.dmg` na Maca z procesorem Apple (M1 i nowsze) albo `Kadr-Player-…-mac-x64.dmg` na Maca z procesorem Intel. Wymagany jest macOS 11 lub nowszy. Otwórz plik `.dmg` i przeciągnij **Kadr** do folderu **Aplikacje**. FFmpeg jest już w środku.

Kadr nie ma podpisu dewelopera Apple, dlatego przy pierwszym uruchomieniu macOS go zablokuje. Wtedy:

1. Spróbuj otworzyć Kadr i zamknij okno z ostrzeżeniem.
2. Otwórz **Ustawienia systemowe → Prywatność i ochrona**, przewiń w dół i kliknij **Otwórz mimo to** przy komunikacie o Kadr. Potwierdź hasłem.

Ten sam efekt daje polecenie `xattr -dr com.apple.quarantine /Applications/Kadr.app` w Terminalu. Nowsze wersje instaluje się tak samo, przez pobranie nowego pliku `.dmg`. Generowanie napisów działa przez Groq z własnym kluczem API, a pliki napisów otwierasz jak w innych wersjach.

## Pierwszy seans

Przeciągnij film lub cały folder do okna. Możesz też nacisnąć **Ctrl+O** i wskazać plik. **Spacja** zatrzymuje i wznawia odtwarzanie, a **F** przełącza pełny ekran.

## Obraz i dźwięk

| Podczas oglądania | Co możesz zrobić |
| --- | --- |
| Ciche dialogi, głośne efekty | W **Dźwięk** włącz **Wyraźne dialogi** lub **Wyrównywanie głośności (tryb nocny)**. Barwę dopasujesz dziesięciopasmowym korektorem. |
| Film o niskiej rozdzielczości | Wybierz skalowanie Lanczos lub Spline36 w rendererze WebGL2 i dobierz wyostrzenie RCAS. Do odtwarzania HDR masz też renderer natywny. |
| Dźwięk wyprzedza obraz | Dopasuj opóźnienie ścieżki audio w milisekundach. W tym samym panelu wybierzesz urządzenie wyjściowe i preferowane języki ścieżek. |
| Kilka filmów w folderze | Otwórz folder przez **Ctrl+Shift+O**, ułóż kolejkę i zapisz listę jako M3U. **Ctrl+M** przełącza odtwarzacz w tryb mini. |

## Napisy z pliku lub z nagrania

Naciśnij **V**, aby otworzyć panel napisów. Możesz wybrać ścieżkę filmu, wczytać własny plik SRT, VTT lub ASS albo wygenerować napisy z dialogów.

- **Lokalnie · Whisper** pobiera model przy pierwszym użyciu (około 148 MB). Rozpoznawanie mowy odbywa się na komputerze.
- **W chmurze · Groq** wymaga własnego klucza API. Po zatwierdzeniu wybrany fragment dźwięku jest wysyłany do usługi. [Klucze Groq](https://console.groq.com/keys) · [Limity usługi](https://console.groq.com/docs/rate-limits)
- Możesz przetworzyć minutę, pięć minut albo cały film, wybrać język tłumaczenia i zapisać rezultat przez **Zapisz SRT…**.

<table>
  <tr>
    <td width="50%" align="center"><a href="docs/screenshots/dzwiek.png"><img src="docs/screenshots/dzwiek.png" alt="Panel Dźwięk z trybem nocnym, wzmocnieniem dialogów i regulacją opóźnienia"></a><br><b>Ustawienia dźwięku</b></td>
    <td width="50%" align="center"><a href="docs/screenshots/napisy.png"><img src="docs/screenshots/napisy.png" alt="Panel napisów z wyborem ścieżki, pliku i lokalnego rozpoznawania mowy"></a><br><b>Ścieżki i generowanie napisów</b></td>
  </tr>
</table>

## Katalog filmów i seriali

Na ekranie startowym wybierz **Katalog Kadr** lub naciśnij **Ctrl+K**. Wyszukaj tytuł, zawęź wyniki do gatunku albo wybierz sezon i odcinek. Podczas oglądania porusz myszą, żeby odsłonić sterowanie. Strzałka powrotu otworzy ostatnią listę wyników lub odcinków.

<details>
<summary><b>Jak Kadr dobiera sposób odtwarzania pliku?</b></summary>

`ffprobe` rozpoznaje kontener i ścieżki. Jeśli Chromium obsługuje nagranie, Kadr otwiera je bezpośrednio. W pozostałych przypadkach próbuje przepakować strumień do fragmentowanego MP4 lub używa FFmpeg do konwersji w locie. W zależności od sprzętu kodowanie H.264 może korzystać z NVENC, Quick Sync, AMF albo x264.

Przepakowanie pozwala zachować obsługiwany strumień wideo bez ponownego kodowania. Przy konwersji odtwarzacz może usunąć przeplot, mapować HDR do SDR i wypalać napisy. Ścieżka WebGL2 obsługuje także skalowanie Mitchell i Catmull-Rom, redukcję pasm oraz dithering.

FFmpeg przekazuje dane do MediaSource. Flagi `-copyts` i `frag_discont+negative_cts_offsets` zachowują znaczniki czasu potrzebne przy przewijaniu. Po błędzie procesu GPU aplikacja zapamiętuje problematyczny kodek w `badCodecs`. Jeśli konwersja nie nadąża za odtwarzaniem, może obniżyć rozdzielczość.

</details>

## Uruchomienie ze źródeł

Na Windows zainstaluj Node.js 22 z npm. Umieść `ffmpeg.exe` i `ffprobe.exe` w jednym katalogu dostępnym przez `PATH` albo wskaż ten katalog zmienną `KADR_FFMPEG_DIR`.

```powershell
npm ci
npm run ffmpeg
npm start
```

Instalator x64 zbudujesz poleceniem `npm run installer`. Ikony i grafiki instalatora odtworzysz przez `npm run icon` i `npm run installer-art`. [Wydania i aktualizacje](WYDANIA.md) · [Warunki licencji](build/license.txt)

Na Linuksie x86_64 użyj Node.js 22 i poleceń `ONNXRUNTIME_NODE_INSTALL_CUDA=skip npm ci` oraz `npm run deb`. Pakiet znajdziesz w `dist/`. Na Macu uruchom `bash scripts/fetch-ffmpeg-mac.sh arm64` (lub `x64`) i `npm run mac -- --arm64` (lub `--x64`).

Do testów interfejsu ustaw `KADR_DEBUG=1` i wskaż plik JavaScript przez `KADR_TEST_SCRIPT`. Skrypt dostaje obiekty `app` i `K`. Funkcja `window.kadr.test.shot` zapisuje zrzut okna, a `KADR_USER_DATA` pozwala wybrać osobny katalog profilu testowego.

## Sponsorzy projektu

<table>
  <tr>
    <td align="center" width="320"><a href="https://prozlecenie.pl/"><img src="build/sponsors/prozlecenie.png" width="48" alt=""><br><b>ProZlecenie.pl</b></a><br>Zlecenia budowlane i lokalni fachowcy</td>
    <td align="center" width="320"><a href="https://cyberscope.pl/"><img src="build/sponsors/cyberscope-192.png" width="48" alt=""><br><b>CyberScope.pl</b></a><br>Aktualności i poradniki o cyberbezpieczeństwie</td>
  </tr>
</table>
