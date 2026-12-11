; ============================================================
; FINDIT - USER INTERFACE
; CLASSIC DARK THEME - BLACK, GOLD AND CREAM
; ============================================================

INCLUDE Irvine32.inc

; ============================================================
; PUBLIC PROCEDURES
; ============================================================

PUBLIC DrawScreenFrame
PUBLIC DrawLoadingScreen
PUBLIC DrawMainMenu
PUBLIC DrawInvalidChoice
PUBLIC DrawExitScreen
PUBLIC PauseScreen
PUBLIC DrawPendingScreen

.data

; 60 character horizontal frame.
borderLine BYTE "============================================================",0

; 58 spaces fill the inside of the panel.
boxFill BYTE "                                                          ",0

appName BYTE "F I N D I T",0
appSubtitle BYTE "LOST AND FOUND MANAGEMENT SYSTEM",0

loadingTitle BYTE "WELCOME TO FINDIT",0
loadingMsg BYTE "Initializing System",0
loadingDone BYTE "SYSTEM READY!",0

menuTitle BYTE "MAIN MENU",0

menu1 BYTE "[1]  Lost Items Menu",0
menu2 BYTE "[2]  Found Items Menu",0
menu3 BYTE "[3]  Match Lost and Found Items",0
menu4 BYTE "[4]  Save Records",0
menu5 BYTE "[5]  Load Records",0
menu6 BYTE "[6]  Mark Item as Returned",0
menu7 BYTE "[7]  Show Report",0
menu8 BYTE "[8]  Exit",0

choicePrompt BYTE "Enter your choice: ",0

invalidMsg BYTE "INVALID CHOICE! Please try again.",0
exitMsg BYTE "Thank you for using FINDIT!",0
pendingMsg BYTE "This module is not integrated yet.",0
pauseMsg BYTE "Press any key to continue...",0

.code


; ============================================================
; CENTER TEXT
; EDX = STRING ADDRESS
; EBX = SCREEN ROW
; ============================================================

CenterWrite PROC STDCALL

    pushad

    mov esi, edx
    mov edi, ebx
    xor ecx, ecx

CountCharacters:

    cmp BYTE PTR [esi+ecx], 0
    je CalculatePosition

    inc ecx
    jmp CountCharacters

CalculatePosition:

    mov eax, 80
    sub eax, ecx
    shr eax, 1

    mov dl, al
    mov eax, edi
    mov dh, al
    call Gotoxy

    mov edx, esi
    call WriteString

    popad
    ret

CenterWrite ENDP


; ============================================================
; LEFT ALIGNED TEXT
; EDX = STRING ADDRESS
; EBX = SCREEN ROW
; All menu options start at the same column.
; ============================================================

LeftWrite PROC STDCALL

    pushad

    mov esi, edx
    mov edi, ebx

    mov dl, 24
    mov eax, edi
    mov dh, al
    call Gotoxy

    mov edx, esi
    call WriteString

    popad
    ret

LeftWrite ENDP


; ============================================================
; DRAW COMMON SCREEN FRAME
; Uses black background, gold borders, and cream text.
; ============================================================

DrawScreenFrame PROC STDCALL

    pushad

    ; Clear screen using black background.
    mov eax, 0Fh
    call SetTextColor
    call Clrscr

    ; Fill panel interior with black background.
    mov eax, 00h
    call SetTextColor

    mov ebx, 3

FillBoxLoop:

    mov eax, ebx
    mov dh, al
    mov dl, 11
    call Gotoxy

    mov edx, OFFSET boxFill
    call WriteString

    inc ebx
    cmp ebx, 24
    jne FillBoxLoop

    ; Draw top and bottom borders in light cyan.
    mov eax, 0Eh
    call SetTextColor

    mov dl, 10
    mov dh, 2
    call Gotoxy

    mov edx, OFFSET borderLine
    call WriteString

    mov dl, 10
    mov dh, 24
    call Gotoxy

    mov edx, OFFSET borderLine
    call WriteString

    ; Draw left and right vertical borders.
    mov ebx, 3

FrameSideLoop:

    mov eax, ebx
    mov dh, al
    mov dl, 10
    call Gotoxy

    mov al, '|'
    call WriteChar

    mov eax, ebx
    mov dh, al
    mov dl, 69
    call Gotoxy

    mov al, '|'
    call WriteChar

    inc ebx
    cmp ebx, 24
    jne FrameSideLoop

    popad
    ret

DrawScreenFrame ENDP


; ============================================================
; PAUSE SCREEN
; ============================================================

PauseScreen PROC STDCALL

    mov eax, 08h
    call SetTextColor

    mov edx, OFFSET pauseMsg
    mov ebx, 22
    call CenterWrite

    call ReadChar
    ret

PauseScreen ENDP


; ============================================================
; LOADING SCREEN
; ============================================================

DrawLoadingScreen PROC STDCALL

    call DrawScreenFrame

    ; Application name.
    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET appName
    mov ebx, 7
    call CenterWrite

    ; Main heading.
    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET loadingTitle
    mov ebx, 10
    call CenterWrite

    ; Subtitle.
    mov eax, 08h
    call SetTextColor

    mov edx, OFFSET appSubtitle
    mov ebx, 12
    call CenterWrite

    ; Loading message.
    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET loadingMsg
    mov ebx, 15
    call CenterWrite

    ; Loading dots.
    mov dl, 38
    mov dh, 17
    call Gotoxy

    mov ecx, 3

LoadingLoop:

    mov eax, 600
    call Delay

    mov al, '.'
    call WriteChar

    loop LoadingLoop

    ; Ready message.
    mov eax, 0Ah
    call SetTextColor

    mov edx, OFFSET loadingDone
    mov ebx, 19
    call CenterWrite

    mov eax, 1000
    call Delay

    ret

DrawLoadingScreen ENDP


; ============================================================
; MAIN MENU UI
; ============================================================

DrawMainMenu PROC STDCALL

    call DrawScreenFrame

    ; Application name.
    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET appName
    mov ebx, 4
    call CenterWrite

    ; Subtitle.
    mov eax, 08h
    call SetTextColor

    mov edx, OFFSET appSubtitle
    mov ebx, 5
    call CenterWrite

    ; Menu heading.
    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET menuTitle
    mov ebx, 8
    call CenterWrite

    ; Menu options - same starting column.
    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET menu1
    mov ebx, 10
    call LeftWrite

    mov edx, OFFSET menu2
    mov ebx, 11
    call LeftWrite

    mov edx, OFFSET menu3
    mov ebx, 12
    call LeftWrite

    mov edx, OFFSET menu4
    mov ebx, 13
    call LeftWrite

    mov edx, OFFSET menu5
    mov ebx, 14
    call LeftWrite

    mov edx, OFFSET menu6
    mov ebx, 15
    call LeftWrite

    mov edx, OFFSET menu7
    mov ebx, 16
    call LeftWrite

    ; Exit option.
    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET menu8
    mov ebx, 17
    call LeftWrite

    ; Input prompt.
    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET choicePrompt
    mov ebx, 20
    call CenterWrite

    ret

DrawMainMenu ENDP


; ============================================================
; INVALID CHOICE
; ============================================================

DrawInvalidChoice PROC STDCALL

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET invalidMsg
    mov ebx, 19
    call CenterWrite

    ret

DrawInvalidChoice ENDP


; ============================================================
; EXIT SCREEN
; ============================================================

DrawExitScreen PROC STDCALL

    call DrawScreenFrame

    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET appName
    mov ebx, 8
    call CenterWrite

    mov eax, 0Ah
    call SetTextColor

    mov edx, OFFSET exitMsg
    mov ebx, 12
    call CenterWrite

    ret

DrawExitScreen ENDP


; ============================================================
; PENDING MODULE SCREEN
; ARGUMENT: TITLE ADDRESS
; Caller pushes one DWORD; this procedure uses RET 4.
; ============================================================

DrawPendingScreen PROC STDCALL

    push ebp
    mov ebp, esp

    pushad

    ; Get title address.
    mov esi, DWORD PTR [ebp+8]

    call DrawScreenFrame

    ; Module heading.
    mov eax, 0Eh
    call SetTextColor

    mov edx, esi
    mov ebx, 9
    call CenterWrite

    ; Pending message.
    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET pendingMsg
    mov ebx, 14
    call CenterWrite

    call PauseScreen

    popad

    mov esp, ebp
    pop ebp

    ret 4

DrawPendingScreen ENDP


; ============================================================
; END
; ============================================================

END
