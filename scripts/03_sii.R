# 03_sii.R
# Tamaño de la industria farmacéutica chilena según el SII, 2005-2024:
# número de empresas, ventas (UF) y trabajadores dependientes por actividad económica.
# Las empresas se clasifican por su actividad principal; las ventas incluyen todas sus ventas.

source("scripts/00_config.R")

actividades <- c(
  "210000" = "Fabricación",
  "464907" = "Venta al por mayor",
  "477201" = "Venta al por menor (farmacias)"
)

# Lee un archivo del SII: separado por tabulaciones, con filas vacías antes del encabezado.
# PUB_ACT viene en latin1 y PUB_TRAM_ACT en UTF-8; se detecta y se convierte.
# Las columnas se toman por posición (ver encabezado en data/README.md).
leer_sii <- function(archivo) {
  lin <- readLines(archivo, warn = FALSE)
  if (!all(validUTF8(lin))) lin <- iconv(lin, from = "latin1", to = "UTF-8")
  ini <- grep("Comercial\t", lin, useBytes = TRUE)[1]   # fila de encabezado
  read.delim(text = lin[(ini + 1):length(lin)], sep = "\t", quote = "", header = FALSE,
             stringsAsFactors = FALSE, colClasses = "character")
}

# 1. Totales por actividad (PUB_ACT): 1 año, 2 actividad, 5 empresas, 6 ventas UF, 7 trabajadores
a <- leer_sii(file.path(dir_raw, "sii", "PUB_ACT.txt"))
a$codigo <- substr(a$V2, 1, 6)
a <- a[a$codigo %in% names(actividades), ]
ind <- data.frame(
  anio         = as.integer(num_cl(a$V1)),
  codigo       = a$codigo,
  actividad    = unname(actividades[a$codigo]),
  n_empresas   = num_cl(a$V5),
  ventas_uf    = num_cl(a$V6),
  trabajadores = num_cl(a$V7),
  stringsAsFactors = FALSE
)
ind <- ind[order(ind$codigo, ind$anio), ]
write.csv(ind, file.path(dir_proc, "sii_industria_farmaceutica.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# 2. Por tramo de ventas (PUB_TRAM_ACT), para ver concentración. Las celdas con pocas
#    empresas vienen ocultas con "*" y quedan como NA. Este archivo usa punto decimal,
#    no separador de miles, así que se lee con as.numeric directo.
#    Columnas: 1 año, 2 tramo (13), 4 actividad, 7 empresas, 8 ventas UF, 9 trabajadores
t <- leer_sii(file.path(dir_raw, "sii", "PUB_TRAM_ACT.txt"))
t$codigo <- substr(t$V4, 1, 6)
t <- t[t$codigo %in% names(actividades), ]
tram <- data.frame(
  anio         = as.integer(as.numeric(t$V1)),
  codigo       = t$codigo,
  tramo        = t$V2,
  n_empresas   = suppressWarnings(as.numeric(t$V7)),
  ventas_uf    = suppressWarnings(as.numeric(t$V8)),
  trabajadores = suppressWarnings(as.numeric(t$V9)),
  stringsAsFactors = FALSE
)
write.csv(tram, file.path(dir_proc, "sii_industria_farmaceutica_tramos.csv"), row.names = FALSE, fileEncoding = "UTF-8")

print(ind[ind$anio %in% c(2005, 2015, 2024), ], row.names = FALSE)
