# Gmail

W sekcji **Gmail** można otworzyć bieżącą wiadomość do sprawdzenia albo utworzyć osobny szkic dla każdej spółki z partii. Pojedyncze okno tworzenia wiadomości działa z zalogowanym Gmailem bez dodatkowej konfiguracji. Zapis całej partii korzysta z Gmail API i wymaga klienta OAuth.

## Konfiguracja Google Cloud

1. W [Google Cloud Console](https://console.cloud.google.com/) utwórz lub wybierz projekt i [włącz Gmail API](https://console.cloud.google.com/apis/library/gmail.googleapis.com).
2. W **Google Auth Platform** skonfiguruj nazwę aplikacji, wsparcie i odbiorców. Dla wdrożenia osobistego w trybie **External / Testing** dodaj adres swojego konta Gmail w **Audience → Test users**. Jeśli projekt należy do organizacji Workspace, możesz użyć odbiorców **Internal**, zgodnie z jej zasadami.
3. W **Data access** dodaj zakres `https://www.googleapis.com/auth/gmail.compose`. Google klasyfikuje go jako zakres ograniczony. Dostęp dla szerszej grupy może wymagać weryfikacji Google. Środowisko testowe kieruj wyłącznie do wskazanych kont.
4. W **Clients** utwórz klienta **Web application**. W **Authorized JavaScript origins** wpisz dokładny origin strony, np. `https://autoinvestormail.dawidblitek.pl` lub `http://localhost:8000`. Origin zawiera protokół, host i ewentualny port. Nie zawiera ścieżki. Ten przepływ z oknem Google pomija konfigurację adresów przekierowania i nie używa client secret.
5. Wklej publiczny **Client ID** w sekcji Gmail na stronie albo wpisz go podczas budowania strony.

   ```bash
   python3 web/build.py dist/index.html --gmail-client-id 'TU_PUBLICZNY_CLIENT_ID.apps.googleusercontent.com'
   ```

6. Ustaw nagłówek HTTP `Cross-Origin-Opener-Policy: same-origin-allow-popups`, żeby okno Google mogło przekazać wynik autoryzacji stronie. Paczka do Cloudflare Pages zawiera `_headers` z tą regułą. Pełny tryb Gmail API wymaga HTTPS lub adresu localhost.

Źródła konfiguracji są w [instrukcji Google Identity Services](https://developers.google.com/identity/oauth2/web/guides/get-google-api-clientid) i [dokumentacji metody tworzenia szkicu](https://developers.google.com/workspace/gmail/api/reference/rest/v1/users.drafts/create).

## Tworzenie szkiców

1. Dodaj spółki do partii i uzupełnij adres pocztowy.
2. Rozwiń sekcję **Gmail**, wybierz **Połącz Gmail** i potwierdź dostęp na właściwym koncie Google.
3. Kliknij **Zapisz partię w Gmailu**. Strona zapisuje wiadomości po kolei i pokazuje postęp. Otwórz folder **Szkice** w tym samym koncie, aby przejrzeć wiadomości i zdecydować o wysyłce.

Przy odmowie API zapis zatrzymuje się na danej spółce. Po naprawieniu problemu możesz wznowić tę samą partię z miejsca zatrzymania w otwartej karcie. Jeśli żądanie zakończy się bez potwierdzenia, sprawdź Gmail przed ponowieniem. Próba mogła utworzyć szkic pomimo zerwanego połączenia. Po rozpoczęciu nowej partii usuń już obsłużone spółki z wyboru.

## Rozwiązywanie problemów

| Objaw | Co sprawdzić |
| --- | --- |
| `origin_mismatch` | Origin strony dokładnie odpowiada wpisowi klienta w **Authorized JavaScript origins**. |
| Google odmawia dostępu | Konto jest na liście użytkowników testowych. Sprawdź również politykę administratora Workspace dla aplikacji zewnętrznych. |
| HTTP 401 | Połącz Gmail ponownie, wybierając to samo konto, jeśli wznawiasz partię. |
| HTTP 403 | Gmail API jest włączony w projekcie klienta, a Google przyznał `gmail.compose`. Zapoznaj się też z ograniczeniami administratora i limitami projektu. |
| HTTP 429 | Poczekaj na odnowienie limitu, a potem wznów zapis w tej karcie. |
| Szkiców nie widać | W Gmailu przełącz się na to samo konto, które wybrałeś w oknie autoryzacji Google. |

## Dane i uprawnienia

Strona przechowuje token dostępu i postęp zapisu w pamięci otwartej karty. Nie zapisuje tokenu w plikach ani w pamięci lokalnej przeglądarki. Używa zakresu `gmail.compose`, ponieważ Gmail API wymaga go do tworzenia szkiców. Sam zakres umożliwia także wysyłkę. Investor Mail wywołuje wyłącznie metodę `users.drafts.create` i udostępnia użytkownikowi folder Szkice do sprawdzenia wiadomości.

Interfejs i katalog pobierasz z hostingu strony. Podczas autoryzacji przeglądarka ładuje bibliotekę Google Identity Services z Google. Dopiero po kliknięciu przycisku zapisu przeglądarka przesyła do Gmail API odbiorców, tematy i treść wiadomości. Użycie opcji pojedynczej wiadomości przekazuje podgląd do interfejsu tworzenia wiadomości Gmail. Opcja **Zapamiętaj adres** zapisuje dane pocztowe lokalnie dla danego originu. Dostęp OAuth można cofnąć w [ustawieniach połączeń konta Google](https://myaccount.google.com/connections).
