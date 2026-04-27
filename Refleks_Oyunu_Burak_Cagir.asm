.model small
.stack 100h

.data
    msg_welcome db 'Burak Cagir Refleks Oyununa Hosgeldiniz!', 0Dh, 0Ah, '3 hata yaparsan eleneceksin. Basla!', 0Dh, 0Ah, '$'
    msg_char    db 0Dh, 0Ah, '>> Tusa Bas: ', '$'
    msg_error   db 0Dh, 0Ah, 'YANLIS! Hata sayisi: ', '$'
    msg_over    db 0Dh, 0Ah, 0Dh, 0Ah, '--- GAME OVER! ---', 0Dh, 0Ah, '$'
    msg_avg     db 'Ortalama Tepki Suresi (tick): ', '$'
    msg_no_score db 'Hic dogru basmadigin icin ortalama hesaplanamadi.', '$'
    
    target_char db ?
    errors      db 0
    total_ticks dw 0
    rounds      dw 0
    delay_val   dw 500  ; Baslangic gecikme suresi

.code
main proc
    ; Data segmentini baslat
    mov ax, @data
    mov ds, ax

    ; Karsilama mesaji
    lea dx, msg_welcome
    mov ah, 09h
    int 21h

game_loop:
    cmp errors, 3       ; 3 hata yapildi mi?
    je game_over

    ; 1. Rastgele Karakter Uret (A-Z arasi)
    mov ah, 00h         ; Sistem saatini oku
    int 1Ah             ; DX'te tick sayisi doner
    mov ax, dx
    xor ah, ah          ; AH'yi sifirliyoruz (Bolme tasmasini engellemek icin)
    and al, 01111111b   ; Basit mod alma
    mov cl, 26          ; DX bozulmasin diye CL kullaniyoruz
    div cl              ; AH = Kalan (0-25)
    add ah, 41h         ; 'A' karakteri ekle
    mov target_char, ah

    ; 2. Karakteri Ekrana Yaz
    lea dx, msg_char
    mov ah, 09h
    int 21h
    
    mov dl, target_char
    mov ah, 02h
    int 21h

    ; 3. Tepki Suresini Olcmeye Basla
    mov ah, 00h
    int 1Ah
    mov bx, dx          ; Baslangic tick'ini BX'e sakla

    ; 4. Kullanicidan Giris Bekle
    mov ah, 08h         ; Tusu gizli oku ki ekran kaymasin
    int 21h
    
    push ax             ; Girilen karakteri sakla
    
    ; Bitis tick'ini al
    mov ah, 00h
    int 1Ah
    sub dx, bx          ; DX = DX - BX (Gecen sure)
    
    pop ax              ; Girilen karakteri geri al
    
    ; Bastigimiz tusu ekranda gormek icin yazdiralim
    push ax
    push dx
    mov dl, al
    mov ah, 02h
    int 21h
    pop dx
    pop ax
    
    ; 5. Dogruluk Kontrolu
    cmp al, target_char
    jne wrong_key
    
    ; --- SADECE DOGRUYSA BURASI CALISIR ---
    add total_ticks, dx ; Sureyi sadece dogruysa ekle
    inc rounds          ; Tur sayisini sadece dogruysa artir
    
    ; Basariliysa zorlugu artir (bekleme suresini azalt)
    cmp delay_val, 50   ; Eksiye dusmesini engelle
    jle skip_delay
    sub delay_val, 30   ; Oyun zorlasin
skip_delay:
    jmp next_round

wrong_key:
    ; --- YANLISSA BURASI CALISIR ---
    inc errors
    lea dx, msg_error
    mov ah, 09h
    int 21h
    
    mov dl, errors
    add dl, 30h         ; ASCII'ye cevir
    mov ah, 02h
    int 21h

next_round:
    ; Kisa bir gecikme ekle
    mov cx, 000Fh
    mov dx, delay_val
    mov ah, 86h         ; BIOS gecikme fonksiyonu
    int 15h
    
    jmp game_loop

game_over:
    lea dx, msg_over
    mov ah, 09h
    int 21h
    
    ; Sifira bolme hatasini engelle
    cmp rounds, 0
    je no_score_print

    ; Ortalama Tepki Suresi Hesaplama
    lea dx, msg_avg
    mov ah, 09h
    int 21h
    
    mov ax, total_ticks
    xor dx, dx
    div rounds          ; AX = AX / Rounds
    
    ; Sonucu ekrana yazdir
    call print_num
    jmp exit_prog

no_score_print:
    lea dx, msg_no_score
    mov ah, 09h
    int 21h

exit_prog:
    mov ah, 4Ch
    int 21h
main endp

print_num proc
    push ax
    push bx
    push cx
    push dx
    mov bx, 10
    mov cx, 0
convert:
    xor dx, dx
    div bx
    push dx
    inc cx
    test ax, ax
    jnz convert
print_loop:
    pop dx
    add dl, 30h
    mov ah, 02h
    int 21h
    loop print_loop
    pop dx
    pop cx
    pop bx
    pop ax
    ret
print_num endp

end main