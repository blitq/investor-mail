# Investor Mail

Aplikacja macOS do przygotowywania w Apple Mail próśb o papierowe raporty spółek z S&P 500. Każda wiadomość jest po angielsku i obejmuje najnowszy Form 10-K, trzy ostatnie Form 10-Q i najnowszy Proxy Statement (DEF 14A).

## Uruchomienie

Pobierz plik ZIP z [najnowszego wydania na GitHubie](https://github.com/blitq/investor-mail/releases/latest), rozpakuj go i otwórz aplikację. Możesz również zbudować ją ze źródeł poleceniem `./build.sh`. Przy pierwszym tworzeniu szkicu macOS może poprosić o dostęp do sterowania aplikacją Mail. Apple Mail wymaga skonfigurowanego konta.

Wpisz nazwę spółki lub ticker. Kilka tickerów oddziel przecinkami, np. `MCO, SPGI, GOOG`. Możesz też wyświetlić cały indeks, zostawiając pole puste. Wybierz kilka pozycji za pomocą ⌘ + klik.

Podaj adres pocztowy. Opcja „Zapamiętaj” zapisuje go w lokalnych preferencjach macOS. Wybierz „Tylko teraz”, aby usunąć zapisany adres. Przejrzyj wygenerowane szkice w Apple Mail przed wysłaniem. Jeśli przy spółce brakuje e-maila, aplikacja może skopiować gotową prośbę i otworzyć stronę spółki lub jej działu IR.

## Katalog

Katalog zawiera 500 spółek i 503 tickery. Skład pochodzi z [listy składników S&P 500](https://en.wikipedia.org/wiki/List_of_S%26P_500_companies) i został porównany z [publicznym wykazem portfela SPY](https://www.ssga.com/us/en/institutional/etfs/state-street-spdr-sp-500-etf-trust-spy) z 30 grudnia 2026 r.

Każda z 500 spółek ma w katalogu adres działu IR lub kontaktu wskazanego dla inwestorów. Berkshire Hathaway i AT&T opublikowały swoje adresy w materiałach z lat 2020–2021. Katalog zawiera źródło każdego adresu. Dostępność raportów drukowanych i warunki wysyłki zależą od spółki. Dostarczalność adresów nie była testowana przez wysyłkę.

Każdy wiersz w [katalogu TSV](data/companies.tsv) zawiera tickery oddzielone ukośnikiem, nazwę spółki, e-mail IR lub `-`, adres strony oraz źródło adresu e-mail lub kontaktu. Zmiany w katalogu wchodzą do aplikacji przy następnym uruchomieniu `./build.sh` z nową ścieżką wyjściową.
