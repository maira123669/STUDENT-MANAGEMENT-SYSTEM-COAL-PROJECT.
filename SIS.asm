; =============================================================================
; DR. A. Q. KHAN INSTITUTE OF COMPUTER SCIENCES & INFORMATION TECHNOLOGY (KICSIT)
; DEPARTMENT OF COMPUTER SCIENCE
; COURSE: COMPUTER ORGANIZATION AND ASSEMBLY LANGUAGE (COAL LAB)
; COMPLEX COMPUTING PROBLEM: STUDENT INFORMATION SYSTEM (SIS)
;
; FILE COMPATIBILITY: 100% NASM COMPATIBLE (NO DUP KEYWORDS USED)
; TARGET ARCHITECTURE: 16-BIT INTEL 8086 (COM EXECUTION FORMAT VIA DOSBOX / EMU8086)
; =============================================================================

org 100h

section .data
    ; =========================================================================
    ; USER INTERFACE STRINGS, APP BANNERS AND UTILITY PROMPTS
    ; =========================================================================
    msg_title      db 10,13,"==================================================================",10,13
                   db "       STUDENT INFORMATION SYSTEM (SIS) - KICSIT CAMPUS           ",10,13
                   db "==================================================================",10,13,"$"
                   
    msg_menu       db 10,13,"  1. Display All Registered Student Records"
                   db 10,13,"  2. Admit New Student Record (Dynamic Input)"
                   db 10,13,"  3. Target Search Student by Unique Registration ID"
                   db 10,13,"  4. View Medical History, Fitness & Disability Ledger Partition"
                   db 10,13,"  5. View Tuition Fees, Attendance & Academic Performance Summary"
                   db 10,13,"  6. Safely Terminate Application Engine"
                   db 10,13,10,13,"[>] Select operational menu routine flag (1-6): $"
                   
    msg_id_prompt  db 10,13,"[Input] Enter 2-Digit Student Academic ID (e.g., 03): $"
    msg_name_prom  db 10,13,"[Input] Enter Student Alpha Name (Exactly 8 characters): $"
    msg_status_pr  db 10,13,"[Input] Enter Status Code (1: Studying, 2: Left, 3: Graduated): $"
    msg_fee_prom   db 10,13,"[Input] Enter Fiscal Billing State (1: Fully Paid, 2: Dues Pending): $"
    msg_att_prom   db 10,13,"[Input] Enter Verified Term Attendance (2 Digits, e.g., 85): $"
    msg_marks_prom db 10,13,"[Input] Enter Cumulative Lab Exam Marks (2 Digits, e.g., 94): $"
    msg_hlth_prom  db 10,13,"[Input] Enter Clinical Profile Category (1: Medical Fit, 2: Special Track): $"
    
    msg_not_found  db 10,13,"[System Error] Target registration ID vector not found in system memory!$"
    msg_success    db 10,13,"[Success] Academic record successfully written to database stack location.$"
    msg_full       db 10,13,"[Memory Full] Structural array allocation exhausted! Overwrite blocked.$"
    
    ; =========================================================================
    ; REPORT SEGMENT DATA TABLE HEADERS (EXACT 80-COLUMN POSITION MAPPED)
    ; =========================================================================
    hdr_main       db 10,13,"ID    NAME        STATUS       TUITION       ATTENDANCE   MARKS   HEALTH",10,13
                   db "--------------------------------------------------------------------------------",10,13,"$"
                   
    hdr_health     db 10,13,"ID    NAME        CLINICAL CLASSIFICATION STATUS",10,13
                   db "--------------------------------------------------------------------------------",10,13,"$"
                   
    hdr_finance    db 10,13,"ID    NAME        ATTENDANCE   MARKS    FINANCIAL STATUS",10,13
                   db "--------------------------------------------------------------------------------",10,13,"$"

    ; =========================================================================
    ; DATA DICTIONARY ALPHANUMERIC STRING METADATA
    ; =========================================================================
    str_active     db "Studying$"
    str_left       db "Left Track$"
    str_grad       db "Graduated$"
    str_paid       db "Fully Paid$"
    str_unpaid     db "Dues Pending$"
    str_fit        db "Medical Fit$"
    str_disabled   db "Special Track$"
    newline        db 10,13,"$"

    ; =========================================================================
    ; MAIN DATABASE STRUCTURAL MATRIX ARRAY (PRE-LOADED RECORD DATA SEGMENT)
    ; Layout mapping metrics per item row block = Exactly 20 Bytes
    ; =========================================================================
    student_db:
    db "01", "Maira   ", 1, 1, "85", "92", 1, 0,0,0
    db "02", "Warda   ", 1, 1, "92", "88", 1, 0,0,0
    db "03", "Draksha ", 1, 2, "78", "81", 1, 0,0,0
    db "04", "Fiza    ", 1, 1, "90", "95", 2, 0,0,0
    db "05", "Ahmed   ", 2, 2, "45", "50", 1, 0,0,0
    db "06", "Ali     ", 1, 1, "88", "76", 1, 0,0,0
    db "07", "Zainab  ", 3, 1, "95", "89", 1, 0,0,0
    db "08", "Hamza   ", 1, 2, "60", "65", 1, 0,0,0
    db "09", "Sana    ", 1, 1, "89", "91", 2, 0,0,0
    db "10", "Bilal   ", 3, 1, "98", "94", 1, 0,0,0    ;last 0,0,0 because make indexing easy ,keep record size fixed,prevent garbage memory issues,resverse future space
    
    times 20 db 0 
    times 20 db 0 
    times 20 db 0 
    times 20 db 0 
    times 20 db 0 
    times 20 db 0 
    times 20 db 0 
    times 20 db 0 
    times 20 db 0 
    times 20 db 0 

    max_records    dw 20             ;size is 20 bytes so max size 20 bytes
    current_count  dw 10
    record_size    dw 20

section .bss   ; don,t have an initial value ,will be filled during program execution
    search_id      resb 2   ;store id you wnat to search
    temp_storage   resb 4   ;temporary spaces to do small calculation or hold data
    current_row    resb 1    ;tell which student no you currently in loop
; this are just extra memory boxes used during searching and looping in your program
section .text
; =============================================================================
; EXECUTION ENTRY POINT VECTORS
; =============================================================================
start:
    mov ax, cs              ;take the memory segment where program is stored
    mov ds, ax              ;now my data is in same area as my code [so variable is access easily]
    mov es, ax              ;extra segment also point to same memory area[use for string operation and copying]
    cld                            ;clear direction flag [string operation move forward in the memory](form low address to high address )
; if cld is set si and di will  move in 0-1-2-3
main_menu:
    mov dx, msg_title
    mov ah, 09h
    int 21h
    
    mov dx, msg_menu
    mov ah, 09h
    int 21h
    
    mov ah, 01h        ; take user choice 
    int 21h
    mov bl, al             
    
    mov dx, newline
    mov ah, 09h
    int 21h
    
    cmp bl, '1'           
    je near call_display_all
    cmp bl, '2'
    je near call_add_record
    cmp bl, '3'
    je near call_search
    cmp bl, '4'
    je near call_view_health
    cmp bl, '5'
    je near call_view_finance
    cmp bl, '6'
    je near exit_program
    
    jmp main_menu

call_display_all:  
    call display_all_records   
    jmp main_menu

call_add_record:   
    call add_student_record    
    jmp main_menu

call_search:       
    call search_student        
    jmp main_menu

call_view_health:  
    call view_health_records   
    jmp main_menu

call_view_finance: 
    call view_finance_records  
    jmp main_menu

exit_program:
    mov ax, 4C00h          
    int 21h

; =============================================================================
; HELPER: Fetch current screen row from BIOS to align layout steps dynamically
; =============================================================================
sync_row_tracking:    ;[where my cursor right on the screen(Bios reply dh=row no lines and dl =columnn number position)]this get the current cursor position using bios intreeupt 10h 
    mov ah, 03h
    mov bh, 0
    int 10h
    mov [current_row], dh    ;it save row no
    ret
; without this your program may overwrite text ,you lose track of screen position(clean output +no overlapping text+easy menu+table printing)


; =============================================================================
; SUBROUTINE: Display All Registered Student Records Master Table
; =============================================================================
display_all_records:            ;print table header
    mov dx, hdr_main
    mov ah, 09h
    int 21h
    
    mov cx, [current_count]          ;if no student -->stop if exit --> continue
    cmp cx, 0
    jne .process_display_block
    ret                     
    
.process_display_block:
    mov si, student_db      ;si point first record in database

.loop_records:                 ;print one row,move to next student,Repeat until all are printed
    push cx                 
    call print_student_line
    add si, [record_size]   
    pop cx                  
    dec cx                  
    jnz .loop_records
    ret

; =============================================================================
; SUBROUTINE: Print a Single Student Row Mapped onto Coordinate Columns
; =============================================================================
print_student_line:        ;print one student in columns
    call sync_row_tracking         ;get current screen row so each student print on new line

    ; ---- Column 0: Print ID (Col 0) ----
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 0   ;move  cursor to colum 0
    int 10h
    
    mov ah, 02h  ;print id
    mov dl, [si]
    int 21h
    mov dl, [si+1]
    int 21h
    
    ; ---- Column 1: Print Name (Col 6) ----
    mov ah, 02h      ;print name
    mov bh, 0
    mov dh, [current_row]
    mov dl, 6  ;move cursor to column 6 (space after id)
    int 10h
    
    mov cx, 8  ;print 8 character of name
    mov di, si
    add di, 2               
.p_name_loop:
    mov dl, [di]
    mov ah, 02h
    int 21h
    inc di
    loop .p_name_loop
    
    ; ---- Column 2: Print Status (Col 18) ----
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 18          ;move cursor to column 18
    int 10h
    
    mov al, [si+10]                ;read status value active or left  else graduate
    cmp al, 1
    je .p_active          ;choose correct text 
    cmp al, 2                ;str_active,str_left,str_grad
    je .p_left
    mov si, si              ; NOP variant preservation
    mov bx, str_grad
    jmp .disp_status
.p_active:
    mov bx, str_active
    jmp .disp_status
.p_left:
    mov bx, str_left
.disp_status:
    call print_bx_string            ;print status word
    
    ; ---- Column 3: Print Tuition Fees (Col 31) ----
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 31 ;move cursor to column 31
    int 10h
    
    mov al, [si+11]  ;if value 1 paid else dues
    cmp al, 1
    je .p_paid
    mov bx, str_unpaid
    jmp .disp_fee
.p_paid:
    mov bx, str_paid
.disp_fee:
    call print_bx_string   ;shows student status and text on screen
    
    ; ---- Column 4: Print Attendance (Col 45) ----
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 45
    int 10h
    
    mov ah, 02h
    mov dl, [si+12]
    int 21h
    mov dl, [si+13]
    int 21h
    mov dl, '%'        ;print two digits +percentage sign
    int 21h

    ; ---- Column 5: Print Marks (Col 58) ----
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 58    ;move cursor to column 58
    int 10h
    
    mov ah, 02h
    mov dl, [si+14]
    int 21h
    mov dl, [si+15]    ;just two digits marks
    int 21h
    
    ; ---- Column 6: Print Health Status (Col 66) ----
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 66
    int 10h
    
    mov al, [si+16]
    cmp al, 1            ;if 1 fit else disabled
    je .p_fit
    mov bx, str_disabled
    jmp .disp_health
.p_fit:
    mov bx, str_fit
.disp_health:
    call print_bx_string
    
    mov dx, newline          ;after finishing one student: Move to next line ,,so next student prints below
    mov ah, 09h
    int 21h
    ret

; =============================================================================
; UTILITY: Safe string printing from BX register source pointer without breaking DX
; =============================================================================
print_bx_string:    ;it print string whose address is in BX
; This function prints full words stored in memory so the program can display readable status like paid,active or fit instead of numbers
    push si            ;save SI (so we don,t lose current data position)
    mov si, bx  ;BX contains string address-->move it into SI
.loop_char:
    mov dl, [si]  ;take one charcter from string
    cmp dl, '$'  ;end of dos string safety end
    je .done_bx
    cmp dl, 0
    je .done_bx
    mov ah, 02h       ;print character on screen 
    int 21h
    inc si           ;move to next character
    jmp .loop_char
.done_bx:
    pop si
    ret

; =============================================================================
; SUBROUTINE: Add New Student Record Segment (User Admission Stream Engine)
; =============================================================================
add_student_record:       ;add new student in memory

    mov ax, [current_count]   ;if database is full stop
    cmp ax, [max_records]
    jae near .db_full       
    
    mov dx, [record_size]
    mul dx                  ;find position in array
    mov si, student_db    ;go to next empty student slot
    add si, ax              
    
    ; ---- Action 1: ID String ----
    mov dx, msg_id_prompt
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h                 
    mov [si], al       ;read two characters
    mov ah, 01h
    int 21h                 
    mov [si+1], al
    
    ; ---- Action 2: Character Name Streams ----
    mov dx, msg_name_prom
    mov ah, 09h
    int 21h
    
    mov cx, 8
    mov di, si
    add di, 2               
.read_name_loop:
    mov ah, 01h
    int 21h
    cmp al, 13              
    je .pad_name         ;keep table aligned
    mov [di], al
    inc di
    loop .read_name_loop
    jmp .get_status

.pad_name:
    mov byte [di], ' '
    inc di
    loop .pad_name

.get_status:
    ; ---- Action 3: Academic Status Registry ----
    mov dx, msg_status_pr
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    sub al, '0'             
    mov [si+10], al           ;active or left
    
    ; ---- Action 4: Accounting Fee Balance Mapping ----
    mov dx, msg_fee_prom
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    sub al, '0'
    mov [si+11], al         ;paid or unpaid 
    
    ; ---- Action 5: Attendance Tracking Metrics ----
    mov dx, msg_att_prom
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    mov [si+12], al
    mov ah, 01h
    int 21h
    mov [si+13], al
    
    ; ---- Action 6: Performance Exam Marks ----
    mov dx, msg_marks_prom       ;display message
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    mov [si+14], al         ;read first student and store it at si+14
    mov ah, 01h
    int 21h
    mov [si+15], al      ;read and store second character like 92
    
    ; ---- Action 7: Health Classification Parameter Flag ----
    mov dx, msg_hlth_prom
    mov ah, 09h
    int 21h
    mov ah, 01h
    int 21h
    sub al, '0'       ;convert ASCII to number and save
    mov [si+16], al  ;store it in [si+16]
    
    mov dx, newline              ;move cursor to next line
    mov ah, 09h                
    int 21h

    inc word [current_count]   ;one student has been added
    mov dx, msg_success   
    mov ah, 09h
    int 21h
    ret     ;go back to calling program menu
    
.db_full:              ;This section run when  CURRENT_COUNT>=max_records
    mov dx, msg_full
    mov ah, 09h
    int 21h
    ret           ;return to menu

; =============================================================================
; SUBROUTINE: Target Search Student By Registration ID Vector
; =============================================================================
search_student:          ;search for student
    mov dx, msg_id_prompt
    mov ah, 09h
    int 21h
    
    mov ah, 01h         ;enter ID OF STUDENT
    int 21h
    mov [search_id], al
    mov ah, 01h
    int 21h
    mov [search_id+1], al
    
    mov cx, [current_count]
    cmp cx, 0
    je .not_found_bridge    
    mov si, student_db        ;point to first student record

.search_loop:
    mov al, [si]               ;COMPARE  first digit ID
    mov bl, [search_id]
    cmp al, bl
    jne .next_record
    
    mov al, [si+1]
    mov bl, [search_id+1]  ;COMPARE second digit ID
    cmp al, bl
    je near .found          

.next_record:
    add si, [record_size]   ;if not matched move to next student record
    dec cx
    jnz .search_loop        ;keep checking until found
    
.not_found_bridge:
    mov dx, msg_not_found
    mov ah, 09h
    int 21h
    ret

.found:
    mov dx, hdr_main
    mov ah, 09h
    int 21h
    call print_student_line  ;display full  record of that student
    ret

; =============================================================================
; SUBROUTINE: View Medical History, Fitness & Disability Ledger Partition
; =============================================================================
view_health_records:    ;this function display the health record table of all students
    mov dx, hdr_health
    mov ah, 09h
    int 21h
    
    mov cx, [current_count]         ;if no student record present then return
    cmp cx, 0
    jne .process_health_segment
    ret

.process_health_segment:
    mov si, student_db                    ;point to first student record

.health_loop:           ;process one student at a time
    push cx
    call sync_row_tracking
    
    ; ID Column
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 0
    int 10h
    
    mov ah, 02h
    mov dl, [si]
    int 21h
    mov dl, [si+1]
    int 21h
    
    ; Name Column
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 6
    int 10h
    
    mov cx, 8
    mov di, si
    add di, 2
.p_name_h:
    mov dl, [di]
    mov ah, 02h
    int 21h
    inc di
    loop .p_name_h
    
    ; Health Status Column
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 18
    int 10h

    mov al, [si+16]      ;print health status fit or disable
    cmp al, 1
    je .fit_str
    mov bx, str_disabled
    jmp .print_h
.fit_str:
    mov bx, str_fit
.print_h:
    call print_bx_string
    
    mov dx, newline
    mov ah, 09h
    int 21h
    
    add si, [record_size]          ;go to next record
    pop cx
    dec cx
    jnz .health_loop     ;report until all student print
    ret  

; =============================================================================
; SUBROUTINE: View Tuition Fees, Attendance & Academic Performance Summary
; =============================================================================
view_finance_records:
;this display finance and acadmic information
    mov dx, hdr_finance             ;print finance header 
    mov ah, 09h
    int 21h
    
    mov cx, [current_count]        ;if no record exit ,return
    cmp cx, 0
    jne .process_finance_segment
    ret

.process_finance_segment:
    mov si, student_db     ;si point to first student record

.fin_loop:               ;process one student at a time
    push cx
    call sync_row_tracking
    
    ; ID Column
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 0
    int 10h
    
    mov ah, 02h
    mov dl, [si]
    int 21h
    mov dl, [si+1]
    int 21h
    
    ; Name Column
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 6          ;move cursor to column 6
    int 10h
    
    mov cx, 8
    mov di, si
    add di, 2
.p_name_f:
    mov dl, [di]
    mov ah, 02h
    int 21h
    inc di
    loop .p_name_f
    
    ; Attendance Column
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 18        ;move cursor to column 18
    int 10h
    
    mov ah, 02h
    mov dl, [si+12]          ;print attendance like 90%
    int 21h
    mov dl, [si+13]
    int 21h
    mov dl, '%'
    int 21h
    
    ; Marks Column
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 31
    int 10h

    mov ah, 02h            ;print marks like 89
    mov dl, [si+14]
    int 21h
    mov dl, [si+15]
    int 21h
    
    ; Finance Column
    mov ah, 02h
    mov bh, 0
    mov dh, [current_row]
    mov dl, 40
    int 10h

    mov al, [si+11]      ;check fee status paid or unpaid
    cmp al, 1
    je .f_paid
    mov bx, str_unpaid
    jmp .p_fin
.f_paid:
    mov bx, str_paid
.p_fin:
    call print_bx_string
    
    mov dx, newline
    mov ah, 09h
    int 21h
    
    add si, [record_size]    ;move to next record
    pop cx
    dec cx
    jnz .fin_loop
    ret             ;return to menu