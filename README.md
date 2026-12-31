# Investor Mail

Strona do przygotowywania w domyślnej poczcie próśb o papierowe raporty spółek z S&P 500. Każda wiadomość jest po angielsku i obejmuje najnowszy Form 10-K, trzy ostatnie Form 10-Q i najnowszy Proxy Statement (DEF 14A).

## Uruchomienie

Pobierz paczkę `Investor-Mail-self-host.zip` z [najnowszego wydania na GitHubie](https://github.com/blitq/investor-mail/releases/latest). Rozpakuj ją i otwórz `index.html` lub wgraj pliki na własny hosting statyczny. Szczegóły są w [instrukcji hostingu i importu](web/hosting.md).

Zaznacz kilka spółek, dodaj je do partii i uzupełnij adres pocztowy. Pobierz plik JSON i otwórz go w dołączonym importerze na Macu. Importer tworzy osobny szkic w Apple Mail dla każdej spółki. Pojedynczą wiadomość możesz nadal otworzyć z przeglądarki bez importera.

Aby zbudować stronę ze źródeł, uruchom `python3 web/build.py index.html`. Importer wymaga macOS i można go zbudować poleceniem `./web/package-macos.sh "$PWD/Investor-Mail-Importer-macOS.zip"`.

## Katalog

Katalog zawiera 500 spółek i 503 tickery. Skład pochodzi z [listy składników S&P 500](https://en.wikipedia.org/wiki/List_of_S%26P_500_companies) i został porównany z [publicznym wykazem portfela SPY](https://www.ssga.com/us/en/institutional/etfs/state-street-spdr-sp-500-etf-trust-spy) z 30 grudnia 2026 r.

Każda z 500 spółek ma w katalogu adres działu IR lub kontaktu wskazanego dla inwestorów. AT&T publikuje obecny adres na stronie kontaktowej IR dla inwestorów instytucjonalnych. Adres e-mail Berkshire Hathaway pochodzi z 2020 r. i jego aktualność jest niepotwierdzona. [Proxy Berkshire z 2026 r.](https://www.berkshirehathaway.com/meet01/2026proxystatement.pdf#page=17) wskazuje adres pocztowy, pod którym uprawnieni akcjonariusze mogą zamówić 10-K. Katalog zawiera źródło każdego adresu. Dostępność raportów drukowanych i warunki wysyłki zależą od spółki. Dostarczalność adresów nie była testowana przez wysyłkę.

Każdy wiersz w [katalogu TSV](data/companies.tsv) zawiera tickery oddzielone ukośnikiem, nazwę spółki, e-mail IR lub `-`, adres strony oraz źródło adresu e-mail lub kontaktu. Zmiany w katalogu wchodzą do aplikacji przy następnym uruchomieniu `./build.sh` z nową ścieżką wyjściową.
