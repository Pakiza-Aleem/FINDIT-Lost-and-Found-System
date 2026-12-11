; ============================================================
; FINDIT - ADMIN LOGIN
; ============================================================

INCLUDE Irvine32.inc

DrawScreenFrame PROTO STDCALL

.data

authTitle      BYTE "ADMIN LOGIN",0
idPrompt       BYTE "Enter Admin ID: ",0
passPrompt     BYTE "Enter Password: ",0
loginSuccess   BYTE "Login Successful!",0
loginFailedMsg BYTE "Invalid ID or Password!",0
attemptMsg     BYTE "Remaining Attempts: ",0
accessDenied   BYTE "Access Denied. Program Closing.",0

correctID      DWORD 1001
correctPass    DWORD 1234
adminID        DWORD ?
adminPass      DWORD ?
attempts       DWORD ?

.code

PUBLIC AdminLogin

; ============================================================
; CENTER TEXT
; EDX = STRING ADDRESS
; EBX = SCREEN ROW
; ============================================================

CenterAuth PROC STDCALL

    pushad

    mov esi, edx
    mov edi, ebx
    xor ecx, ecx

CountAuthCharacters:

    cmp BYTE PTR [esi+ecx], 0
    je CalculateAuthPosition

    inc ecx
    jmp CountAuthCharacters

CalculateAuthPosition:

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

CenterAuth ENDP


; ============================================================
; LEFT ALIGNED AUTHENTICATION TEXT
; EDX = STRING ADDRESS
; EBX = SCREEN ROW
; ============================================================

AuthLeft PROC STDCALL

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

AuthLeft ENDP


; ============================================================
; ADMIN LOGIN
; Returns EAX = 1 if successful, EAX = 0 if blocked.
; ============================================================

AdminLogin PROC C

    mov attempts, 3

LoginAgain:

    ; Draw the same application frame and theme.
    call DrawScreenFrame

    ; Heading.
    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET authTitle
    mov ebx, 8
    call CenterAuth

    ; Admin ID prompt.
    mov eax, 0Fh
    call SetTextColor

    mov edx, OFFSET idPrompt
    mov ebx, 13
    call AuthLeft

    call ReadInt
    mov adminID, eax

    ; Password prompt.
    mov edx, OFFSET passPrompt
    mov ebx, 16
    call AuthLeft

    call ReadInt
    mov adminPass, eax

    ; Check ID.
    mov eax, adminID
    cmp eax, correctID
    jne LoginFailedLabel

    ; Check password.
    mov eax, adminPass
    cmp eax, correctPass
    jne LoginFailedLabel

    ; Successful login.
    mov eax, 0Ah
    call SetTextColor

    mov edx, OFFSET loginSuccess
    mov ebx, 20
    call CenterAuth

    mov eax, 1000
    call Delay

    mov eax, 1
    ret


; ---------------- FAILED LOGIN ----------------

LoginFailedLabel:

    dec attempts

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET loginFailedMsg
    mov ebx, 19
    call CenterAuth

    cmp attempts, 0
    je LoginBlocked

    ; Display remaining attempts.
    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET attemptMsg
    mov ebx, 21
    call AuthLeft

    mov eax, attempts
    call WriteDec

    mov eax, 1500
    call Delay

    jmp LoginAgain


; ---------------- ACCESS DENIED ----------------

LoginBlocked:

    mov eax, 0Ch
    call SetTextColor

    mov edx, OFFSET accessDenied
    mov ebx, 21
    call CenterAuth

    mov eax, 2000
    call Delay

    mov eax, 0
    ret

AdminLogin ENDP

END
