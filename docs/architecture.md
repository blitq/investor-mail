# Budowa i aktualizacje

## Pliki

| Plik | Rola |
| --- | --- |
| [data/companies.tsv](../data/companies.tsv) | Katalog S&P 500. |
| [data/russell2000.tsv](../data/russell2000.tsv) | Katalog Russell 2000. |
| [web/index.template.html](../web/index.template.html) | Interfejs, wybór spółek, treść wiadomości i eksport partii. |
| [web/build.py](../web/build.py) | Wstawia katalog do samodzielnego pliku HTML. Opcja `--headers` oblicza skróty CSP i zapisuje nagłówki Cloudflare Pages. |
| [web/MailImporter.applescript](../web/MailImporter.applescript) | Odczytuje partię JSON i tworzy szkice w Apple Mail po potwierdzeniu. |
| [web/package-macos.sh](../web/package-macos.sh) | Kompiluje importer i pakuje go do ZIP-a na macOS. |
| [InvestorMail.applescript](../InvestorMail.applescript) | Oryginalna aplikacja macOS z własnym wyborem spółek. |

## Budowanie

Wymagany jest Python 3. Do tworzenia importera potrzebny jest macOS z `osacompile`.

```bash
mkdir -p dist
python3 web/build.py dist/index.html --headers
./web/package-macos.sh "$PWD/dist/Investor-Mail-Importer-macOS.zip"
```

Przy ponownym pakowaniu importera podaj nową ścieżkę ZIP lub użyj osobnego katalogu kompilacji. Skrypt zachowuje istniejące archiwa.

## Dane katalogu

TSV jest w UTF-8. Układ kolumn jest następujący.

| Kolumna | Zawartość |
| --- | --- |
| 1 | Ticker lub tickery oddzielone ukośnikiem dla klas akcji reprezentujących jedną spółkę. |
| 2 | Nazwa spółki. |
| 3 | Jeden adres e-mail. Znak `-` oznacza brak adresu i wymaga ręcznego uzupełnienia w przeglądarce przed dodaniem do partii. |
| 4 | Strona spółki lub instrukcja dla akcjonariuszy. Jeśli brakuje e-maila, użyj bezpośredniego linku do oficjalnego formularza IR lub strony inwestorskiej spółki. Link do wyszukiwania w Google umożliwia dalsze szukanie kontaktu. |
| 5 | Źródło adresu e-mail. Przy braku e-maila wpisz `ir-page`, jeśli kolumna 4 prowadzi do strony inwestorskiej, albo `-` przy formularzu lub wyszukiwarce. |

Przy aktualizacji użyj oficjalnej strony IR, opublikowanego raportu lub komunikatu. Zachowaj źródło adresu. Jeżeli spółka posiada kilka tickerów, zachowaj jeden wpis dla emitenta. Po zmianie przebuduj stronę i sprawdź wyszukiwanie oraz odbiorcę w podglądzie wiadomości.

### Russell 2000

Stan na 31 grudnia 2026 r. jest przybliżeniem na podstawie portfeli ETF. Przy odtwarzaniu listy połącz pozycje Equity z plików iShares IWM, IWO i IWN z tego samego dnia. Ujednolić zapis klas akcji można przez zamianę spacji na kropkę. Pomiń tickery z IWB (Russell 1000, w tym TEM), warranty (ENVXW) i pozycje spoza [wykazu Nasdaq Trader](https://www.nasdaqtrader.com/dynamic/SymDir/nasdaqtraded.txt). W tej wersji IWO i IWN uzupełniają IWM o GWRS i OPAL. Nazwy pochodzą z pola Security Name po usunięciu opisów instrumentów. Połącz klasy akcji tego samego emitenta i zachowaj zweryfikowane kontakty. Sprawdź różnice między funduszami oraz zmiany tickerów przed podmianą pliku.

Budowanie strony dopisuje nazwę indeksu na podstawie pliku i sprawdza unikalność tickerów. Skrypt macOS łączy oba pliki w jeden zasób. Każdy TSV musi kończyć się znakiem nowej linii. Oryginalna aplikacja macOS dla brakujących kontaktów oferuje skopiowanie treści i otwarcie oficjalnego formularza IR, strony IR albo wyszukiwarki, zgodnie z linkiem w katalogu.

## Wdrożenie

Push do `main` uruchamia [workflow GitHub Actions](../.github/workflows/deploy-pages.yml). Runner macOS buduje stronę i importer Apple Mail, po czym Wrangler wgrywa katalog `dist` do istniejącego projektu Cloudflare Pages `autoinvestormail` za pomocą Direct Upload. Domena pozostaje przypięta do tego projektu. Workflow można też uruchomić ręcznie z gałęzi `main`.

GitHub Actions używa środowiska `cloudflare-pages`, dostępnego wyłącznie z `main`. Środowisko wymaga sekretów `CLOUDFLARE_API_TOKEN` i `CLOUDFLARE_ACCOUNT_ID`. Token ma uprawnienie **Cloudflare Pages: Edit** ograniczone do konta projektu. Cloudflare przyznaje je na poziomie konta, a workflow kieruje wdrożenie do projektu `autoinvestormail`. Token używany obecnie do wdrożeń wygasa 31 grudnia 2027 r. Przed wygaśnięciem zapisz nowy token w tym samym sekrecie i sprawdź ręczne uruchomienie workflow.

Po publikacji workflow porównuje `revision.txt`, stronę i plik importera z artefaktami kompilacji oraz sprawdza CSP na [adresie Pages](https://autoinvestormail.pages.dev/). Następnie osobny job na runnerze Linux pobiera [`revision.txt`](https://autoinvestormail.dawidblitek.pl/revision.txt) i stronę główną bezpośrednio z domeny publicznej. Porównuje SHA commita oraz skrót treści HTML do znacznika `</body>`. Zgodność publicznego SHA jest obowiązkowa. Jeśli Cloudflare zwróci wyzwanie dla strony głównej po potwierdzeniu SHA, job zgłosi ostrzeżenie o braku porównania publicznego HTML. Porównanie HTML na adresie Pages nadal jest obowiązkowe. W pozostałych przypadkach nieudana weryfikacja po ponowieniach kończy job błędem. Dla błędów HTTP log zawiera kod odpowiedzi i identyfikator Cloudflare Ray, jeśli jest dostępny. Status kolejnych wdrożeń można sprawdzić w [GitHub Actions](https://github.com/blitq/investor-mail/actions/workflows/deploy-pages.yml).
