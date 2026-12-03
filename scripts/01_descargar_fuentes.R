# 01_descargar_fuentes.R
# Descarga a data/raw/ las fuentes públicas del proyecto (Tarea 5).
# Ninguna requiere solicitud por Ley de Transparencia. El catálogo está en data/README.md.

source("scripts/00_config.R")

# 1. OCDE, Health Statistics: participación de genéricos, ventas y consumo farmacéutico.
url_oecd <- paste0(
  "https://sdmx.oecd.org/public/rest/data/OECD.ELS.HD,HEALTH_PHMC@%s,1.1/all",
  "?dimensionAtObservation=AllDimensions&format=csvfilewithlabels"
)
for (df in c("DF_GEN_MRKT", "DF_PHMC_SALES", "DF_PHMC_CONSUM")) {
  descargar(sprintf(url_oecd, df), file.path(dir_raw, "oecd", paste0("oecd_", df, ".csv")))
}

# 2. SII, estadísticas de empresas 2005-2024 (archivo comprimido de ~285 MB).
#    Solo se extraen los totales por actividad económica y por tramo de ventas.
zip_sii <- file.path(dir_raw, "sii", "EMPRESAS.zip")
descargar("https://www.sii.cl/sobre_el_sii/empresas/EMPRESAS.zip", zip_sii)
unzip(zip_sii, files = c("PUB_ACT.txt", "PUB_TRAM_ACT.txt"), exdir = file.path(dir_raw, "sii"))

# 3. ISP, principios activos con exigencia de equivalencia terapéutica
#    (productos de liberación convencional; actualización 22-04-2024).
descargar(
  "https://www.ispch.gob.cl/wp-content/uploads/2024/04/Listado-de-referentes-y-plazos-22-04-24-Lib-convencional.pdf",
  file.path(dir_raw, "isp", "isp_referentes_plazos_2024-04-22.pdf")
)

# 4. INE, canasta del IPC base 2023 (ponderaciones por producto) y serie empalmada del IPC general.
descargar(
  "https://www.ine.gob.cl/docs/default-source/%C3%ADndice-de-precios-al-consumidor/metodologias/base-anual-2023-100/canasta-ipc-2023=100.xlsx",
  file.path(dir_raw, "ine", "ine_canasta_ipc_2023.xlsx")
)
descargar(
  "https://www.ine.gob.cl/docs/default-source/%C3%ADndice-de-precios-al-consumidor/cuadros-estadisticos/series-empalmadas-y-antecedentes-historicos/series-empalmadas-diciembre-2009-a-la-fecha/serie-hist%C3%B3rica-empalmada-ipc-diciembre-2009-a-la-fecha-xls.xlsx",
  file.path(dir_raw, "ine", "ine_ipc_empalmada_2009.xlsx")
)

message("Descargas listas. Fecha: ", Sys.Date())
