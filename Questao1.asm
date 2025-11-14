# ------------------------------------------------------------------------------------------------------
# Questao1.asm - Bibliotecas de Strings 
# Grupo: Gabriel Paes Barreto Bandeira
# Cadeira: Arquitetura e Organização de Computadores - BBC UFRPE - 2025.2
# Professor: Vitor A Coutinho
#--------------------------------------------------------------------------------------------------------

.data
 str1: .asciiz "gab"
 str2: .asciiz "gal" 
 str3: .asciiz "teste"
 espaco: .space 50           

 .text
 .globl main               

# ------------------------------------------------------------------------------------------------------
# STRCPY - Copiar string
# ------------------------------------------------------------------------------------------------------

#-A)
strcpy:
    move $v0, $a0
    move $t0, $a0
    move $t1, $a1
strcpyFunc:
    lb $t2, 0($t1)
    sb $t2, 0($t0)
    beq $t2, $zero, strcpyFim
    addi $t0, $t0, 1
    addi $t1, $t1, 1
    j strcpyFunc
strcpyFim:
    jr $ra

# ------------------------------------------------------------------------------------------------------
# MEMCPY - Copiar memória  
# ------------------------------------------------------------------------------------------------------

#-B)
memcpy:
    move $v0, $a0
    move $t0, $a0
    move $t1, $a1
    move $t2, $a2
memcpyFunc:
    blez $t2, memcpyFim
    lb $t3, 0($t1)
    sb $t3, 0($t0)
    addi $t0, $t0, 1
    addi $t1, $t1, 1
    addi $t2, $t2, -1
    j memcpyFunc
memcpyFim:
    jr $ra

# ------------------------------------------------------------------------------------------------------
# STRCMP - Comparar strings
# -------------------------------------------------------------------------------------------------------


#-C)
strcmp:
    move $t0, $a0
    move $t1, $a1
strcmpFunc:
    lb $t2, 0($t0)
    lb $t3, 0($t1)
    bne $t2, $t3, strcmpDiferente
    beq $t2, $zero, strcmpIgual
    addi $t0, $t0, 1
    addi $t1, $t1, 1
    j strcmpFunc
strcmpDiferente:
    sub $v0, $t2, $t3
    jr $ra
strcmpIgual:
    li $v0, 0
    jr $ra

# ------------------------------------------------------------------------------------------------------
# STRNCMP - Compara até N caracteres
# ------------------------------------------------------------------------------------------------------

#-D)
strncmp:
    move $t0, $a0
    move $t1, $a1
    move $t4, $a2
    li $t5, 0
strncmpFunc:
    bge $t5, $t4, strncmpIgual
    lb $t2, 0($t0)
    lb $t3, 0($t1)
    bne $t2, $t3, strncmpDiferente
    beqz $t2, strncmpIgual
    addi $t0, $t0, 1
    addi $t1, $t1, 1
    addi $t5, $t5, 1
    j strncmpFunc
strncmpDiferente:
    sub $v0, $t2, $t3
    jr $ra
strncmpIgual:
    li $v0, 0
    jr $ra

# ------------------------------------------------------------------------------------------------------
# STRCAT - Concatena strings
# ------------------------------------------------------------------------------------------------------

#-E)
strcat:
    move $v0, $a0
    move $t0, $a0
strcatFim:
    lb $t1, 0($t0)
    beqz $t1, strcatCop
    addi $t0, $t0, 1
    j strcatFim
strcatCop:
    move $a0, $t0
    jal strcpy
    jr $ra


main:
    # Teste A) strcpy
    la $a0, espaco      
    jal strcpy
    
    # Teste B) memcpy
   la $a0, espaco
    la $a1, str1
    li $a2, 3           
    jal memcpy
   

    # Teste C) & d) strcmp & strncmp (strings iguais)
    la $a0, str1
    la $a1, str1
    jal strcmp

    # (strings diferentes)
    la $a0, str1
    la $a1, str2
    jal strcmp

    # (apenas primeiras letras iguais)
    la $a0, str1
    la $a1, str2
    li $a2, 2
    jal strncmp

    # Testar E) strcat
    la $a0, espaco       
    la $a1, str3
    jal strcat

    li $v0, 10
    syscall

