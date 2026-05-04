#!/bin/bash
# ==============================================================================
# StockPro Build Manager - Herramienta interactiva de compilación
# ==============================================================================

# Colores para la interfaz
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Limpiar pantalla
clear
echo -e "${CYAN}==============================================================================${NC}"
echo -e "${GREEN}                  📦 STOCKPRO BUILD MANAGER v1.0 ${NC}"
echo -e "${CYAN}==============================================================================${NC}"

# Función: Verificar progreso
check_progress() {
    LOG_FILE="$1/android/build.log"
    TOTAL_TASKS=650 # Aproximación para release completo

    if [ ! -f "$LOG_FILE" ]; then
        echo -e "${RED}Error: No se encontró el archivo de log en $LOG_FILE${NC}"
        echo -e "${YELLOW}Asegúrate de que la compilación esté corriendo y enviando la salida a este archivo.${NC}"
        return
    fi

    echo -e "\n${CYAN}[ Monitoreo en Tiempo Real ]${NC}"
    echo "Presiona Ctrl+C para salir del monitoreo."
    echo "------------------------------------------------"
    
    while true; do
        COMPLETED=$(grep -c "> Task" "$LOG_FILE")
        PERCENT=$(( COMPLETED * 100 / TOTAL_TASKS ))
        if [ $PERCENT -gt 100 ]; then PERCENT=99; fi
        
        LAST_TASK=$(grep "> Task" "$LOG_FILE" | tail -1)
        
        # Secuencia de escape para sobreescribir las últimas 3 líneas
        printf "\r\033[K"
        echo -ne "${YELLOW}Progreso Estimado:${NC} [";
        
        # Barra de progreso
        for ((i=0; i<20; i++)); do
            if [ $((i * 5)) -lt $PERCENT ]; then echo -ne "#"; else echo -ne "."; fi
        done
        echo -ne "] $PERCENT% ($COMPLETED tareas)\n\033[K"
        echo -ne "Última Acción: $LAST_TASK\033[2A\r"

        # Verificar errores
        if grep -qi "FAILED" "$LOG_FILE"; then
            echo -e "\n\n${RED}❌ ERROR CRÍTICO DETECTADO:${NC}"
            grep -A 10 "FAILED" "$LOG_FILE" | tail -10
            break
        elif grep -qi "Unable to resolve" "$LOG_FILE"; then
            echo -e "\n\n${YELLOW}⚠️ ADVERTENCIA: Posible dependencia faltante (Javascript/React Native).${NC}"
        fi

        # Verificar éxito
        if grep -q "BUILD SUCCESSFUL" "$LOG_FILE"; then
            echo -e "\n\n${GREEN}✅ ¡COMPILACIÓN COMPLETADA EXITOSAMENTE!${NC}"
            APK_PATH="$1/android/app/build/outputs/apk/release/app-release.apk"
            echo -e "Tu APK está listo en: ${CYAN}$APK_PATH${NC}"
            break
        fi
        
        sleep 3
    done
}

# Función: Ejecutar nueva compilación
start_build() {
    PROJ_DIR=$1
    echo -e "\n${CYAN}Iniciando nueva compilación en $PROJ_DIR...${NC}"
    cd "$PROJ_DIR/android" || { echo -e "${RED}Carpeta android no encontrada.${NC}"; return; }
    
    echo -e "${YELLOW}Limpiando compilaciones anteriores...${NC}"
    ./gradlew clean > /dev/null 2>&1
    
    echo -e "${GREEN}Iniciando ensamblado (Release)... esto tomará tiempo.${NC}"
    # Ejecutamos en background y redirigimos la salida al log
    nohup ./gradlew assembleRelease --no-daemon > build.log 2>&1 &
    
    echo -e "${GREEN}Proceso iniciado en segundo plano.${NC}"
    echo -e "Redirigiendo al monitor de progreso...\n"
    sleep 2
    check_progress "$PROJ_DIR"
}

# Menú interactivo
echo -e "\n${YELLOW}Seleccione la carpeta del proyecto:${NC}"
read -p "Ruta absoluta (Ej. /home/adrian/inventario-pro-build/inventario-pro): " PROJECT_DIR

if [ ! -d "$PROJECT_DIR" ]; then
    echo -e "${RED}Directorio no válido.${NC}"
    exit 1
fi

while true; do
    echo -e "\n${CYAN}--- MENÚ PRINCIPAL ---${NC}"
    echo "1) Actualizar/Instalar dependencias NPM"
    echo "2) Generar APK (Release)"
    echo "3) Monitorear compilación actual"
    echo "4) Salir"
    read -p "Opciones (1-4): " OPTION

    case $OPTION in
        1)
            echo -e "\n${YELLOW}Actualizando dependencias en $PROJECT_DIR...${NC}"
            cd "$PROJECT_DIR" && npm install
            ;;
        2)
            start_build "$PROJECT_DIR"
            ;;
        3)
            check_progress "$PROJECT_DIR"
            ;;
        4)
            echo "Saliendo del gestor..."
            exit 0
            ;;
        *)
            echo -e "${RED}Opción inválida.${NC}"
            ;;
    esac
done
