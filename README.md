# StockPro Build Manager

Una herramienta interactiva en Bash para gestionar y monitorear compilaciones locales nativas (Release APK) del proyecto StockPro en un servidor remoto.

## 🚀 Características
- Menú interactivo con interfaz a color.
- Actualización automática de dependencias (NPM).
- Generación limpia de compilaciones Release mediante Gradle.
- **Monitoreo en tiempo real** de la compilación (barra de progreso y cálculo porcentual basado en el análisis de tareas de Gradle).
- Detección automática de errores críticos y librerías de React Native faltantes.

## 📋 Requisitos
- Sistema Linux/Unix.
- Permisos de ejecución sobre el archivo.
- Entorno de compilación Android configurado (Android SDK, Java, Node.js, Gradle).

## 🛠️ Instalación y Uso

1. Ubica el archivo en tu servidor.
2. Otorga permisos de ejecución:
   chmod +x build_manager.sh
3. Ejecuta el gestor:
   ./build_manager.sh
4. El script te solicitará la ruta absoluta de tu proyecto.

## 🔄 Cómo actualizar este código
Si deseas realizar mejoras al script:
1. Modifica el archivo `build_manager.sh` con cualquier editor.
2. Ajusta la variable `TOTAL_TASKS=650` dentro de la función `check_progress()` para ajustar el porcentaje.
3. Guarda los cambios y haz commit:
   git add .
   git commit -m "Descripción de tu actualización"
