# 00b_quiebres.R
# Quiebres de serie documentados por la OCDE en la participación de genéricos
# (data/manual/quiebres_oecd.csv, decisión D11). Una serie con quiebre se trata como
# segmentos distintos: el año del quiebre abre un segmento nuevo.

quiebres <- read.csv(file.path("data", "manual", "quiebres_oecd.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
quiebres <- quiebres[quiebres$aplica == "SI", ]
if (!exists("corregir_quiebres")) corregir_quiebres <- TRUE

# Número de segmento de cada año (0 = antes del primer quiebre)
segmento <- function(p, anio) {
  if (!corregir_quiebres) return(rep(0L, length(anio)))
  b <- sort(quiebres$anio_quiebre[quiebres$pais_cod == p])
  findInterval(anio, b)
}
