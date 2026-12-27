# GuiWet

**Interfaz gráfica (GUI) para winget.**

<p align="center"><img src="logo.svg" width="240" alt="Logo de GuiWet"></p>

## Descripción

GuiWet es una aplicación multiplataforma (Windows PowerShell 5.1 y PowerShell 7) que funciona como una interfaz gráfica para el comando `winget`. Permite buscar, escanear, exportar e instalar aplicaciones instaladas o disponibles en el catálogo de winget, todo desde una ventana moderna con vista de cuadrícula o lista.

## Funciones

- **Escanear** las aplicaciones instaladas que winget reconoce.
- **Exportar** la lista a un archivo JSON compatible con `winget import`.
- **Importar** un archivo JSON para instalar apps en otro equipo.
- **Búsqueda e instalación individual**, con vista de *carrito* para seleccionar múltiples apps y elegir edición/versión.
- Filtrado por categoría (Todas, Navegadores, Herramientas, Ofimática, Seguridad, Historial).

## Capturas

| Captura | Descripción |
|---|---|
| ![Individual](individual.png) | Vista principal: búsqueda y aplicaciones populares con filtros por categoría y botón para agregar al carrito. |
| ![Exportar](exportar.png) | Vista de exportar: muestra aplicaciones instalables de Winget (74) y Manuales (43) con checkboxes y acciones de exportar archivo o pasar al carrito. |
| ![Carrito](carrito.png) | Vista de carrito: apps seleccionadas con selectores de edición y versión, filtro, y acciones de instalar, exportar archivo o vaciar carrito. |

## ¿Por qué existe?

Estaba pensada con base en mi experiencia de más de 20 años en macroproyectos de TI, donde siempre hay que migrar software y la mayoría se encuentra en winget. También sirve a quien simplemente cambia de equipo.

## Gratis y abierto

100% gratis, sin publicidad, sin cobros y con el código abierto. El código se puede leer antes de ejecutar.

## Tres formas de usarla

Según lo que más te acomode:

1. **IRM (recomendada):** `irm https://guiwet.enarxicobs.com | iex`
2. **PS1 (recomendada):** descargar y ejecutar con `powershell -ExecutionPolicy Bypass -File .\GuiWet.ps1`
3. **EXE:** descargar desde Releases.

## Aviso sobre el EXE

El ejecutable está firmado localmente, no con un certificado de una autoridad reconocida. Por eso Windows SmartScreen puede mostrar una advertencia y VirusTotal puede marcar detecciones que consideramos falsos positivos. Si prefieres evitarlo, usa el IRM o el PS1, cuyo código puedes leer antes de ejecutar.

## Requisitos

- Windows 10/11 (probado en Windows 11 con PowerShell 5.1 y PowerShell 7.7.1).
- `winget` instalado (incluido en Windows 11; en Windows 10 se instala desde Microsoft Store con "Instalador de aplicaciones").

## Licencia

MIT
