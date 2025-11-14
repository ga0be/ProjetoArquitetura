#--------------------------------------------------------------------------------------------------------

# Questao2.asm - ProjetoBanco
# Grupo: Gabriel Paes Barreto Bandeira
# Cadeira: Arquitetura e Organização de Computadores - BBC UFRPE - 2025.2
# Professor: Vitor A Coutinho
#--------------------------------------------------------------------------------------------------------


.data

# Cliente: nome(30), cpf(12), conta(8), saldo(4), limite(4), divida(4), num_transacoes(4)
CLIENTE_SIZE:    .word 66    
MAX_CLIENTES:    .word 50
clientes:        .space 3300    

# Transação: tipo(1), valor(4), data(20), conta_destino(8)
TRANSACAO_SIZE:  .word 33       # 1+4+20+8 = 33 bytes
MAX_TRANSACOES:  .word 50
transacoes_debito:  .space 1650  # 50 * 33 = 1650 bytes
transacoes_credito: .space 1650

# Buffers e variáveis globais
input_buffer:    .space 256
output_buffer:   .space 256
conta_temp:      .space 12
cpf_temp:        .space 15
nome_temp:       .space 35
valor_temp:      .space 15

# Contadores
num_clientes:    .word 0
trans_deb_count: .word 0
trans_cred_count: .word 0

# Data e hora do sistema
data_hora:       .asciiz "01/01/2025 - 00:00:00"

# ==================== MENSAGENS DO SISTEMA ====================
banner:          .asciiz "\nBanco-Do-Gabriel>> "
msg_ok:          .asciiz "Comando executado com sucesso\n"
msg_erro:        .asciiz "Comando invalido\n"
msg_entrada:     .asciiz "Digite um comando: "

# Mensagens específicas
msg_cliente_cad: .asciiz "Cliente cadastrado com sucesso. Numero da conta "
msg_cpf_existe:  .asciiz "Ja existe conta neste CPF\n"
msg_conta_existe: .asciiz "Numero da conta ja em uso\n"
msg_cliente_inexistente: .asciiz "Falha: cliente inexistente\n"
msg_saldo_insuficiente: .asciiz "Falha: saldo insuficiente\n"
msg_limite_insuficiente: .asciiz "Falha: limite insuficiente\n"

# Comandos
cmd_cadastrar:   .asciiz "conta_cadastrar"
cmd_extrato_deb: .asciiz "debito_extrato"
cmd_extrato_cred: .asciiz "credito_extrato"
cmd_transf_deb:  .asciiz "transferir_debito"
cmd_transf_cred: .asciiz "transferir_credito"
cmd_pagar_fatura: .asciiz "pagar_fatura"
cmd_sacar:       .asciiz "sacar"
cmd_depositar:   .asciiz "depositar"
cmd_alterar_limite: .asciiz "alterar_limite"
cmd_fechar_conta: .asciiz "conta_fechar"
cmd_data_hora:   .asciiz "data_hora"
cmd_salvar:      .asciiz "salvar"
cmd_recarregar:  .asciiz "recarregar"
cmd_formatar:    .asciiz "formatar"

.text
.globl main

# ==================================================
# FUNÇÕES DO SISTEMA BANCÁRIO
# ==================================================

# -----------------------------------------------------------------
# calcular_digito_verificador: Calcula DV da conta
# -----------------------------------------------------------------
calcular_digito_verificador:
    li $v0, 0           # Inicializa soma
    li $t1, 2           # Peso inicial
    
    # Converte string para dígitos e calcula
    move $t0, $a0
calc_dv_loop:
    lb $t2, 0($t0)     
    beq $t2, $zero, calc_dv_fim  # Fim da string
    blt $t2, 48, calc_dv_proximo # Não é dígito
    bgt $t2, 57, calc_dv_proximo
    
    # É dígito - converte para número
    addi $t2, $t2, -48
    mul $t3, $t2, $t1   
    add $v0, $v0, $t3   # soma += (dígito * peso)
    
    addi $t1, $t1, 1    
calc_dv_proximo:
    addi $t0, $t0, 1
    j calc_dv_loop
    
calc_dv_fim:
    # Calcula resto por 11
    li $t0, 11
    div $v0, $t0
    mfhi $v0          
    
    jr $ra

# -----------------------------------------------------------------
# buscar_cliente_por_cpf: Encontra cliente pelo CPF
# -----------------------------------------------------------------
buscar_cliente_por_cpf:
    lw $t0, num_clientes
    li $t1, 0          
    li $t2, 0          
    
buscar_cpf_loop:
    bge $t1, $t0, buscar_cpf_nao_encontrado
    
    # Calcula endereço do CPF do cliente
    la $t3, clientes
    add $t3, $t3, $t2   
    addi $t3, $t3, 30   
    
    # Compara CPF
    move $a1, $t3
    jal strcmp
    beq $v0, $zero, buscar_cpf_encontrado
    
    addi $t1, $t1, 1    
    addi $t2, $t2, 66   
    j buscar_cpf_loop
    
buscar_cpf_encontrado:
    move $v0, $t2       
    jr $ra
    
buscar_cpf_nao_encontrado:
    li $v0, -1
    jr $ra

# -----------------------------------------------------------------
# buscar_cliente_por_conta: Encontra cliente pela conta
# -----------------------------------------------------------------
buscar_cliente_por_conta:
    lw $t0, num_clientes
    li $t1, 0           # índice
    li $t2, 0           # offset
    
buscar_conta_loop:
    bge $t1, $t0, buscar_conta_nao_encontrado
    
    # Calcula endereço da conta do cliente
    la $t3, clientes
    add $t3, $t3, $t2  
    addi $t3, $t3, 42  
    
    # Compara conta
    move $a1, $t3
    jal strcmp
    beq $v0, $zero, buscar_conta_encontrado
    
    addi $t1, $t1, 1    
    addi $t2, $t2, 66   
    j buscar_conta_loop
    
buscar_conta_encontrado:
    move $v0, $t2      
    jr $ra
    
buscar_conta_nao_encontrado:
    li $v0, -1
    jr $ra


adicionar_transacao_debito:
   
    jr $ra


adicionar_transacao_credito:
    
    jr $ra

comando_cadastrar:
    # Extrai CPF, conta e nome do input
  
    
    # Verifica se CPF já existe
    la $a0, cpf_temp
    jal buscar_cliente_por_cpf
    bgez $v0, cadastrar_cpf_existe
    
    # Verifica se conta já existe  
    la $a0, conta_temp
    jal buscar_cliente_por_conta
    bgez $v0, cadastrar_conta_existe
    
    # Calcula dígito verificador
    la $a0, conta_temp
    jal calcular_digito_verificador
    
    # Adiciona novo cliente
    lw $t0, num_clientes
    mul $t1, $t0, 66    
    la $t2, clientes
    add $t2, $t2, $t1   
    
    # Copia nome
    move $a0, $t2
    la $a1, nome_temp
    jal strcpy
    
    # Copia CPF 
    addi $a0, $t2, 30
    la $a1, cpf_temp
    jal strcpy
    
    # Copia conta 
    addi $a0, $t2, 42
    la $a1, conta_temp
    jal strcpy
    
    # Inicializa saldo, limite e dívida
    addi $t2, $t2, 50  
    sw $zero, 0($t2)    
    li $t3, 150000      
    sw $t3, 4($t2)      
    
    
    sw $zero, 8($t2)   

    lw $t0, num_clientes
    addi $t0, $t0, 1
    sw $t0, num_clientes
    

    la $a0, msg_cliente_cad
    li $v0, 4
    syscall
    
    la $a0, conta_temp
    li $v0, 4
    syscall
    
    li $a0, '-'
    li $v0, 11
    syscall
    
    
    move $a0, $v1
    li $v0, 1
    syscall
    
    li $a0, '\n'
    li $v0, 11
    syscall
    
    j comando_fim
    
cadastrar_cpf_existe:
    la $a0, msg_cpf_existe
    li $v0, 4
    syscall
    j comando_fim
    
cadastrar_conta_existe:
    la $a0, msg_conta_existe
    li $v0, 4
    syscall
    j comando_fim

# -----------------------------------------------------------------
# comando_extrato_debito: Implementa debito_extrato
# -----------------------------------------------------------------
comando_extrato_debito:
    
    la $a0, conta_temp
    jal buscar_cliente_por_conta
    bltz $v0, extrato_cliente_inexistente
    
   
    la $a0, msg_ok
    li $v0, 4
    syscall
    
    j comando_fim

comando_extrato_credito:
    j comando_fim

comando_transferir_debito:
    j comando_fim

comando_transferir_credito:
    j comando_fim

comando_pagar_fatura:
    j comando_fim

comando_sacar:
    j comando_fim

comando_depositar:
    j comando_fim

comando_alterar_limite:
    j comando_fim

comando_fechar_conta:
    j comando_fim

comando_data_hora:
    j comando_fim

comando_salvar:
    j comando_fim

comando_recarregar:
    j comando_fim

comando_formatar:
    j comando_fim

extrato_cliente_inexistente:
    la $a0, msg_cliente_inexistente
    li $v0, 4
    syscall
    j comando_fim

imprimir_banner:
    la $a0, banner
    li $v0, 4
    syscall
    jr $ra

ler_comando:
    la $a0, input_buffer
    li $a1, 255
    li $v0, 8
    syscall
    jr $ra

# -----------------------------------------------------------------
# processar_comando -- Identifica e executa comando
# -----------------------------------------------------------------
processar_comando:
    la $a0, input_buffer
    
 
    la $a1, cmd_cadastrar
    jal strcmp
    beq $v0, $zero, comando_cadastrar
    
    la $a1, cmd_extrato_deb
    jal strcmp
    beq $v0, $zero, comando_extrato_debito
    
    
    la $a1, cmd_extrato_cred
    jal strcmp
    beq $v0, $zero, comando_extrato_credito
        
  
    la $a0, msg_erro
    li $v0, 4
    syscall
    
comando_fim:
    jr $ra


main:
    
terminalFunc:
    jal imprimir_banner      
    jal ler_comando          
    jal processar_comando    
    j terminalFunc     

    
    li $v0, 10
    syscall

# ==================================================
# Bibliotecas
# ==================================================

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