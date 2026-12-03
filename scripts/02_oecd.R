# 02_oecd.R
# Ordena los datos de la OCDE: participación de genéricos por país y año, y ventas
# farmacéuticas de Chile por grupo ATC. Salidas en data/processed/.

source("scripts/00_config.R")

leer_oecd <- function(archivo) {
  d <- read.csv(archivo, fileEncoding = "UTF-8", check.names = FALSE, stringsAsFactors = FALSE)
  # El CSV trae cada dimensión como código y etiqueta; se conservan ambos.
  data.frame(
    pais_cod   = d$REF_AREA,
    pais       = d[["Reference area"]],
    medida     = d$MEASURE,
    unidad_cod = d$UNIT_MEASURE,
    unidad     = d[["Unit of measure"]],
    mercado    = d$MARKET_TYPE,
    atc        = d$PHARMACEUTICAL,
    atc_nombre = d[["Pharmaceutical"]],
    anio       = as.integer(d$TIME_PERIOD),
    valor      = as.numeric(d$OBS_VALUE),
    unit_mult  = d$UNIT_MULT,  # potencia de 10 del valor (6 = millones)
    stringsAsFactors = FALSE
  )
}

# 1. Participación de genéricos
gen <- leer_oecd(file.path(dir_raw, "oecd", "oecd_DF_GEN_MRKT.csv"))
gen$tipo <- ifelse(gen$unidad_cod == "PT_SL_VAL_M", "valor",
                   ifelse(gen$unidad_cod == "PT_SL_VOL_M", "volumen", gen$unidad_cod))
gen <- gen[, c("pais_cod", "pais", "mercado", "tipo", "anio", "valor")]
gen <- gen[order(gen$pais_cod, gen$mercado, gen$tipo, gen$anio), ]
write.csv(gen, file.path(dir_proc, "oecd_genericos.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# Cobertura por país, mercado y tipo de medida
cob <- aggregate(anio ~ pais_cod + mercado + tipo, data = gen,
                 FUN = function(x) c(desde = min(x), hasta = max(x), n = length(x)))
cob <- do.call(data.frame, cob)
names(cob) <- c("pais_cod", "mercado", "tipo", "desde", "hasta", "n_anios")
write.csv(cob, file.path(dir_proc, "oecd_genericos_cobertura.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# 2. Ventas farmacéuticas de Chile por grupo ATC, en moneda nacional
ven <- leer_oecd(file.path(dir_raw, "oecd", "oecd_DF_PHMC_SALES.csv"))
ven_chl <- ven[ven$pais_cod == "CHL" & ven$unidad_cod == "XDC",
               c("anio", "mercado", "atc", "atc_nombre", "valor", "unit_mult")]
ven_chl <- ven_chl[order(ven_chl$anio, ven_chl$atc), ]
write.csv(ven_chl, file.path(dir_proc, "oecd_ventas_chile_atc.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# Resumen en consola
paises <- c("CHL", "PER", "PRT", "ESP", "ITA", "FRA", "LVA", "SWE", "GBR", "GRC", "EST")
print(cob[cob$pais_cod %in% paises, ], row.names = FALSE)
cat("\nChile, participación de genéricos en farmacias comunitarias (%):\n")
print(reshape(gen[gen$pais_cod == "CHL", c("anio", "tipo", "valor")],
              idvar = "anio", timevar = "tipo", direction = "wide"), row.names = FALSE)
cat("\nChile, ventas farmacéuticas totales (unidad del archivo, moneda nacional):\n")
print(ven_chl[ven_chl$atc == "_T", c("anio", "mercado", "valor", "unit_mult")], row.names = FALSE)
