# Investor Mail

Strona do przygotowywania w domyślnej poczcie próśb o papierowe raporty spółek z S&P 500. Każda wiadomość jest po angielsku i obejmuje najnowszy Form 10-K, trzy ostatnie Form 10-Q i najnowszy Proxy Statement (DEF 14A).

## Uruchomienie

Pobierz plik `Investor-Mail-SP500.html` z [najnowszego wydania na GitHubie](https://github.com/blitq/investor-mail/releases/latest) i otwórz go w przeglądarce. Strona działa także offline. Aby zbudować ją ze źródeł, uruchom `python3 web/build.py Investor-Mail-SP500.html`.

Wyszukaj spółkę po nazwie lub tickerze. Podaj adres pocztowy potrzebny do wysyłki raportów i kliknij „Otwórz w poczcie”. Jeśli Apple Mail jest domyślną aplikacją pocztową, otworzy gotową wiadomość. Możesz też skopiować jej treść. Dane adresowe pozostają w przeglądarce i trafiają do wiadomości dopiero przy otwarciu programu pocztowego. Zaznaczenie opcji zapamiętania zapisuje adres lokalnie w przeglądarce.

Kod wcześniejszej aplikacji macOS korzysta z tego samego katalogu i można go zbudować poleceniem `./build.sh`.

## Katalog

Katalog zawiera 500 spółek i 503 tickery. Skład pochodzi z [listy składników S&P 500](https://en.wikipedia.org/wiki/List_of_S%26P_500_companies) i został porównany z [publicznym wykazem portfela SPY](https://www.ssga.com/us/en/institutional/etfs/state-street-spdr-sp-500-etf-trust-spy) z 30 grudnia 2026 r.

Każda z 500 spółek ma w katalogu adres działu IR lub kontaktu wskazanego dla inwestorów. AT&T publikuje obecny adres na stronie kontaktowej IR dla inwestorów instytucjonalnych. Adres e-mail Berkshire Hathaway pochodzi z 2020 r. i jego aktualność jest niepotwierdzona. [Proxy Berkshire z 2026 r.](https://www.berkshirehathaway.com/meet01/2026proxystatement.pdf#page=17) wskazuje adres pocztowy, pod którym uprawnieni akcjonariusze mogą zamówić 10-K. Katalog zawiera źródło każdego adresu. Dostępność raportów drukowanych i warunki wysyłki zależą od spółki. Dostarczalność adresów nie była testowana przez wysyłkę.

Każdy wiersz w [katalogu TSV](data/companies.tsv) zawiera tickery oddzielone ukośnikiem, nazwę spółki, e-mail IR lub `-`, adres strony oraz źródło adresu e-mail lub kontaktu. Zmiany w katalogu wchodzą do aplikacji przy następnym uruchomieniu `./build.sh` z nową ścieżką wyjściową.
