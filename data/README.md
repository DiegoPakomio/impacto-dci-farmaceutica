# Catálogo de datos

Los archivos de `data/raw/` no se versionan. Se obtienen corriendo `scripts/01_descargar_fuentes.R` desde la raíz del proyecto. Los archivos de `data/processed/` salen de los scripts 02 a 05 y sí se versionan.

Todas las fuentes son de acceso público y ninguna requiere solicitud por Ley de Transparencia.

## Datos crudos (`data/raw/`)

| Archivo | Fuente | URL | Fecha de descarga | Restricciones de uso |
|---------|--------|-----|-------------------|----------------------|
| `oecd/oecd_DF_GEN_MRKT.csv` | OCDE, Health Statistics: participación de genéricos (valor y volumen) por país, mercado y año | https://sdmx.oecd.org/public/rest/data/OECD.ELS.HD,HEALTH_PHMC@DF_GEN_MRKT,1.1/all | 2026-09-24 | Términos de uso de la OCDE (citar la fuente) |
| `oecd/oecd_DF_PHMC_SALES.csv` | OCDE: ventas farmacéuticas por grupo ATC | https://sdmx.oecd.org/public/rest/data/OECD.ELS.HD,HEALTH_PHMC@DF_PHMC_SALES,1.1/all | 2026-09-24 | Idem |
| `oecd/oecd_DF_PHMC_CONSUM.csv` | OCDE: consumo farmacéutico en DDD por 1.000 habitantes | https://sdmx.oecd.org/public/rest/data/OECD.ELS.HD,HEALTH_PHMC@DF_PHMC_CONSUM,1.1/all | 2026-09-24 | Idem |
| `sii/EMPRESAS.zip` (se extraen `PUB_ACT.txt` y `PUB_TRAM_ACT.txt`) | SII, estadísticas de empresas 2005-2024 (actualización octubre 2025) | https://www.sii.cl/sobre_el_sii/empresas/EMPRESAS.zip | 2026-09-24 | Pública; celdas con pocas empresas ocultas con "*" |
| `isp/isp_referentes_plazos_2024-04-22.pdf` | ISP, principios activos con exigencia de equivalencia terapéutica y sus productos comparadores (liberación convencional, actualización 22-04-2024) | https://www.ispch.gob.cl/wp-content/uploads/2024/04/Listado-de-referentes-y-plazos-22-04-24-Lib-convencional.pdf | 2026-09-24 | Pública |
| `isp/isp_registro_equivalentes.xls`, `isp_registro_referentes.xls`, `isp_registro_equivalentes_referentes.xls` | ISP, buscador del registro sanitario: productos vigentes por condición de equivalencia terapéutica (exportación a Excel, que es una tabla HTML). Se obtienen con `scripts/06_isp_registro.R` | https://registrosanitario.ispch.gob.cl/ | 2026-09-24 | Pública; uso del buscador autorizado por Diego |
| `isp/isp_registro_venta_directa.xls`, `isp_registro_receta_simple.xls`, `isp_registro_receta_retenida.xls`, `isp_registro_receta_retenida_control.xls`, `isp_registro_receta_cheque.xls` | ISP, buscador del registro sanitario: todos los productos vigentes por condición de venta (universo del registro). `scripts/06_isp_registro.R` | https://registrosanitario.ispch.gob.cl/ | 2026-09-24 | Pública; uso del buscador autorizado por Diego |
| `wikidata/wikidata_atc.csv` | Wikidata: códigos ATC (propiedad P267) con etiqueta y alias en español y etiqueta en inglés. `scripts/07_exposicion_chile.R` | https://query.wikidata.org/sparql | 2026-09-24 | CC0 |
| `sii/uf2018.htm`, `sii/uf2025.htm` | SII: valores diarios de la UF (se usa la tabla de exportación de la página). `scripts/11_traslado_chile.R` | https://www.sii.cl/valores_y_fechas/uf/uf2018.htm (y uf2025.htm) | 2026-09-25 | Pública |
| `ine/ine_canasta_ipc_2023.xlsx` | INE, canasta y ponderaciones del IPC base 2023 | https://www.ine.gob.cl/docs/default-source/%C3%ADndice-de-precios-al-consumidor/metodologias/base-anual-2023-100/canasta-ipc-2023=100.xlsx | 2026-09-24 | Pública |
| `ine/ine_ipc_empalmada_2009.xlsx` | INE, IPC general empalmado desde diciembre de 2009 | ver `scripts/01_descargar_fuentes.R` | 2026-09-24 | Pública |

## Datos procesados (`data/processed/`)

| Archivo | Script | Contenido |
|---------|--------|-----------|
| `oecd_genericos.csv` | 02 | País, mercado (comunitario, tercer pagador, hospitalario, total), tipo (valor o volumen), año y participación de genéricos (%). 31 países. |
| `oecd_genericos_cobertura.csv` | 02 | Años disponibles por país, mercado y tipo. |
| `oecd_ventas_chile_atc.csv` | 02 | Ventas farmacéuticas de Chile por grupo ATC en moneda nacional (`unit_mult` = 6 indica millones de pesos). |
| `sii_industria_farmaceutica.csv` | 03 | Empresas, ventas (UF) y trabajadores por año, 2005-2024, en fabricación (210000), venta mayorista (464907) y farmacias (477201). |
| `sii_industria_farmaceutica_tramos.csv` | 03 | Lo mismo por tramo de ventas; celdas ocultas quedan como NA. |
| `isp_referentes_2024.csv` | 04 | 778 filas: plazo, principio activo, producto comparador, titular y nota (suspensión). |
| `isp_principios_maduros_2024.csv` | 04 | 45 principios activos "no nuevos (maduros)" (DE 29/21 + 60/22). |
| `isp_registro_equivalencia.csv` | 06 | 4.832 productos vigentes: registro, nombre, fecha de registro, empresa, principio activo, control legal y condición (3.982 equivalentes terapéuticos, 727 referentes, 123 equivalente-referente). |
| `isp_registro_por_principio_activo.csv` | 06 | Conteo de productos por principio activo y condición (769 nombres, sin normalizar sales ni tildes). |
| `ine_canasta_medicamentos_2023.csv` | 05 | Ponderaciones del grupo 6.1 del IPC (medicamentos por grupo terapéutico). |
| `isp_registro_universo.csv` | 06 | 9.211 productos vigentes con condición de venta y condición de equivalencia (vacía si no es referente ni equivalente). |
| `isp_universo_atc.csv` | 07 | El universo con principio activo normalizado, número de componentes, código ATC asignado y marcas de receta, bioequivalente y referente. |
| `exposicion_principio_activo.csv` | 07 | 1.235 principios activos o pares (con receta, 1-2 componentes): productos, bioequivalentes, referente y si está expuesto. |
| `exposicion_clase_atc.csv` | 07 | Exposición por clase ATC de nivel 1 y peso en las ventas de Chile 2025 (OCDE). |
| `exposicion_sin_atc.csv` | 07 | Principios activos del alcance sin código ATC, con su número de productos. |

## Notas de fuente

- **OCDE, Chile (genéricos).** Fuente: base "Private Market" de IQVIA. Incluye genéricos con marca y sin marca, solo en farmacias privadas; valor a precios de venta con IVA y volumen en cajas. No incluye hospitales ni entrega pública (nota metodológica "OECD Health Statistics 2025, Definitions, Sources and Methods", sección "Generic drug market").
- **OCDE, Chile (ventas farmacéuticas).** Desde 2011 suman compras públicas (CENABAST y Mercado Público) a las ventas en farmacias privadas (IQVIA); hay otro quiebre en 2018, cuando las compras de CENABAST pasan a otra base. Fuente: nota "Total pharmaceutical sales" de OECD Health Statistics (https://webfs-els.oecd.org/files/Health-Statistics/HEALTH_PHMC_Pharmaceutical-Market/2_Total-pharmaceutical-sales.pdf, consultada el 2026-09-25). Por eso el tamaño del mercado de farmacias privadas se estima aparte (D14).
- **SII.** Clasifica a cada empresa por su actividad principal, y las ventas incluyen todo lo que vende la empresa. `PUB_ACT.txt` usa punto como separador de miles; `PUB_TRAM_ACT.txt` usa punto decimal.
- **ISP.** El PDF se convierte a texto con `pdftotext` (Xpdf, incluido en Git for Windows). En pocas filas las columnas quedan corridas (por ejemplo, "olmesartán medoxomilo" partido en dos campos), lo que crea algunas variantes de nombre del principio activo.

## Datos manuales (`data/manual/`)

Tablas armadas a mano a partir de fuentes citadas en cada fila. Se versionan.

| Archivo | Contenido |
|---------|-----------|
| `tratamiento_paises.csv` | Clasificación de 30 países de la OCDE (tratado, control, excluido), cohorte, fecha de vigencia, estatus de la DCI en 2011, 2017 y reciente, serie usada, motivo y fuente (Tarea 7a, decisión D8). |
| `quiebres_oecd.csv` | Quiebres de serie documentados por la OCDE para los países de la muestra: país, año, nota, fuente y si se aplica (Tarea 7d, decisión D11). |
| `regimen_donantes_2011_2017.csv` | Régimen de sustitución y de DCI de los controles en 2011 (Vogler et al. 2012, tabla 3) y 2017 (OMS 2018, tabla 4.8), y si sirven de donantes para Chile 2014 (Tarea 7e, decisión D12). |
