; FindIt - Common Definitions
; Shared by all 4 members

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

; Shared data
.data
items       Item MAX_ITEMS DUP(<>)
itemCount   DWORD 0
nextItemID  DWORD 1