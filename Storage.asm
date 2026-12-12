; ============================================================
; FINDIT - STORAGE MODULE
; ============================================================

INCLUDE Irvine32.inc
INCLUDE Common.inc

; Shared database
EXTERN items:BYTE
EXTERN itemCount:DWORD
EXTERN nextItemID:DWORD

; UI procedures - STDCALL
DrawScreenFrame PROTO STDCALL
CenterWrite PROTO STDCALL
LeftWrite PROTO STDCALL
PauseScreen PROTO STDCALL

PUBLIC LoadRecords
PUBLIC SaveRecords
PUBLIC ShowReport

.data

fileName BYTE "records.dat",0

fileHandle DWORD ?
fileHeader DWORD 2 DUP(?)
expectedBytes DWORD ?

lostCount DWORD 0
foundCount DWORD 0
returnedCount DWORD 0

saveTitle BYTE "SAVE RECORDS",0
loadTitle BYTE "LOAD RECORDS",0
reportTitle BYTE "SYSTEM REPORT",0

msgSaveSuccess BYTE "Records saved successfully!",0
msgSaveError BYTE "Unable to save records!",0

msgLoadSuccess BYTE "Records loaded successfully!",0
msgLoadError BYTE "Unable to load records!",0
noFileMsg BYTE "No saved records file found!",0

msgLost BYTE "Total Lost Items: ",0
msgFound BYTE "Total Found Items: ",0
msgReturned BYTE "Total Returned Items: ",0

.code

; ============================================================
; LOAD RECORDS
; ============================================================

LoadRecords PROC STDCALL USES eax ecx edx

    call DrawScreenFrame

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET loadTitle
    mov ebx, 5
    call CenterWrite

    mov edx, OFFSET fileName
    call OpenInputFile

    cmp eax, -1
    je NoFileFound

    mov fileHandle, eax

    ; Read header

    mov eax, fileHandle
    mov edx, OFFSET fileHeader
    mov ecx, SIZEOF fileHeader

    call ReadFromFile

    jc LoadFailed

    cmp eax, SIZEOF fileHeader
    jne LoadFailed

    ; Validate item count

    mov eax, fileHeader

    cmp eax, MAX_ITEMS
    ja LoadFailed

    mov itemCount, eax

    ; Restore next ID

    mov eax, fileHeader+4
    mov nextItemID, eax

    cmp itemCount, 0
    je LoadDone

    ; Calculate record size

    mov eax, itemCount
    mov ecx, SIZEOF Item
    mul ecx

    mov expectedBytes, eax
    mov ecx, eax

    ; Read records

    mov eax, fileHandle
    mov edx, OFFSET items

    call ReadFromFile

    jc LoadFailed

    cmp eax, expectedBytes
    jne LoadFailed

LoadDone:

    mov eax, fileHandle
    call CloseFile

    mov eax, 0Ah
    call SetTextColor

    mov edx, OFFSET msgLoadSuccess
    mov ebx, 15
    call CenterWrite

    ret

LoadFailed:

    mov itemCount, 0
    mov nextItemID, 1

    mov eax, fileHandle
    call CloseFile

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET msgLoadError
    mov ebx, 15
    call CenterWrite

    ret

NoFileFound:

    mov itemCount, 0
    mov nextItemID, 1

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET noFileMsg
    mov ebx, 15
    call CenterWrite

    ret

LoadRecords ENDP


; ============================================================
; SAVE RECORDS
; ============================================================

SaveRecords PROC STDCALL USES eax ecx edx

    call DrawScreenFrame

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET saveTitle
    mov ebx, 5
    call CenterWrite

    ; Create file

    mov edx, OFFSET fileName
    call CreateOutputFile

    cmp eax, -1
    je SaveFailed

    mov fileHandle, eax

    ; Store header

    mov eax, itemCount
    mov fileHeader, eax

    mov eax, nextItemID
    mov fileHeader+4, eax

    ; Write header

    mov eax, fileHandle
    mov edx, OFFSET fileHeader
    mov ecx, SIZEOF fileHeader

    call WriteToFile

    jc SaveFailedClose

    cmp eax, SIZEOF fileHeader
    jne SaveFailedClose

    ; Check empty array

    cmp itemCount, 0
    je SaveDone

    ; Calculate record size

    mov eax, itemCount
    mov ecx, SIZEOF Item
    mul ecx

    mov expectedBytes, eax
    mov ecx, eax

    ; Write records

    mov eax, fileHandle
    mov edx, OFFSET items

    call WriteToFile

    jc SaveFailedClose

    cmp eax, expectedBytes
    jne SaveFailedClose

SaveDone:

    mov eax, fileHandle
    call CloseFile

    mov eax, 0Ah
    call SetTextColor

    mov edx, OFFSET msgSaveSuccess
    mov ebx, 15
    call CenterWrite

    ret

SaveFailedClose:

    mov eax, fileHandle
    call CloseFile

SaveFailed:

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET msgSaveError
    mov ebx, 15
    call CenterWrite

    ret

SaveRecords ENDP


; ============================================================
; SHOW REPORT
; ============================================================

ShowReport PROC STDCALL USES eax ecx edx esi

    call DrawScreenFrame

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET reportTitle
    mov ebx, 5
    call CenterWrite

    ; Reset counters

    mov lostCount, 0
    mov foundCount, 0
    mov returnedCount, 0

    mov esi, OFFSET items
    mov ecx, itemCount

CheckItems:

    cmp ecx, 0
    je DisplayReport

    mov eax, (Item PTR [esi]).status

    cmp eax, STATUS_LOST
    je CountLost

    cmp eax, STATUS_FOUND
    je CountFound

    cmp eax, STATUS_RETURNED
    je CountReturned

NextItem:

    add esi, SIZEOF Item
    dec ecx
    jmp CheckItems

CountLost:

    inc lostCount
    jmp NextItem

CountFound:

    inc foundCount
    jmp NextItem

CountReturned:

    inc returnedCount
    jmp NextItem

DisplayReport:

    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET msgLost
    mov ebx, 10
    call LeftWrite

    mov eax, lostCount
    call WriteDec

    mov edx, OFFSET msgFound
    mov ebx, 13
    call LeftWrite

    mov eax, foundCount
    call WriteDec

    mov edx, OFFSET msgReturned
    mov ebx, 16
    call LeftWrite

    mov eax, returnedCount
    call WriteDec

    ret

ShowReport ENDP

END