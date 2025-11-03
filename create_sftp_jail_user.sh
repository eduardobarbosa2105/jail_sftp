#!/bin/bash
#
# Script: criar_usuario_jail.sh
# Objetivo: Criar um usuário SFTP enjaulado (chroot jail) dentro de /var/coleta/<contrato>
# O usuário terá acesso apenas ao diretório /uploads com permissão de escrita.
# Autor: Inteligix
# Data: 2025-10-14
#

# === Entrada de dados ===
read -p "Informe o nome do contrato: " contrato
read -p "Informe o nome do usuário SFTP: " usuario
read -s -p "Digite a senha para $usuario: " senha
echo
read -s -p "Confirme a senha: " senha_confirm
echo

# === Validação de senha ===
if [ "$senha" != "$senha_confirm" ]; then
  echo "As senhas não coincidem. Abortando."
  exit 1
fi

# === Variáveis de ambiente ===
BASE_DIR="/var/coleta/$contrato"
UPLOADS_DIR="$BASE_DIR/uploads"
GRUPO="sftpusers"

# === Criação da estrutura de diretórios ===
echo ">>> Criando estrutura de diretórios..."
mkdir -p "$UPLOADS_DIR"

# === Criação do grupo (caso não exista) ===
if ! getent group "$GRUPO" >/dev/null; then
  echo ">>> Criando grupo $GRUPO..."
  groupadd "$GRUPO"
fi

# === Criação do usuário ===
echo ">>> Criando usuário $usuario..."
useradd -d "$BASE_DIR" -s /sbin/nologin -g "$GRUPO" "$usuario"
echo "$usuario:$senha" | chpasswd

# === Permissões do diretório base ===
echo ">>> Ajustando permissões..."
chown root:root "$BASE_DIR"
chmod 755 "$BASE_DIR"

# === Permissões do diretório uploads ===
chown "$usuario":"$GRUPO" "$UPLOADS_DIR"
chmod 755 "$UPLOADS_DIR"
