use scripting additions

on splitText(theText, separator)
	set oldDelim to AppleScript's text item delimiters
	set AppleScript's text item delimiters to separator
	set fieldsList to text items of theText
	set AppleScript's text item delimiters to oldDelim
	return fieldsList
end splitText

on contactsList()
	set catalogFile to path to resource "companies.tsv"
	set fileText to read catalogFile as «class utf8»
	set companyRows to {}
	repeat with rowText in paragraphs of fileText
		if (contents of rowText) is not "" then
			set fieldsList to my splitText(contents of rowText, tab)
			set {tickers, firm, emailAddr, irURL, sourceURL} to fieldsList
			if emailAddr is "-" then
				if irURL starts with "https://www.google.com/search?" then
					set statusText to "  •  wyszukaj kontakt IR"
				else if sourceURL is "ir-page" then
					set statusText to "  •  strona IR"
				else
					set statusText to "  •  formularz IR"
				end if
			else
				set statusText to "  •  " & emailAddr
			end if
			set end of companyRows to {tickers & "  •  " & firm & statusText, firm, emailAddr, irURL, sourceURL, my splitText(tickers, "/")}
		end if
	end repeat
	return companyRows
end contactsList

on matchingRows(companyRows, queryText)
	if queryText is "" then return companyRows
	set matches to {}
	set matchedLabels to {}
	repeat with searchTerm in my splitText(queryText, ",")
		set criterion to contents of searchTerm
		repeat while criterion starts with " "
			if criterion is " " then
				set criterion to ""
			else
				set criterion to text 2 thru -1 of criterion
			end if
		end repeat
		repeat while criterion ends with " "
			set criterion to text 1 thru -2 of criterion
		end repeat
		if criterion is not "" then
			set exactMatches to {}
			set nameMatches to {}
			repeat with r in companyRows
				set {rowLabel, firm, emailAddr, irURL, sourceURL, tickers} to contents of r
				ignoring case
					if tickers contains criterion then
						set end of exactMatches to contents of r
					else if firm contains criterion then
						set end of nameMatches to contents of r
					end if
				end ignoring
			end repeat
			if exactMatches is {} then set exactMatches to nameMatches
			repeat with r in exactMatches
				set rowLabel to item 1 of r
				if matchedLabels does not contain rowLabel then
					set end of matchedLabels to rowLabel
					set end of matches to contents of r
				end if
			end repeat
		end if
	end repeat
	return matches
end matchingRows

on askValue(promptText, initialValue)
	repeat
		set v to text returned of (display dialog promptText default answer initialValue with title "Investor Mail" buttons {"Anuluj", "Dalej"} default button 2 cancel button 1)
		if v is not "" and v does not contain "•" and v does not contain return and v does not contain linefeed and v does not contain tab and v is not " " then return v
	end repeat
end askValue

on postalData()
	set vals to {"", "", "", "POLAND"}
	try
		set savedData to do shell script "/usr/bin/defaults read pl.local.InvestorMail Postal"
		if (count paragraphs of savedData) = 4 then set vals to paragraphs of savedData
	end try
	set prompts to {"Imię i nazwisko", "Ulica, numer domu i mieszkania", "Kod pocztowy i miejscowość", "Kraj po angielsku"}
	repeat with i from 1 to 4
		set item i of vals to my askValue(item i of prompts, item i of vals)
	end repeat
	set addr to (item 1 of vals) & linefeed & (item 2 of vals) & linefeed & (item 3 of vals) & linefeed & (item 4 of vals)
	set choice to button returned of (display dialog addr & return & return & "Zapamiętać adres w preferencjach na tym Macu? Opcja „Tylko teraz” usuwa poprzednio zapisany adres z preferencji." buttons {"Anuluj", "Tylko teraz", "Zapamiętaj"} default button 2 cancel button 1 with title "Dane do wysyłki")
	if choice is "Zapamiętaj" then
		do shell script "/usr/bin/defaults write pl.local.InvestorMail Postal -string " & quoted form of addr
	else
		do shell script "/usr/bin/defaults delete pl.local.InvestorMail Postal 2>/dev/null || true"
	end if
	return {item 1 of vals, addr}
end postalData

on mailText(firm, personName, postal, recurring)
	set intro to "Dear " & firm & " Investor Relations Team," & linefeed & linefeed & "Could you please mail me complimentary printed copies of the following documents for " & firm & "?" & linefeed & linefeed & "• The latest annual report, including the full Form 10-K" & linefeed & "• The three most recent quarterly reports (Form 10-Q)" & linefeed & "• The latest annual meeting proxy statement (DEF 14A)" & linefeed & linefeed
	if recurring then set intro to intro & "If you offer a mailing list for future printed reports and proxy statements, please add me to it." & linefeed & linefeed
	return intro & "If only some of these documents are available in print, I would be grateful for those. Please contact me before shipping if any charges apply." & linefeed & linefeed & "Mailing address:" & linefeed & postal & linefeed & linefeed & "Thank you for your help." & linefeed & linefeed & "Kind regards," & linefeed & personName & linefeed
end mailText

on run
	set companyRows to my contactsList()
	set extra to "+  Dodaj inną spółkę"
	repeat
		set queryText to text returned of (display dialog "Wpisz nazwę lub ticker. Kilka tickerów oddziel przecinkami. Puste pole wyświetli cały katalog S&P 500 i Russell 2000." default answer "" with title "Investor Mail" buttons {"Anuluj", "Szukaj"} default button 2 cancel button 1)
		set foundRows to my matchingRows(companyRows, queryText)
		set labels to {}
		repeat with r in foundRows
			set end of labels to item 1 of r
		end repeat
		set selectedRows to choose from list (labels & {extra}) with title "Investor Mail  •  Apple Mail" with prompt "Wybierz spółki (⌘ + klik)." OK button name "Dalej" cancel button name "Wróć" with multiple selections allowed
		if selectedRows is not false then exit repeat
	end repeat
	set targets to {}
	set webTargets to {}
	set summaryText to ""
	repeat with r in selectedRows
		if (contents of r) is extra then
			set firm to my askValue("Nazwa spółki", "")
			repeat
				set emailAddr to my askValue("Adres e-mail działu Investor Relations", "")
				if emailAddr contains "@" and emailAddr contains "." and emailAddr does not contain " " and emailAddr does not contain "," and emailAddr does not contain ";" then exit repeat
			end repeat
			set end of targets to {firm, emailAddr}
			set summaryText to summaryText & firm & " — " & emailAddr & return
		else
			repeat with companyRow in foundRows
				if item 1 of companyRow is (contents of r) then
					set {rowLabel, firm, emailAddr, irURL, sourceURL, tickers} to contents of companyRow
					if emailAddr is "-" then
						set end of webTargets to {firm, irURL, sourceURL}
					else
						set end of targets to {firm, emailAddr}
						set summaryText to summaryText & firm & " — " & emailAddr & return
					end if
					exit repeat
				end if
			end repeat
		end if
	end repeat
	set profileData to my postalData()
	set recurring to (button returned of (display dialog "Poprosić też o regularną wysyłkę przyszłych raportów?" buttons {"Anuluj", "Jednorazowo", "Tak"} default button 2 cancel button 1 with title "10-K  •  10-Q  •  DEF 14A")) is "Tak"
	display dialog summaryText & return & "Szkice w Apple Mail: " & (count targets) & ". Spółki do obsługi przez WWW: " & (count webTargets) & "." buttons {"Anuluj", "Przygotuj wiadomości"} default button 2 cancel button 1 with title "Investor Mail"
	set doneCount to 0
	repeat with t in targets
		set {firm, emailAddr} to contents of t
		set mailSubject to firm & " | Request for printed 10-K, 10-Q and proxy statement"
		set mailBody to my mailText(firm, item 1 of profileData, item 2 of profileData, recurring)
		try
			tell application "Mail"
				set draftMsg to make new outgoing message with properties {subject:mailSubject, content:mailBody, visible:false}
				tell draftMsg to make new to recipient at end of to recipients with properties {address:emailAddr}
				save draftMsg
			end tell
			set doneCount to doneCount + 1
		on error errText number errNum
			display dialog "Zapisano szkiców: " & doneCount & ". Problem przy " & firm & " (" & errNum & "). " & errText & return & "Sprawdź szkice i dostęp do Mail w Ustawieniach systemowych → Prywatność i ochrona → Automatyzacja." buttons {"OK"} default button 1
			return
		end try
	end repeat
	repeat with t in webTargets
		set {firm, irURL, sourceURL} to contents of t
		if irURL starts with "https://www.google.com/search?" then
			set contactInstruction to "Skopiuj treść prośby i wyszukaj oficjalną stronę spółki. Sprawdź kontakt przed wysłaniem."
		else if sourceURL is "ir-page" then
			set contactInstruction to "Skopiuj treść prośby i sprawdź opcje kontaktu na oficjalnej stronie IR spółki."
		else
			set contactInstruction to "Skopiuj treść prośby i otwórz oficjalny formularz IR spółki."
		end if
		set r to button returned of (display dialog firm & return & return & "Brak potwierdzonego adresu e-mail IR. " & contactInstruction buttons {"Pomiń", "Skopiuj i otwórz"} default button 2 with title "Investor Mail")
		if r is "Skopiuj i otwórz" then
			set the clipboard to my mailText(firm, item 1 of profileData, item 2 of profileData, recurring)
			open location irURL
		end if
	end repeat
	if doneCount > 0 then
		display dialog "Zapisano w Mail → Szkice: " & doneCount & "." buttons {"Zamknij", "Otwórz Mail"} default button 2 with title "Investor Mail"
		if button returned of result is "Otwórz Mail" then tell application "Mail" to activate
	end if
end run
