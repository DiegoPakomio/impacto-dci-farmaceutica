# 07_exposicion_chile.R
# Tarea 7b. Exposición del mercado chileno a la prescripción por DCI.
#
# 1. Descarga desde Wikidata (CC0) los códigos ATC con sus nombres en español.
# 2. Normaliza los principios activos del registro del ISP (sin tildes ni sales) y les
#    asigna código ATC. Las combinaciones toman la clase de su primer componente.
# 3. Calcula la exposición por principio activo: si tiene al menos un bioequivalente
#    vigente (equivalente terapéutico) y cuántos productos compiten.
# 4. Agrega por clase ATC de nivel 1 y la pondera con las ventas de Chile (OCDE).
#
# Alcance del escenario base: productos con receta (se excluye venta directa) y con
# menos de tres principios activos (el proyecto de ley los excluye de la DCI).

source("scripts/00_config.R")
if (!requireNamespace("curl", quietly = TRUE)) install.packages("curl", repos = "https://cloud.r-project.org")
dir.create(file.path(dir_raw, "wikidata"), showWarnings = FALSE)

# ---------------------------------------------------------------------------
# 1. ATC desde Wikidata: etiqueta y alias en español, etiqueta en inglés
# ---------------------------------------------------------------------------
wd_csv <- file.path(dir_raw, "wikidata", "wikidata_atc.csv")
if (!file.exists(wd_csv)) {
  q <- paste(
    'SELECT ?item ?atc ?es ?alias ?en WHERE {',
    '  ?item wdt:P267 ?atc .',
    '  OPTIONAL { ?item rdfs:label ?es FILTER(lang(?es) = "es") }',
    '  OPTIONAL { ?item skos:altLabel ?alias FILTER(lang(?alias) = "es") }',
    '  OPTIONAL { ?item rdfs:label ?en FILTER(lang(?en) = "en") }',
    '}')
  h <- curl::new_handle(useragent = "impacto-dci-farmaceutica/0.1 (investigacion academica)")
  curl::handle_setheaders(h, Accept = "text/csv")
  curl::curl_download(paste0("https://query.wikidata.org/sparql?query=", curl::curl_escape(q)), wd_csv, handle = h)
}
wd <- read.csv(wd_csv, fileEncoding = "UTF-8", stringsAsFactors = FALSE)

# ---------------------------------------------------------------------------
# 2. Normalización de nombres
# ---------------------------------------------------------------------------
sin_tildes <- function(x) {
  x <- toupper(x)
  x <- chartr("ÁÉÍÓÚÜÑÀÈÌÒÙ", "AEIOUUNAEIOU", x)
  x <- gsub("[^A-Z0-9 ]", " ", x)
  trimws(gsub("\\s+", " ", x))
}
# Palabras de sal, éster, hidrato o forma que se quitan del final del nombre
sales <- c("CLORHIDRATO", "HIDROCLORURO", "DICLORHIDRATO", "BROMHIDRATO", "SODICO", "SODICA",
           "DISODICO", "DISODICA", "POTASICO", "POTASICA", "CALCICO", "CALCICA", "MAGNESICO",
           "MAGNESICA", "ACETATO", "PROPIONATO", "DIPROPIONATO", "VALERATO", "FUMARATO",
           "HEMIFUMARATO", "MALEATO", "BESILATO", "MESILATO", "SUCCINATO", "TARTRATO", "BITARTRATO",
           "CITRATO", "SULFATO", "FOSFATO", "BROMURO", "NITRATO", "HEMIHIDRATO", "MONOHIDRATO",
           "DIHIDRATO", "TRIHIDRATO", "SESQUIHIDRATO", "HEMIPENTAHIDRATADO", "HIDRATADO", "HIDRATO",
           "ANHIDRO", "ANHIDRA", "MEDOXOMILO", "CILEXETILO", "TROMETAMOL", "LISINA", "ACETONIDO",
           "FUROATO", "XINAFOATO", "ESTOLATO", "ETILSUCCINATO", "PAMOATO", "DECANOATO", "ENANTATO",
           "CIPIONATO", "HICLATO", "TOSILATO", "ESILATO", "DIMALEATO", "OXALATO", "GLUCONATO",
           "LACTATO", "ESTEARATO", "PALMITATO", "BASE", "MICRONIZADO", "MICRONIZADA", "SAL", "DE",
           "SODIO", "POTASIO", "CALCIO", "MAGNESIO", "MALATO", "CLORURO", "IODURO", "YODURO")
quitar_sales <- function(x) {
  p <- strsplit(x, " ")[[1]]
  while (length(p) > 1 && p[length(p)] %in% sales) p <- p[-length(p)]
  paste(p, collapse = " ")
}

# Diccionario Wikidata: nombre normalizado -> códigos ATC. Una etiqueta puede traer
# variantes separadas por coma ("losartán, losartano").
dic <- rbind(
  data.frame(nombre = wd$es, atc = wd$atc),
  data.frame(nombre = wd$alias, atc = wd$atc)
)
dic <- dic[!is.na(dic$nombre) & nzchar(dic$nombre), ]
dic <- do.call(rbind, lapply(seq_len(nrow(dic)), function(i) {
  v <- trimws(strsplit(dic$nombre[i], ",")[[1]])
  data.frame(nombre = v, atc = dic$atc[i])
}))
dic$clave <- vapply(sin_tildes(dic$nombre), quitar_sales, "")
dic <- unique(dic[nzchar(dic$clave), c("clave", "atc")])
atc_de <- split(dic$atc, dic$clave)

# Respaldo en inglés: muchos nombres DCI en español se derivan del inglés con reglas simples.
# Solo se acepta si el nombre transformado calza con una etiqueta inglesa.
en <- wd[!is.na(wd$en) & nzchar(wd$en), c("en", "atc")]
en$clave <- sin_tildes(en$en)
atc_en <- split(en$atc, en$clave)
a_ingles <- function(k) {
  c(k,
    sub("INA$", "INE", k), sub("ONA$", "ONE", k), sub("ATO$", "ATE", k), sub("IDO$", "IDE", k),
    sub("OL$", "OL", k), sub("O$", "", k), sub("A$", "", k), sub("INO$", "INE", k),
    gsub("F", "PH", sub("INA$", "INE", k)), gsub("^ACIDO (.*)ICO$", "\\1IC ACID", k))
}
# Último respaldo: calce por palabra (6 o más letras, sin palabras genéricas), contra las
# palabras de los nombres en español e inglés. Se acepta solo si todos los candidatos
# comparten la clase ATC de nivel 1.
genericas <- c("ACIDO", "HUMANA", "HUMANO", "FACTOR", "TOXINA", "VITAMINA", "EXTRACTO",
               "CLORHIDRATO", "HIDROXIDO", "SACARATO", "COMPLEJO", "PROTEINA", "RECOMBINANTE",
               "SOLUCION", "INMUNOGLOBULINA", "ALBUMINA", "HORMONA", "INSULINA")
tok <- rbind(dic[, c("clave", "atc")], en[, c("clave", "atc")])
tok <- do.call(rbind, lapply(seq_len(nrow(tok)), function(i) {
  w <- strsplit(tok$clave[i], " ")[[1]]
  w <- w[nchar(w) >= 6 & !(w %in% genericas)]
  if (length(w)) data.frame(palabra = w, atc = tok$atc[i]) else NULL
}))
atc_tok <- split(tok$atc, tok$palabra)
buscar_atc <- function(k) {
  if (!nzchar(k)) return(NULL)
  if (!is.null(atc_de[[k]])) return(atc_de[[k]])
  for (t in unique(a_ingles(k))) if (!is.null(atc_en[[t]])) return(atc_en[[t]])
  w <- strsplit(k, " ")[[1]]
  w <- w[nchar(w) >= 6 & !(w %in% genericas)]
  for (x in w) for (t in unique(a_ingles(x))) {
    c <- atc_tok[[t]]
    if (!is.null(c) && length(unique(substr(c, 1, 1))) == 1) return(c)
  }
  NULL
}

# Elige un ATC entre varios según la forma farmacéutica del producto
elegir_atc <- function(cands, nombre_prod) {
  cands <- unique(cands)
  if (length(cands) == 1) return(cands)
  f <- sin_tildes(nombre_prod)
  pref <- if (grepl("OFTALM|COLIRIO|INTRAOCULAR", f)) "^S01" else
          if (grepl("OTIC", f)) "^S02" else
          if (grepl("VAGINAL|OVULO", f)) "^G01" else
          if (grepl("CREMA|UNGUENTO|LOCION|GEL TOPICO|TOPIC|CUTANE|CHAMPU", f)) "^D" else
          if (grepl("INHAL|NEBULIZ|AEROSOL", f)) "^R" else
          if (grepl("NASAL", f)) "^R01" else NA
  if (!is.na(pref) && any(grepl(pref, cands))) return(cands[grepl(pref, cands)][1])
  # Sin pista de forma: preferir clases sistémicas antes que tópicas. H y G van antes que
  # L y A para que corticoides sistémicos y hormonas no queden como antineoplásicos o
  # como uso bucal/intestinal (revisión de una muestra de 40 productos, 2026-09-24).
  orden <- c("H", "C", "N", "J", "M", "B", "R", "G", "L", "A", "P", "V", "D", "S")
  castigo <- grepl("^A01|^A07E|^B05", cands)                  # bucal, intestinal, soluciones
  cands[order(castigo, match(substr(cands, 1, 1), orden))][1]
}

# ---------------------------------------------------------------------------
# 3. Registro del ISP: normalizar y asignar ATC
# ---------------------------------------------------------------------------
u <- read.csv(file.path(dir_proc, "isp_registro_universo.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
u$receta <- u$condicion_venta != "Directa"
u$be  <- u$equivalencia %in% c("EQUIVALENTE TERAPÉUTICO", "EQUIVALENTE TERAPÉUTICO - REFERENTE")
u$ref <- u$equivalencia %in% c("REFERENTE", "EQUIVALENTE TERAPÉUTICO - REFERENTE")

comp <- strsplit(toupper(u$principio_activo), "//|/")
u$n_componentes <- lengths(lapply(comp, function(v) v[nzchar(trimws(v))]))
u$componentes_norm <- vapply(comp, function(v) {
  v <- v[nzchar(trimws(v))]
  if (!length(v)) return("")
  paste(sort(vapply(sin_tildes(v), quitar_sales, "")), collapse = " + ")
}, "")
u$primer_componente <- vapply(comp, function(v) {
  v <- v[nzchar(trimws(v))]
  if (!length(v)) "" else quitar_sales(sin_tildes(v[1]))
}, "")
# ATC: se prueba cada componente en el orden del ISP hasta encontrar uno con código
u$atc <- mapply(function(v, prod) {
  v <- v[nzchar(trimws(v))]
  for (x in v) {
    cands <- buscar_atc(quitar_sales(sin_tildes(x)))
    if (!is.null(cands)) return(elegir_atc(cands, prod))
  }
  NA_character_
}, comp, u$nombre, USE.NAMES = FALSE)
u$atc1 <- substr(u$atc, 1, 1)
u$atc3 <- substr(u$atc, 1, 3)

write.csv(u, file.path(dir_proc, "isp_universo_atc.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ---------------------------------------------------------------------------
# 4. Exposición por principio activo (alcance del escenario base)
# ---------------------------------------------------------------------------
b <- u[u$receta & u$n_componentes %in% 1:2 & nzchar(u$componentes_norm), ]
pa <- do.call(rbind, lapply(split(b, b$componentes_norm), function(d) data.frame(
  principio_activo = d$componentes_norm[1],
  atc = d$atc[which(!is.na(d$atc))[1]],
  n_productos = nrow(d),
  n_bioequivalentes = sum(d$be),
  tiene_referente = any(d$ref),
  stringsAsFactors = FALSE)))
pa$atc1 <- substr(pa$atc, 1, 1)
pa$expuesto <- pa$n_bioequivalentes >= 1 & pa$n_productos >= 2
write.csv(pa, file.path(dir_proc, "exposicion_principio_activo.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ---------------------------------------------------------------------------
# 5. Agregación por clase ATC de nivel 1 y ponderación con ventas OCDE (Chile)
# ---------------------------------------------------------------------------
b$expuesto <- pa$expuesto[match(b$componentes_norm, pa$principio_activo)]
clase <- do.call(rbind, lapply(split(b[!is.na(b$atc1), ], b$atc1[!is.na(b$atc1)]), function(d) data.frame(
  atc1 = d$atc1[1],
  n_productos = nrow(d),
  n_principios = length(unique(d$componentes_norm)),
  expo_productos = mean(d$expuesto),                        # share de productos en principios expuestos
  expo_principios = mean(tapply(d$expuesto, d$componentes_norm, `[`, 1)),
  stringsAsFactors = FALSE)))

ven <- read.csv(file.path(dir_proc, "oecd_ventas_chile_atc.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
anio_w <- max(ven$anio)
v <- ven[ven$anio == anio_w & nchar(ven$atc) == 1, c("atc", "valor")]
total <- ven$valor[ven$anio == anio_w & ven$atc == "_T"]
v$peso <- v$valor / total
clase$peso_ventas <- v$peso[match(clase$atc1, v$atc)]
clase <- clase[order(-clase$n_productos), ]
write.csv(clase, file.path(dir_proc, "exposicion_clase_atc.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# ---------------------------------------------------------------------------
# Resumen
# ---------------------------------------------------------------------------
cat("Productos con receta y 1-2 principios activos:", nrow(b), "\n")
cat("Con ATC asignado:", sum(!is.na(b$atc)), sprintf("(%.1f%%)", 100 * mean(!is.na(b$atc))), "\n")
cat("Principios activos (o pares):", nrow(pa), "| expuestos:", sum(pa$expuesto), "\n")
cat("Ventas OCDE usadas: año", anio_w, "| clases con peso:", paste(v$atc, collapse = " "), "\n")
print(clase, row.names = FALSE, digits = 3)
con <- !is.na(clase$peso_ventas)
cat(sprintf("Exposición ponderada por ventas (clases con peso OCDE, %.1f%% de las ventas): %.3f\n",
            100 * sum(clase$peso_ventas[con]),
            sum(clase$expo_productos[con] * clase$peso_ventas[con]) / sum(clase$peso_ventas[con])))
sin <- aggregate(registro ~ primer_componente, data = b[is.na(b$atc), ], FUN = length)
sin <- sin[order(-sin$registro), ]
write.csv(sin, file.path(dir_proc, "exposicion_sin_atc.csv"), row.names = FALSE, fileEncoding = "UTF-8")
cat("\nPrincipios sin ATC con más productos:\n"); print(head(sin, 25), row.names = FALSE)
