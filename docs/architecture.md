# Budowa i aktualizacje

## Pliki

| Plik | Rola |
| --- | --- |
| [data/companies.tsv](../data/companies.tsv) | Wspólny katalog spółek i źródeł kontaktów. |
| [web/index.template.html](../web/index.template.html) | Interfejs, wybór spółek, treść wiadomości i eksport partii. |
| [web/gmail.js](../web/gmail.js) | OAuth Google w przeglądarce, kodowanie MIME i zapis partii do Gmail API. |
| [web/build.py](../web/build.py) | Wstawia katalog i kod Gmail do samodzielnego pliku HTML. |
| [web/MailImporter.applescript](../web/MailImporter.applescript) | Odczytuje partię JSON i tworzy szkice w Apple Mail po potwierdzeniu. |
| [web/package-macos.sh](../web/package-macos.sh) | Kompiluje importer i pakuje go do ZIP-a na macOS. |
| [InvestorMail.applescript](../InvestorMail.applescript) | Oryginalna aplikacja macOS z własnym wyborem spółek. |

## Budowanie

Wymagany jest Python 3. Do tworzenia importera potrzebny jest macOS z `osacompile`. Testy Gmaila wymagają Node.js 20 lub nowszego.

```bash
mkdir -p dist
python3 web/build.py dist/index.html
cp web/_headers dist/_headers
./web/package-macos.sh "$PWD/dist/Investor-Mail-Importer-macOS.zip"
node --test tests/gmail.test.cjs
```

Przy ponownym pakowaniu importera podaj nową ścieżkę ZIP lub użyj osobnego katalogu kompilacji. Skrypt zachowuje istniejące archiwa.

## Dane katalogu

TSV jest w UTF-8. Układ kolumn jest następujący.

| Kolumna | Zawartość |
| --- | --- |
| 1 | Ticker lub tickery oddzielone ukośnikiem dla klas akcji reprezentujących jedną spółkę. |
| 2 | Nazwa spółki. |
| 3 | Jeden adres e-mail. Znak `-` oznacza brak adresu i wymaga wyłączenia wyboru do partii. |
| 4 | Strona spółki lub instrukcja dla akcjonariuszy. |
| 5 | Źródło adresu e-mail lub kontaktu. |

Przy aktualizacji użyj oficjalnej strony IR, opublikowanego raportu lub komunikatu. Zachowaj źródło adresu. Jeżeli spółka posiada kilka tickerów, zachowaj jeden wpis dla emitenta. Po zmianie przebuduj stronę i sprawdź wyszukiwanie oraz odbiorcę w podglądzie wiadomości.

## Wdrożenie

Katalog `dist` zawiera gotowe pliki statyczne. W Cloudflare Pages utwórz wdrożenie produkcyjne projektu `autoinvestormail` za pomocą **Direct Upload**. Prześlij zawartość katalogu `dist` z plikiem `index.html` w katalogu głównym. Zwykły push do GitHuba nie aktualizuje projektu Pages.

Po publikacji sprawdź przez HTTPS stronę główną i plik importera. Sprawdź, czy wyszukiwanie zachowuje poprzednio wybrane spółki i czy eksport JSON zawiera osobny wpis dla każdego emitenta. Wersja z Gmail API powinna zwracać nagłówek COOP i używać klienta dopuszczającego jej origin. Testy automatyczne zastępują odpowiedzi Gmaila atrapami. Test na rzeczywistym koncie należy uruchamiać świadomie, ponieważ zapisuje szkice na tym koncie.
