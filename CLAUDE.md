# Proyecto: impacto-dci-farmaceutica

## Qué es

Estudio del impacto que tendría sobre la industria farmacéutica en Chile una ley que establezca la prescripción por Denominación Común Internacional (DCI). Producto final: una presentación sobre el impacto total en la industria. El alcance exacto del proyecto de ley chileno (qué obliga, a quién, en qué trámite está) todavía no está verificado: es la Tarea 2.

## Reglas de trabajo

1. **Paso a paso.** Una tarea a la vez. Al cerrar una se propone la siguiente y se espera el visto bueno de Diego antes de avanzar.
2. **Nada sin fuente.** Toda afirmación sobre la política, la literatura o los datos se respalda con una fuente abierta y leída (DOI, URL oficial, número de boletín, página o tabla). Lo que no se haya verificado se marca `[POR VERIFICAR]`. No se cita un paper que no se haya abierto.
3. **Literatura en fichas.** Un archivo por estudio en `literatura/fichas/`, con la plantilla `_plantilla.md`. La cita va también en `literatura/referencias.bib`. Los PDF quedan en `literatura/pdfs/` y no se versionan (derechos de autor).
4. **Decisiones fechadas** en `docs/decisiones.md`, con su motivo.
5. **Cifras desde el código.** Todo número que llegue a la presentación sale de un script de `scripts/`, no se escribe a mano.
6. **Datos crudos fuera de git.** Su origen (fuente, URL, fecha de descarga, restricciones de uso) se registra en `data/README.md`.

## Estado vigente (2026-09-24)

- Tarea 1 (repositorio): hecha.
- Tarea 2 (la política en Chile): entregada el 2026-09-24 en `docs/tarea2_politica_chile.md`, con las fuentes oficiales en `docs/fuentes/`. El proyecto que hoy lleva la DCI es el Boletín 17.355-11 (receta electrónica), no Fármacos II. Diego eligió el escenario base el 2026-09-24 (D3 en `docs/decisiones.md`).
- Tarea 3 (literatura): entregada el 2026-09-24 en `docs/tarea3_literatura.md`, con 17 fichas verificadas en `literatura/fichas/` y sus referencias en `literatura/referencias.bib`. Escenario base fijado en `docs/decisiones.md` (D3).
- Tarea 4 (casos internacionales): entregada el 2026-09-24 en `docs/tarea4_casos_internacionales.md`; 13 países clasificados en dos ejes (forma de la receta y regla en farmacia), normas en `docs/fuentes/paises/` y 4 fichas nuevas (21 en total).
- Tarea 5 (datos): entregada el 2026-09-24 en `docs/tarea5_datos.md`, solo con fuentes públicas (Diego pidió no usar Transparencia). Scripts 00-05 en `scripts/`, catálogo en `data/README.md`. El registro del ISP por equivalencia terapéutica se agregó con el script 06 (uso del buscador autorizado por Diego).
- Tarea 6 (estrategia empírica): aprobada por Diego el 2026-09-24 (D5-D7 en `docs/decisiones.md`). Sin Bartik; medida principal en valor. Es un plan previo al análisis: los cambios posteriores se registran con su motivo.
- Tarea 7 (estimación): en curso por partes en `docs/tarea7_estimacion.md`. Hechas 7a (clasificación de países, D8), 7b (exposición chilena, scripts 06-07), 7c (pieza A, script 08: no concluyente, D9) y 7d (pieza B, script 09), ambas corregidas por quiebres de serie de la OCDE (D11, `data/manual/quiebres_oecd.csv`), 7e (pieza C, Chile 2014, script 10: sin efecto detectable en valor, D12-D13) y 7f (traslado a Chile y montos en pesos, script 11, D14). Tarea 7 cerrada.
- Tarea 8 (presentación): Diego pidió dos formatos, primero PowerPoint y después una web interactiva. PowerPoint hecho el 2026-09-25 (`scripts/12_presentacion_pptx.R` → `presentacion/impacto_dci_industria.pptx`, 14 diapositivas). Web interactiva hecha el mismo día (`scripts/13_web_interactiva.R` inserta los datos en `presentacion/web/plantilla.html` y escribe `presentacion/web/impacto_dci.html`), publicada como artifact privado en https://claude.ai/artifact/D5ZzVHnLGiB1YNeV739Cez. Su calculadora repite la fórmula del script 11. Para revisarla sin sesión de claude.ai: Edge sin ventana (`msedge --headless=new --dump-dom` o `--screenshot`).
- No editar un script de R mientras corre: Rscript lo lee a medida que avanza.

## Plan de tareas

| # | Tarea | Estado |
|---|-------|--------|
| 1 | Preparar el repositorio | hecha |
| 2 | La política en Chile: qué propone el proyecto de ley, en qué trámite está y qué rige hoy (receta, bioequivalencia, intercambiabilidad) | entregada |
| 3 | Literatura: estudios que miden el efecto de la prescripción por DCI o de la sustitución por genéricos sobre la industria | entregada |
| 4 | Casos internacionales: países que adoptaron la medida, su diseño y los efectos documentados | entregada |
| 5 | Datos: fuentes disponibles para Chile y para los países de comparación | entregada |
| 6 | Estrategia empírica: elegir el diseño (ver pregunta abierta P1 en `docs/decisiones.md`) | aprobada |
| 7 | Estimación y proyección para Chile | entregada |
| 8 | Presentación (PowerPoint y web interactiva) | entregada |

## Entorno

- Git local en `D:\Diego\Desktop\impacto-dci-farmaceutica`, remoto privado `https://github.com/DiegoPakomio/impacto-dci-farmaceutica`.
- Análisis en R 4.6.1, instalado el 2026-09-24 solo para el usuario (sin permisos de administrador) en `C:\Users\diego\AppData\Local\Programs\R\R-4.6.1`. No está en el PATH: invocar `Rscript.exe` con ruta completa (`...\R-4.6.1\bin\Rscript.exe`). Biblioteca de paquetes: `C:\Users\diego\AppData\Local\R\win-library\4.6`. Paquetes: `readxl`, `curl`, `did`, `didimputation`, `HonestDiD`, `scpi`, `Synth`, `fixest` (instalados desde CRAN el 2026-09-24); sin renv todavía. `pdftotext` viene con Git for Windows (`C:\Program Files\Git\mingw64\bin\pdftotext.exe`).
- Presentación: `officer`, `mschart`, `rvg` y `flextable` (CRAN, 2026-09-25). No hay Node, Python ni LibreOffice; la revisión visual se hace con PowerPoint 2016 por COM desde PowerShell (abrir en solo lectura y exportar cada diapositiva a PNG).
- GitHub CLI (`gh`) no está instalado; git empuja con el administrador de credenciales de Git for Windows.
- datos.gob.cl no se puede descargar con curl del sistema ni con `download.file` (usan Schannel y el servidor exige un cifrado que Windows 10 no soporta). Sí funciona con el paquete R `curl` usando `Sys.setenv(CURL_SSL_BACKEND = "openssl")` antes de cargarlo.
- El buscador del registro sanitario del ISP corre en varios servidores: hay que reutilizar la conexión (un solo handle de `curl`) o rechaza el formulario. Ver `scripts/06_isp_registro.R`.
- Regla de Diego (2026-09-24): los datos se consiguen solo de fuentes públicas, sin solicitudes por Ley de Transparencia.
