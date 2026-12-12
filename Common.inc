; ============================================================
; FINDIT - COMMON DEFINITIONS
; ============================================================

MAX_ITEMS = 100

; Item status codes
STATUS_LOST      = 1
STATUS_FOUND     = 2
STATUS_RETURNED  = 3

; Item record structure
Item STRUCT
    itemID       DWORD ?
    itemName     BYTE 30 DUP(0)
    category     BYTE 20 DUP(0)
    location     BYTE 30 DUP(0)
    status       DWORD ?
Item ENDS