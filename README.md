# Investor Mail

Generator próśb o papierowe raporty spółek z S&P 500 i Russell 2000. Każda wiadomość jest po angielsku i obejmuje najnowszy Form 10-K, trzy ostatnie Form 10-Q i najnowszy Proxy Statement (DEF 14A).

**[Otwórz Investor Mail](https://autoinvestormail.dawidblitek.pl/)** · [Pobierz pliki na własny hosting](https://github.com/blitq/investor-mail/releases/latest)

## Użycie

Wybierz indeks lub przeszukaj cały katalog po nazwie albo tickerze. Dodaj spółki do partii (do 500 wiadomości) i wpisz adres pocztowy. „Kontakt IR” otwiera okno z linkiem do oficjalnego formularza spółki. „Strona IR” prowadzi do oficjalnej sekcji inwestorskiej. Jeśli znasz adres e-mail, możesz wpisać go dla tej partii. „Wpisz e-mail” umożliwia wyszukanie kontaktu. Sprawdź odbiorców i treść w podglądzie.

| Program | Co zrobić |
| --- | --- |
| Apple Mail | Pobierz partię JSON i wskaż plik w importerze na Macu. Importer tworzy po jednym szkicu na spółkę. |
| Gmail | Otwórz pojedynczą wiadomość w Gmailu. Strona przekazuje odbiorcę, temat i treść do okna tworzenia wiadomości. |
| Domyślna poczta | Otwórz bieżącą wiadomość i zapisz ją lub wyślij w swoim programie pocztowym. |

Wysyłkę zatwierdzasz w swoim programie pocztowym. Strona nie wymaga logowania ani kluczy API. Przeglądarka przetwarza adres lokalnie. Szczegóły o danych adresowych i źródłach katalogu znajdziesz na dole strony.

## Dokumentacja

- [Własny hosting oraz import do Apple Mail](web/hosting.md)
- [Budowa, testy, pliki i aktualizowanie katalogu](docs/architecture.md)
- [Wydania z paczką dla hostingu statycznego](https://github.com/blitq/investor-mail/releases)

## Katalog

Katalog obejmuje 2449 spółek i 2462 tickery.

**Russell 2000** obejmuje w katalogu 1949 spółek i 1959 tickerów. To przybliżenie na 31 grudnia 2026 r. na podstawie portfeli [IWM](https://www.ishares.com/us/products/239710/IWM), [IWO](https://www.ishares.com/us/products/239709/ishares-russell-2000-growth-etf) i [IWN](https://www.ishares.com/us/products/239712/ishares-russell-2000-value-etf). Skład funduszy może różnić się od oficjalnego indeksu FTSE Russell. Dla 1720 spółek zapisano opublikowany adres IR wraz ze źródłem. Dla 60 spółek dostępny jest oficjalny formularz IR, a dla 169 oficjalna strona lub sekcja inwestorska spółki.

**S&P 500** obejmuje 500 spółek i 503 tickery. Skład pochodzi z [listy składników S&P 500](https://en.wikipedia.org/wiki/List_of_S%26P_500_companies) i został porównany z [publicznym wykazem portfela SPY](https://www.ssga.com/us/en/institutional/etfs/state-street-spdr-sp-500-etf-trust-spy) z 30 grudnia 2026 r.

Katalog zawiera źródło każdego adresu. AT&T publikuje swój adres w sekcji dla inwestorów instytucjonalnych. Aktualność e-maila Berkshire Hathaway z 2020 r. pozostaje niepotwierdzona. [Proxy Berkshire z 2026 r.](https://www.berkshirehathaway.com/meet01/2026proxystatement.pdf#page=17) wskazuje adres pocztowy dla uprawnionych akcjonariuszy. Dostępność raportów drukowanych i warunki wysyłki zależą od spółki. Dostarczalność adresów nie była testowana przez wysyłkę.
