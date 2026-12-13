; ============================================================
; FINDIT - MAIN PROGRAM
; ============================================================

INCLUDE Irvine32.inc
INCLUDE Common.inc

EXTERN C AdminLogin:PROC

DrawLoadingScreen PROTO STDCALL
DrawMainMenu PROTO STDCALL
DrawInvalidChoice PROTO STDCALL
DrawExitScreen PROTO STDCALL
PauseScreen PROTO STDCALL

LostMenu PROTO STDCALL
FoundMenu PROTO STDCALL

SaveRecords PROTO STDCALL
LoadRecords PROTO STDCALL
ShowReport PROTO STDCALL

.code

main PROC STDCALL

    call DrawLoadingScreen

    call AdminLogin

    cmp eax, 1
    jne ProgramExit

    call MainMenu

ProgramExit:

    exit

main ENDP


; ============================================================
; MAIN MENU
; ============================================================

MainMenu PROC STDCALL

MenuStart:

    call DrawMainMenu

    call ReadInt

    cmp eax, 1
    je OpenLost

    cmp eax, 2
    je OpenFound

    cmp eax, 3
    je OpenSave

    cmp eax, 4
    je OpenLoad

    cmp eax, 5
    je OpenReport

    cmp eax, 6
    je MenuExit

    jmp InvalidChoice


OpenLost:

    call LostMenu
    jmp MenuStart


OpenFound:

    call FoundMenu
    jmp MenuStart


OpenSave:

    call SaveRecords
    call PauseScreen
    jmp MenuStart


OpenLoad:

    call LoadRecords
    call PauseScreen
    jmp MenuStart


OpenReport:

    call ShowReport
    call PauseScreen
    jmp MenuStart


InvalidChoice:

    call DrawInvalidChoice
    call PauseScreen
    jmp MenuStart


MenuExit:

    call DrawExitScreen
    call PauseScreen

    ret

MainMenu ENDP

END main