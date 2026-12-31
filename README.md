# Investor Mail

Generator próśb o papierowe raporty spółek z S&P 500. Każda wiadomość jest po angielsku i obejmuje najnowszy Form 10-K, trzy ostatnie Form 10-Q i najnowszy Proxy Statement (DEF 14A).

**[Otwórz Investor Mail](https://autoinvestormail.dawidblitek.pl/)** · [Pobierz pliki na własny hosting](https://github.com/blitq/investor-mail/releases/latest)

## Użycie

Wyszukaj spółki po nazwie lub tickerze, dodaj je do partii i wpisz adres pocztowy. Sprawdź odbiorców i treść w podglądzie.

| Program | Co zrobić |
| --- | --- |
| Apple Mail | Pobierz partię JSON i wskaż plik w importerze na Macu. Importer tworzy po jednym szkicu na spółkę. |
| Gmail | Otwórz pojedynczą wiadomość w Gmailu lub połącz konto przez OAuth i zapisz całą partię w Szkicach. |
| Domyślna poczta | Otwórz bieżącą wiadomość i zapisz ją lub wyślij w swoim programie pocztowym. |

Wysyłkę zatwierdzasz w swoim programie pocztowym. Przeglądarka przetwarza adres lokalnie. Wiadomości trafiają do wybranej poczty podczas otwarcia, importu lub zapisu szkiców.

## Dokumentacja

- [Gmail, konfiguracja OAuth i rozwiązywanie problemów](docs/gmail.md)
- [Własny hosting oraz import do Apple Mail](web/hosting.md)
- [Budowa, testy, pliki i aktualizowanie katalogu](docs/architecture.md)
- [Wydania z paczką dla hostingu statycznego](https://github.com/blitq/investor-mail/releases)

## Katalog

Katalog zawiera 500 spółek i 503 tickery. Skład pochodzi z [listy składników S&P 500](https://en.wikipedia.org/wiki/List_of_S%26P_500_companies) i został porównany z [publicznym wykazem portfela SPY](https://www.ssga.com/us/en/institutional/etfs/state-street-spdr-sp-500-etf-trust-spy) z 30 grudnia 2026 r.

Katalog zawiera źródło każdego adresu. AT&T publikuje swój adres w sekcji dla inwestorów instytucjonalnych. Aktualność e-maila Berkshire Hathaway z 2020 r. pozostaje niepotwierdzona. [Proxy Berkshire z 2026 r.](https://www.berkshirehathaway.com/meet01/2026proxystatement.pdf#page=17) wskazuje adres pocztowy dla uprawnionych akcjonariuszy. Dostępność raportów drukowanych i warunki wysyłki zależą od spółki. Dostarczalność adresów nie była testowana przez wysyłkę.
