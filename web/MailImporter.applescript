use framework "Foundation"
use scripting additions

on run
	set batchFile to choose file with prompt "Wybierz plik Investor-Mail-szkice.json pobrany ze strony Investor Mail."
	my importBatch(batchFile)
end run

on open droppedFiles
	if (count droppedFiles) is not 1 then
		display alert "Wybierz jeden plik partii naraz."
		return
	end if
	my importBatch(item 1 of droppedFiles)
end open

on stringValue(recordObject, fieldName, maxLength)
	set fieldValue to recordObject's objectForKey:fieldName
	if fieldValue is missing value then error "Brakuje pola " & fieldName & "."
	if not ((fieldValue's isKindOfClass:(current application's NSString)) as boolean) then error "Nieprawidłowe pole " & fieldName & "."
	if (fieldValue's |length|()) > maxLength then error "Za długie pole " & fieldName & "."
	set plainText to fieldValue as text
	if plainText is "" or plainText contains (character id 0) then error "Nieprawidłowe pole " & fieldName & "."
	return plainText
end stringValue

on readBatch(batchFile)
	set fileInfo to info for batchFile
	if folder of fileInfo or size of fileInfo > 5000000 then error "Wybierz plik JSON partii o rozmiarze do 5 MB."
	set filePath to POSIX path of batchFile
	set fileData to current application's NSData's dataWithContentsOfFile:filePath
	if fileData is missing value then error "Nie udało się odczytać pliku."
	set payload to current application's NSJSONSerialization's JSONObjectWithData:fileData options:0 |error|:(missing value)
	if payload is missing value then error "Plik nie jest poprawnym JSON-em."
	if not ((payload's isKindOfClass:(current application's NSDictionary)) as boolean) then error "Nieprawidłowy format pliku."
	if my stringValue(payload, "format", 100) is not "investor-mail-drafts-v1" then error "Nieobsługiwany format partii."
	set draftArray to payload's objectForKey:"drafts"
	if draftArray is missing value then error "Brakuje listy wiadomości."
	if not ((draftArray's isKindOfClass:(current application's NSArray)) as boolean) then error "Nieprawidłowa lista wiadomości."
	set entryCount to (draftArray's |count|()) as integer
	if entryCount < 1 or entryCount > 500 then error "Partia musi zawierać od 1 do 500 wiadomości."
	set emailCheck to current application's NSPredicate's predicateWithFormat:"SELF MATCHES %@" argumentArray:{"[A-Za-z0-9._%+!'-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}"}
	set checkedRecords to {}
	set seenTickers to {}
	repeat with rowIndex from 0 to (entryCount - 1)
		set rowObject to draftArray's objectAtIndex:rowIndex
		if not ((rowObject's isKindOfClass:(current application's NSDictionary)) as boolean) then error "Nieprawidłowy wpis partii."
		set ticker to my stringValue(rowObject, "ticker", 80)
		set recipientAddress to my stringValue(rowObject, "to", 254)
		set mailSubject to my stringValue(rowObject, "subject", 512)
		set mailBody to my stringValue(rowObject, "body", 6000)
		if seenTickers contains ticker then error "Powtórzony ticker " & ticker & "."
		if not ((emailCheck's evaluateWithObject:recipientAddress) as boolean) then error "Nieprawidłowy odbiorca dla " & ticker & "."
		if ticker contains return or ticker contains linefeed or ticker contains tab or mailSubject contains return or mailSubject contains linefeed then error "Nieprawidłowy nagłówek wiadomości."
		set end of seenTickers to ticker
		set end of checkedRecords to {ticker, recipientAddress, mailSubject, mailBody}
	end repeat
	return checkedRecords
end readBatch

on importBatch(batchFile)
	try
		set draftsToImport to my readBatch(batchFile)
	on error errorText
		display alert "Nie można odczytać partii." message errorText
		return
	end try
	set totalDrafts to count of draftsToImport
	display dialog "Partia zawiera wiadomości: " & totalDrafts & ". Zostaną zapisane w Szkicach Apple Mail." buttons {"Anuluj", "Zapisz szkice"} default button 2 cancel button 1 with title "Investor Mail"
	set savedCount to 0
	repeat with draftData in draftsToImport
		set {ticker, recipientAddress, mailSubject, mailBody} to contents of draftData
		try
			tell application "Mail"
				set draftMessage to make new outgoing message with properties {subject:mailSubject, content:mailBody, visible:false}
				tell draftMessage to make new to recipient at end of to recipients with properties {address:recipientAddress}
				save draftMessage
			end tell
			set savedCount to savedCount + 1
		on error errorText
			display alert "Zapisano szkiców: " & savedCount & " z " & totalDrafts & "." message ("Błąd przy " & ticker & ". Sprawdź Szkice przed ponownym importem, aby uniknąć duplikatów." & return & errorText)
			return
		end try
	end repeat
	set response to display dialog "Zapisano szkiców w Apple Mail: " & savedCount & "." buttons {"Zamknij", "Otwórz Mail"} default button 2 with title "Investor Mail"
	if button returned of response is "Otwórz Mail" then tell application "Mail" to activate
end importBatch
