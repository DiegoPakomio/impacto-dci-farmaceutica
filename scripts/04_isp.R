# 04_isp.R
# Listado del ISP de principios activos con exigencia de equivalencia terapéutica
# (productos de liberación convencional, actualización 22-04-2024).
# El PDF es una tabla: plazo | principio activo | producto comparador | titular | nota.
# Se convierte a texto con pdftotext y se separan columnas por bloques de 2+ espacios.
# Cuando la conversión parte una fila en dos líneas (el plazo queda en la línea siguiente),
# se unen. Lo que no calza con ninguna de las dos formas queda en un archivo para revisar.

source("scripts/00_config.R")

pdf <- file.path(dir_raw, "isp", "isp_referentes_plazos_2024-04-22.pdf")
txt <- file.path(dir_raw, "isp", "isp_referentes_plazos_2024-04-22.txt")
system2(pdftotext_bin, c("-enc", "UTF-8", "-table", shQuote(pdf), shQuote(txt)))

lin <- readLines(txt, encoding = "UTF-8", warn = FALSE)
lin <- gsub("[\f ]", " ", lin)                      # saltos de página y espacios duros
lin <- gsub("Plazo\\s+vencido", "Plazo vencido", lin)
lin <- lin[nzchar(trimws(lin))]
lin <- lin[!grepl("Actualizaci|EXIGENCIA A PRODUCTO|Principios activos en exigencia", lin)]

es_estado <- function(x) grepl("^(Plazo vencido|Exigencia suspendida|\\d{2}-\\d{2}-\\d{4})$", x)
es_nota   <- function(x) grepl("^(Suspendido|acuerdo)", x)
campos <- strsplit(trimws(lin), "\\s{2,}")

armar <- function(plazo, resto) {
  nota <- resto[es_nota(resto)]
  dato <- resto[!es_nota(resto)]
  data.frame(
    plazo = plazo,
    principio_activo = dato[1],
    comparador = if (length(dato) >= 2) dato[2] else NA_character_,
    titular = if (length(dato) >= 3) paste(dato[3:length(dato)], collapse = " ") else NA_character_,
    nota = if (length(nota)) paste(nota, collapse = " ") else NA_character_,
    stringsAsFactors = FALSE
  )
}

filas <- list(); revisar <- character(0); i <- 1
while (i <= length(campos)) {
  f <- campos[[i]]
  if (es_estado(f[1]) && length(f) >= 3) {
    # Fila completa en una línea
    filas[[length(filas) + 1]] <- armar(f[1], f[-1]); i <- i + 1
  } else if (!es_estado(f[1]) && i < length(campos) && es_estado(campos[[i + 1]][1])) {
    # Fila partida: datos en esta línea, plazo (y restos) en la siguiente
    g <- campos[[i + 1]]
    filas[[length(filas) + 1]] <- armar(g[1], c(f, g[-1])); i <- i + 2
  } else {
    revisar <- c(revisar, lin[i]); i <- i + 1
  }
}
ref <- do.call(rbind, filas)
ref$suspendido <- ref$plazo == "Exigencia suspendida" | grepl("Suspendido", ref$nota)

# Al final del PDF hay una segunda tabla: principios activos "no nuevos (maduros) de larga
# experiencia de uso" (DE 29/21 + 60/22), un nombre por línea. Se guarda aparte.
ini_mad <- grep("PRINCIPIOS ACTIVOS\\s+NO\\s+NUEVOS", revisar)
maduros <- character(0)
if (length(ini_mad) == 1) {
  maduros <- trimws(sub("\\*.*$", "", revisar[(ini_mad + 1):length(revisar)]))
  maduros <- maduros[nzchar(maduros)]
  revisar <- revisar[seq_len(ini_mad - 1)]
}
write.csv(data.frame(principio_activo = maduros, fuente = "DE 29/21 + 60/22"),
          file.path(dir_proc, "isp_principios_maduros_2024.csv"), row.names = FALSE, fileEncoding = "UTF-8")

write.csv(ref, file.path(dir_proc, "isp_referentes_2024.csv"), row.names = FALSE, fileEncoding = "UTF-8")
writeLines(revisar, file.path(dir_proc, "isp_referentes_2024_lineas_por_revisar.txt"), useBytes = TRUE)
cat("Principios activos maduros (segunda tabla):", length(maduros), "\n")

pa <- unique(ref$principio_activo)
cat("Filas leídas:", nrow(ref), "| Principios activos distintos:", length(pa),
    "| Líneas sin leer:", length(revisar), "\n")
ref$estado <- ifelse(grepl("^\\d", ref$plazo), "plazo con fecha", ref$plazo)
print(table(ref$estado))
cat("Filas marcadas como suspendidas:", sum(ref$suspendido), "\n")
