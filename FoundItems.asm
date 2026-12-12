; ============================================================
; FINDIT - FOUND ITEMS MODULE
; ============================================================

INCLUDE Irvine32.inc
INCLUDE Common.inc


; ============================================================
; PUBLIC PROCEDURES AND SHARED VARIABLES
; ============================================================

PUBLIC FoundMenu
PUBLIC RegisterFound
PUBLIC MatchItems
PUBLIC MarkReturned

PUBLIC items
PUBLIC itemCount
PUBLIC nextItemID


DrawScreenFrame PROTO STDCALL
CenterWrite PROTO STDCALL
LeftWrite PROTO STDCALL
PauseScreen PROTO STDCALL


.data

; ============================================================
; SHARED DATABASE
; ============================================================

items Item MAX_ITEMS DUP(<>)

itemCount DWORD 0
nextItemID DWORD 1


; ============================================================
; INPUT BUFFERS
; ============================================================

foundName BYTE 30 DUP(0)
foundCategory BYTE 20 DUP(0)
foundLocation BYTE 30 DUP(0)


; ============================================================
; MENU MESSAGES
; ============================================================

menuTitle BYTE "FOUND ITEMS MENU",0

menu1 BYTE "[1] Register Found Item",0
menu2 BYTE "[2] Match Lost and Found Items",0
menu3 BYTE "[3] Mark Item as Returned",0
menu4 BYTE "[4] Back to Main Menu",0

menuChoice BYTE "Enter your choice: ",0


; ============================================================
; SCREEN TITLES
; ============================================================

registerTitle BYTE "REGISTER FOUND ITEM",0
matchTitle BYTE "MATCH LOST AND FOUND ITEMS",0
returnTitle BYTE "MARK ITEM AS RETURNED",0


; ============================================================
; INPUT MESSAGES
; ============================================================

msgName BYTE "Enter item name: ",0
msgCategory BYTE "Enter category: ",0
msgLocation BYTE "Enter found location: ",0
msgID BYTE "Enter item ID: ",0


; ============================================================
; OUTPUT MESSAGES
; ============================================================

msgFull BYTE "Storage is full!",0
msgAdded BYTE "Found item registered successfully!",0

msgMatch BYTE "MATCH FOUND - LOST AND FOUND DETAILS:",0
msgNoMatch BYTE "No matching items found.",0
lostSection BYTE "LOST ITEM:",0
foundSection BYTE "FOUND ITEM:",0

msgReturned BYTE "Item successfully marked as returned!",0
msgNotFound BYTE "Item not found!",0

msgInvalid BYTE "Invalid choice! Try again.",0


; ============================================================
; RECORD LABELS
; ============================================================

msgIDLabel BYTE "ID: ",0
msgNameLabel BYTE "Name: ",0
msgCatLabel BYTE "Category: ",0
msgLocLabel BYTE "Location: ",0


.code


; ============================================================
; 1. FOUND ITEMS MENU
; ============================================================

FoundMenu PROC STDCALL

menuStart:

    call DrawScreenFrame

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET menuTitle
    mov ebx, 5

    call CenterWrite


    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET menu1
    mov ebx, 9

    call LeftWrite

    mov edx, OFFSET menu2
    mov ebx, 11

    call LeftWrite

    mov edx, OFFSET menu3
    mov ebx, 13

    call LeftWrite

    mov edx, OFFSET menu4
    mov ebx, 15

    call LeftWrite


    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET menuChoice
    mov ebx, 19

    call LeftWrite

    call ReadInt


    cmp eax, 1
    je optionRegister

    cmp eax, 2
    je optionMatch

    cmp eax, 3
    je optionReturn

    cmp eax, 4
    je menuExit


    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET msgInvalid
    mov ebx, 21

    call CenterWrite

    call PauseScreen

    jmp menuStart


optionRegister:

    call RegisterFound
    call PauseScreen

    jmp menuStart


optionMatch:

    call MatchItems
    call PauseScreen

    jmp menuStart


optionReturn:

    call MarkReturned
    call PauseScreen

    jmp menuStart


menuExit:

    ret

FoundMenu ENDP


; ============================================================
; 2. REGISTER FOUND ITEM
; ============================================================

RegisterFound PROC USES eax ebx ecx edx esi edi

    call DrawScreenFrame

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET registerTitle
    mov ebx, 5

    call CenterWrite


    ; Check available storage

    mov eax, itemCount

    cmp eax, MAX_ITEMS
    jae fullStorage


    ; Calculate address of next record

    mov eax, itemCount
    mov ebx, SIZEOF Item

    mul ebx

    mov edi, OFFSET items
    add edi, eax


    ; Clear record

    mov ecx, SIZEOF Item

    xor al, al

    cld
    rep stosb


    ; Calculate record address again

    mov edi, OFFSET items

    mov eax, itemCount
    mov ebx, SIZEOF Item

    mul ebx

    add edi, eax


    ; Assign unique ID

    mov eax, nextItemID

    mov [edi].Item.itemID, eax

    inc nextItemID


    ; Enter item name

    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET msgName
    mov ebx, 9

    call LeftWrite

    mov edx, OFFSET foundName
    mov ecx, 29

    call ReadString


    ; Copy item name

    mov edi, OFFSET items

    mov eax, itemCount
    mov ebx, SIZEOF Item

    mul ebx

    add edi, eax

    lea esi, foundName
    lea edi, [edi].Item.itemName

    mov ecx, 30

    call CopyText


    ; Enter category

    mov edx, OFFSET msgCategory
    mov ebx, 12

    call LeftWrite

    mov edx, OFFSET foundCategory
    mov ecx, 19

    call ReadString


    ; Copy category

    mov edi, OFFSET items

    mov eax, itemCount
    mov ebx, SIZEOF Item

    mul ebx

    add edi, eax

    lea esi, foundCategory
    lea edi, [edi].Item.category

    mov ecx, 20

    call CopyText


    ; Enter location

    mov edx, OFFSET msgLocation
    mov ebx, 15

    call LeftWrite

    mov edx, OFFSET foundLocation
    mov ecx, 29

    call ReadString


    ; Copy location

    mov edi, OFFSET items

    mov eax, itemCount
    mov ebx, SIZEOF Item

    mul ebx

    add edi, eax

    lea esi, foundLocation
    lea edi, [edi].Item.location

    mov ecx, 30

    call CopyText


    ; Set status to FOUND

    mov edi, OFFSET items

    mov eax, itemCount
    mov ebx, SIZEOF Item

    mul ebx

    add edi, eax

    mov DWORD PTR [edi].Item.status, STATUS_FOUND


    inc itemCount


    mov eax, 0Ah
    call SetTextColor

    mov edx, OFFSET msgAdded
    mov ebx, 19

    call CenterWrite

    ret


fullStorage:

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET msgFull
    mov ebx, 15

    call CenterWrite

    ret

RegisterFound ENDP


; ============================================================
; HELPER: COPY STRING
; ============================================================

CopyText PROC USES eax ecx esi edi

copyAgain:

    cmp ecx, 0
    je copyEnd

    lodsb
    stosb

    cmp al, 0
    je copyEnd

    dec ecx

    jmp copyAgain


copyEnd:

    ret

CopyText ENDP
; ============================================================
; 3. MATCH ALL LOST AND FOUND ITEMS
; Original UI layout preserved
; ============================================================

MatchItems PROC STDCALL USES eax ebx ecx edx esi edi

    LOCAL lostPtr:DWORD
    LOCAL foundPtr:DWORD
    LOCAL lostIndex:DWORD
    LOCAL foundIndex:DWORD
    LOCAL matchFlag:DWORD

    mov matchFlag, 0
    mov lostIndex, 0

matchLostLoop:

    mov eax, lostIndex
    cmp eax, itemCount
    jae matchFinished

    ; Calculate LOST record address

    mov eax, lostIndex
    imul eax, SIZEOF Item

    mov esi, OFFSET items
    add esi, eax

    ; Only LOST records

    cmp [esi].Item.status, STATUS_LOST
    jne matchNextLost

    mov lostPtr, esi
    mov foundIndex, 0

matchFoundLoop:

    mov eax, foundIndex
    cmp eax, itemCount
    jae matchNextLost

    ; Calculate FOUND record address

    mov eax, foundIndex
    imul eax, SIZEOF Item

    mov edi, OFFSET items
    add edi, eax

    ; Only active FOUND records

    cmp [edi].Item.status, STATUS_FOUND
    jne matchNextFound

    mov foundPtr, edi

    ; Compare item names (case-insensitive)

    mov esi, lostPtr
    add esi, 4

    mov edi, foundPtr
    add edi, 4

    call CompareText

    cmp eax, 1
    jne matchNextFound

    ; Compare categories (case-insensitive)

    mov esi, lostPtr
    add esi, 34

    mov edi, foundPtr
    add edi, 34

    call CompareText

    cmp eax, 1
    jne matchNextFound

    ; ========================================================
    ; MATCH FOUND - DISPLAY USING ORIGINAL UI
    ; ========================================================

    mov matchFlag, 1

    call DrawScreenFrame

    ; Screen title

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET matchTitle
    mov ebx, 5
    call CenterWrite

    ; Match message

    mov eax, 0Ah
    call SetTextColor

    mov edx, OFFSET msgMatch
    mov ebx, 8
    call CenterWrite

    ; ========================================================
    ; DISPLAY LOST ITEM
    ; ========================================================

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET lostSection
    mov ebx, 10
    call LeftWrite

    mov esi, lostPtr
    call DisplayLostRecord

    ; ========================================================
    ; DISPLAY FOUND ITEM
    ; ========================================================

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET foundSection
    mov ebx, 16
    call LeftWrite

    mov esi, foundPtr
    call DisplayFoundRecord

    ; Wait before showing another matching pair

    call PauseScreen

matchNextFound:

    inc foundIndex
    jmp matchFoundLoop

matchNextLost:

    inc lostIndex
    jmp matchLostLoop

matchFinished:

    ; Show no-match message only if no pair was found

    cmp matchFlag, 1
    je matchDone

    call DrawScreenFrame

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET matchTitle
    mov ebx, 5
    call CenterWrite

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET msgNoMatch
    mov ebx, 12
    call CenterWrite

matchDone:

    ret

MatchItems ENDP

; Compare two null-terminated strings, ignoring ASCII letter case.
; ESI = first string, EDI = second string
; Returns EAX = 1 if equal, otherwise EAX = 0.
CompareText PROC USES ebx esi edi

compareAgain:
    mov al, BYTE PTR [esi]
    mov bl, BYTE PTR [edi]

    ; Convert first character to lowercase.
    cmp al, 'A'
    jb firstReady
    cmp al, 'Z'
    ja firstReady
    add al, 20h

firstReady:
    ; Convert second character to lowercase.
    cmp bl, 'A'
    jb secondReady
    cmp bl, 'Z'
    ja secondReady
    add bl, 20h

secondReady:
    cmp al, bl
    jne stringsDifferent

    ; Both strings ended at the same position.
    cmp al, 0
    je stringsEqual

    inc esi
    inc edi
    jmp compareAgain

stringsEqual:
    mov eax, 1
    ret

stringsDifferent:
    mov eax, 0
    ret

CompareText ENDP

; ESI = LOST record address
DisplayLostRecord PROC USES eax ebx edx esi

    mov edx, OFFSET msgIDLabel
    mov ebx, 11
    call LeftWrite
    mov eax, [esi].Item.itemID
    call WriteDec

    mov edx, OFFSET msgNameLabel
    mov ebx, 12
    call LeftWrite
    lea edx, [esi].Item.itemName
    call WriteString

    mov edx, OFFSET msgCatLabel
    mov ebx, 13
    call LeftWrite
    lea edx, [esi].Item.category
    call WriteString

    mov edx, OFFSET msgLocLabel
    mov ebx, 14
    call LeftWrite
    lea edx, [esi].Item.location
    call WriteString

    ret

DisplayLostRecord ENDP

; ESI = FOUND record address
DisplayFoundRecord PROC USES eax ebx edx esi

    mov edx, OFFSET msgIDLabel
    mov ebx, 17
    call LeftWrite
    mov eax, [esi].Item.itemID
    call WriteDec

    mov edx, OFFSET msgNameLabel
    mov ebx, 18
    call LeftWrite
    lea edx, [esi].Item.itemName
    call WriteString

    mov edx, OFFSET msgCatLabel
    mov ebx, 19
    call LeftWrite
    lea edx, [esi].Item.category
    call WriteString

    mov edx, OFFSET msgLocLabel
    mov ebx, 20
    call LeftWrite
    lea edx, [esi].Item.location
    call WriteString

    ret

DisplayFoundRecord ENDP


; ============================================================
; 4. MARK ITEM AS RETURNED
; ============================================================

MarkReturned PROC STDCALL USES eax ebx ecx edx esi

    LOCAL searchID:DWORD

    call DrawScreenFrame

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET returnTitle
    mov ebx, 5

    call CenterWrite


    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET msgID
    mov ebx, 10

    call LeftWrite

    call ReadDec

    mov searchID, eax


    mov ebx, 0


returnLoop:

    cmp ebx, itemCount
    jae returnFailed


    ; Calculate record address

    mov eax, ebx
    mov ecx, SIZEOF Item

    mul ecx

    mov esi, OFFSET items
    add esi, eax


    ; Compare ID

    mov eax, [esi].Item.itemID

    cmp eax, searchID
    jne nextReturn


    ; Only FOUND items can be returned

    cmp [esi].Item.status, STATUS_FOUND
    jne nextReturn


    ; Update status

    mov DWORD PTR [esi].Item.status, STATUS_RETURNED


    mov eax, 0Ah
    call SetTextColor

    mov edx, OFFSET msgReturned
    mov ebx, 15

    call CenterWrite

    ret


nextReturn:

    inc ebx

    jmp returnLoop


returnFailed:

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET msgNotFound
    mov ebx, 15

    call CenterWrite

    ret

MarkReturned ENDP



END