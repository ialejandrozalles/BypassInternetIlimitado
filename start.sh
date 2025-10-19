#!/bin/bash
# ============================================================
#  Administrador de TTL en Linux
#  Equivalente al cambio de DefaultTTL en el registro de Windows
#  Autor: Izai Alejandro Zalles Merino
# ============================================================

DEFAULT_TTL=64  # Valor típico por defecto en Linux
CONFIG_FILE="/etc/sysctl.conf"

# Verifica si se ejecuta como root
if [ "$EUID" -ne 0 ]; then
  echo "❌ Este script requiere permisos de root. Usa: sudo $0"
  exit 1
fi

# Función: mostrar valor actual
ver_ttl_actual() {
  ACTUAL=$(cat /proc/sys/net/ipv4/ip_default_ttl)
  echo "🟢 TTL actual: $ACTUAL"
}

# Función: cambiar el TTL
cambiar_ttl() {
  read -p "Ingrese el nuevo valor de TTL: " NUEVO_TTL
  if [[ ! "$NUEVO_TTL" =~ ^[0-9]+$ ]]; then
    echo "❌ Valor inválido. Debe ser un número entero."
    return
  fi

  echo "Cambiando TTL temporalmente a $NUEVO_TTL..."
  sysctl -w net.ipv4.ip_default_ttl=$NUEVO_TTL >/dev/null

  # Actualizar sysctl.conf
  if grep -q "net.ipv4.ip_default_ttl" "$CONFIG_FILE"; then
      sed -i "s/^net\.ipv4\.ip_default_ttl.*/net.ipv4.ip_default_ttl=$NUEVO_TTL/" "$CONFIG_FILE"
  else
      echo "net.ipv4.ip_default_ttl=$NUEVO_TTL" >> "$CONFIG_FILE"
  fi

  sysctl -p >/dev/null
  echo "✅ TTL cambiado exitosamente a $NUEVO_TTL"
}

# Función: restaurar valor por defecto
restaurar_ttl() {
  echo "Restaurando TTL por defecto ($DEFAULT_TTL)..."
  sysctl -w net.ipv4.ip_default_ttl=$DEFAULT_TTL >/dev/null

  if grep -q "net.ipv4.ip_default_ttl" "$CONFIG_FILE"; then
      sed -i "s/^net\.ipv4\.ip_default_ttl.*/net.ipv4.ip_default_ttl=$DEFAULT_TTL/" "$CONFIG_FILE"
  else
      echo "net.ipv4.ip_default_ttl=$DEFAULT_TTL" >> "$CONFIG_FILE"
  fi

  sysctl -p >/dev/null
  echo "🔄 TTL restaurado al valor predeterminado ($DEFAULT_TTL)."
}

# Función: verificar persistencia
verificar_persistencia() {
  echo "🧩 Verificando persistencia en $CONFIG_FILE..."
  grep "net.ipv4.ip_default_ttl" "$CONFIG_FILE" || echo "⚠️ No hay valor configurado en $CONFIG_FILE"
  echo "TTL actual del kernel: $(cat /proc/sys/net/ipv4/ip_default_ttl)"
}

# Menú principal
while true; do
  echo -e "\n=============================="
  echo "   🛠️  GESTOR DE TTL (Linux)"
  echo "=============================="
  echo "1️⃣  Ver TTL actual"
  echo "2️⃣  Cambiar TTL"
  echo "3️⃣  Restaurar TTL por defecto"
  echo "4️⃣  Verificar configuración persistente"
  echo "5️⃣  Salir"
  echo "=============================="
  read -p "Seleccione una opción: " OPCION

  case $OPCION in
    1) ver_ttl_actual ;;
    2) cambiar_ttl ;;
    3) restaurar_ttl ;;
    4) verificar_persistencia ;;
    5) echo "👋 Saliendo..."; exit 0 ;;
    *) echo "❌ Opción no válida." ;;
  esac
done

