# Investor Mail na własnym hostingu

Rozpakuj paczkę i wgraj pliki strony do tego samego katalogu na hostingu statycznym.

- `index.html` zawiera całą stronę, katalog 500 spółek i generator wiadomości.
- `Investor-Mail-Importer-macOS.zip` zawiera lokalny importer szkiców dla Apple Mail.
- `_headers` ustawia nagłówek wymagany przy autoryzacji OAuth na Cloudflare Pages.

Otwórz adres katalogu lub pliku `index.html`. Hosting nie wymaga backendu, bazy danych, kluczy API ani konta ChatGPT. Stronę można też otworzyć bezpośrednio z dysku. Użyj HTTPS, jeśli chcesz udostępnić funkcję kopiowania bezpośrednio do schowka.

## Gmail

Pojedynczą wiadomość możesz otworzyć w Gmailu po zalogowaniu. Zapis partii wymaga osobnego klienta Google OAuth skonfigurowanego dla Twojej domeny. [Instrukcja Gmaila](https://github.com/blitq/investor-mail/blob/main/docs/gmail.md) zawiera dokładne kroki i wymagany nagłówek HTTP.

## Wiele szkiców w Apple Mail

1. Wyszukaj spółki. Zaznacz kilka wyników za pomocą ⌘ + klik i dodaj je do partii. Możesz powtórzyć wyszukiwanie i dodać następne spółki.
2. Uzupełnij adres pocztowy. Kliknij „Pobierz partię do Apple Mail”.
3. Rozpakuj ZIP importera. Otwórz `Investor Mail Importer.app` i wybierz pobrany plik JSON lub przeciągnij ten plik na ikonę importera.
4. Potwierdź zapis szkiców. Gdy macOS zapyta o dostęp importera do Mail, zezwól, aby importer mógł zapisać wiadomości.
5. Otwórz Szkice w Apple Mail. Każda spółka ma osobną wiadomość do sprawdzenia przed wysyłką.

Importer jest podpisany lokalnie. Jeśli macOS nie pozwoli na jego otwarcie, możesz [zbudować importer ze źródeł](https://github.com/blitq/investor-mail) poleceniem `./web/package-macos.sh "$PWD/Investor-Mail-Importer-macOS.zip"`.

Przycisk „Otwórz tę wiadomość w poczcie” działa dla aktualnie wybranej spółki bez importera. Dane adresowe przetwarzane są w przeglądarce. Pobrany JSON zawiera adres pocztowy, więc zachowaj go lokalnie.
