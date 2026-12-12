; ============================================================
; FINDIT - LOST ITEMS MODULE
; ============================================================

INCLUDE Irvine32.inc
INCLUDE Common.inc

EXTERN items:BYTE
EXTERN itemCount:DWORD
EXTERN nextItemID:DWORD

DrawScreenFrame PROTO STDCALL
CenterWrite PROTO STDCALL
LeftWrite PROTO STDCALL
PauseScreen PROTO STDCALL

PUBLIC LostMenu
PUBLIC RegisterLost
PUBLIC SearchLost


.data

menuTitle BYTE "LOST ITEMS MENU",0

menu1 BYTE "[1] Register Lost Item",0
menu2 BYTE "[2] Search Lost Item",0
menu3 BYTE "[3] Return to Main Menu",0

menuPrompt BYTE "Enter your choice: ",0

invalidChoice BYTE "Invalid choice! Try again.",0

registerTitle BYTE "REGISTER LOST ITEM",0
searchTitle BYTE "SEARCH LOST ITEM",0

namePrompt BYTE "Enter item name: ",0
categoryPrompt BYTE "Enter category: ",0
locationPrompt BYTE "Enter location: ",0
searchPrompt BYTE "Enter item name to search: ",0

successMsg BYTE "Lost item registered successfully!",0
idMsg BYTE "Assigned Item ID: ",0

fullMsg BYTE "Sorry! Maximum item limit reached.",0
emptyMsg BYTE "Please enter a valid item name.",0

notFoundMsg BYTE "Lost item not found!",0
foundMsg BYTE "Lost item found!",0

idLabel BYTE "Item ID: ",0
nameLabel BYTE "Item Name: ",0
categoryLabel BYTE "Category: ",0
locationLabel BYTE "Location: ",0

nameBuffer BYTE 30 DUP(0)
categoryBuffer BYTE 20 DUP(0)
locationBuffer BYTE 30 DUP(0)
searchBuffer BYTE 30 DUP(0)


.code


; ============================================================
; LOST ITEMS MENU
; ============================================================

LostMenu PROC STDCALL

MenuAgain:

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


    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET menuPrompt
    mov ebx, 17

    call LeftWrite

    call ReadInt


    cmp eax, 1
    je OptionRegister

    cmp eax, 2
    je OptionSearch

    cmp eax, 3
    je MenuExit


    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET invalidChoice
    mov ebx, 20

    call CenterWrite

    call PauseScreen

    jmp MenuAgain


OptionRegister:

    call RegisterLost
    call PauseScreen

    jmp MenuAgain


OptionSearch:

    call SearchLost
    call PauseScreen

    jmp MenuAgain


MenuExit:

    ret

LostMenu ENDP


; ============================================================
; REGISTER LOST ITEM
; ============================================================

RegisterLost PROC

    pushad

    call DrawScreenFrame

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET registerTitle
    mov ebx, 5

    call CenterWrite


    ; Check available storage

    mov eax, itemCount

    cmp eax, MAX_ITEMS
    jae ArrayFull


    ; Enter item name

    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET namePrompt
    mov ebx, 9

    call LeftWrite

    mov edx, OFFSET nameBuffer
    mov ecx, 29

    call ReadString


    cmp eax, 0
    je EmptyName


    ; Enter category

    mov edx, OFFSET categoryPrompt
    mov ebx, 12

    call LeftWrite

    mov edx, OFFSET categoryBuffer
    mov ecx, 19

    call ReadString


    ; Enter location

    mov edx, OFFSET locationPrompt
    mov ebx, 15

    call LeftWrite

    mov edx, OFFSET locationBuffer
    mov ecx, 29

    call ReadString


    ; Calculate record address

    mov eax, itemCount
    imul eax, SIZEOF Item

    lea ebx, items[eax]


    ; Store unique ID

    mov eax, nextItemID

    mov DWORD PTR [ebx], eax


    ; Store item name

    lea esi, nameBuffer
    lea edi, [ebx+4]

    mov ecx, 30

    cld
    rep movsb


    ; Store category

    lea esi, categoryBuffer
    lea edi, [ebx+34]

    mov ecx, 20

    rep movsb


    ; Store location

    lea esi, locationBuffer
    lea edi, [ebx+54]

    mov ecx, 30

    rep movsb


    ; Set status to LOST

    mov DWORD PTR [ebx+84], STATUS_LOST


    ; Update counters

    inc itemCount
    inc nextItemID


    mov eax, 0Ah
    call SetTextColor

    mov edx, OFFSET successMsg
    mov ebx, 19

    call CenterWrite


    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET idMsg
    mov ebx, 20

    call LeftWrite

    mov eax, nextItemID
    dec eax

    call WriteDec

    jmp RegisterExit


ArrayFull:

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET fullMsg
    mov ebx, 15

    call CenterWrite

    jmp RegisterExit


EmptyName:

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET emptyMsg
    mov ebx, 19

    call CenterWrite


RegisterExit:

    popad
    ret

RegisterLost ENDP


; ============================================================
; SEARCH LOST ITEM
; CASE-INSENSITIVE SEARCH
; ============================================================

SearchLost PROC

    pushad

    call DrawScreenFrame

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET searchTitle
    mov ebx, 5

    call CenterWrite


    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET searchPrompt
    mov ebx, 9

    call LeftWrite

    mov edx, OFFSET searchBuffer
    mov ecx, 29

    call ReadString


    cmp eax, 0
    je SearchNotFound


    mov ecx, itemCount
    lea esi, items


SearchLoop:

    cmp ecx, 0
    je SearchNotFound


    ; Only search LOST records

    cmp DWORD PTR [esi+84], STATUS_LOST
    jne NextRecord


    xor ebx, ebx


CompareLoop:

    mov al, BYTE PTR [esi+ebx+4]
    mov dl, BYTE PTR searchBuffer[ebx]


    cmp al, 0
    je CheckEnd


    cmp dl, 0
    je NextRecord


    ; Convert stored uppercase to lowercase

    cmp al, 'A'
    jb StoredReady

    cmp al, 'Z'
    ja StoredReady

    add al, 32


StoredReady:

    ; Convert search uppercase to lowercase

    cmp dl, 'A'
    jb SearchReady

    cmp dl, 'Z'
    ja SearchReady

    add dl, 32


SearchReady:

    cmp al, dl
    jne NextRecord

    inc ebx

    cmp ebx, 30
    jb CompareLoop

    jmp NextRecord


CheckEnd:

    cmp dl, 0
    je ItemFound

    jmp NextRecord


NextRecord:

    add esi, SIZEOF Item

    dec ecx

    jmp SearchLoop


ItemFound:

    mov eax, 0Ah
    call SetTextColor

    mov edx, OFFSET foundMsg
    mov ebx, 13

    call CenterWrite


    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET idLabel
    mov ebx, 15

    call LeftWrite

    mov eax, DWORD PTR [esi]
    call WriteDec


    mov edx, OFFSET nameLabel
    mov ebx, 16

    call LeftWrite

    lea edx, [esi+4]
    call WriteString


    mov edx, OFFSET categoryLabel
    mov ebx, 17

    call LeftWrite

    lea edx, [esi+34]
    call WriteString


    mov edx, OFFSET locationLabel
    mov ebx, 18

    call LeftWrite

    lea edx, [esi+54]
    call WriteString

    jmp SearchExit


SearchNotFound:

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET notFoundMsg
    mov ebx, 15

    call CenterWrite


SearchExit:

    popad
    ret

SearchLost ENDP

END