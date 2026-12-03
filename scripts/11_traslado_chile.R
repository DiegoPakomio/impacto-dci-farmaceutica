# 11_traslado_chile.R
# Tarea 7f. Traslado a Chile: cambio proyectado en la participación de genéricos (valor) por
# escenario y su traducción a pesos. Reglas fijadas en docs/decisiones.md (D14) antes de calcular.
#
# 1. Efectos por fuente, tomados de las piezas A, B y C (output/tablas).
# 2. Ajuste por exposición: ΔS = τ × Ē para efectos medidos fuera de Chile; la pieza C sin ajuste.
# 3. Mercado de farmacias privadas 2025 = participación de farmacias (FNE 2018) × ventas OCDE 2025.
# 4. Pesos: cambio de cajas de originales a genéricos del mismo medicamento a precios constantes,
#    con razón de precios r; reparto entre hogares, IVA, farmacias y laboratorios.

source("scripts/00_config.R")
dir.create(file.path("output", "tablas"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path("output", "figuras"), recursive = TRUE, showWarnings = FALSE)

# Valores diarios de la UF publicados por el SII (para pasar de UF a pesos)
for (a in c(2018, 2025)) {
  descargar(sprintf("https://www.sii.cl/valores_y_fechas/uf/uf%d.htm", a), file.path(dir_raw, "sii", sprintf("uf%d.htm", a)))
}
uf_promedio <- function(a) {
  h <- paste(readLines(file.path(dir_raw, "sii", sprintf("uf%d.htm", a)), warn = FALSE), collapse = " ")
  # La página repite los valores: 12 tablas mensuales y una tabla para exportar. Se lee solo esta última.
  h <- sub("</table>.*$", "", sub("^.*id=\"table_export\"", "", h))
  v <- num_cl(regmatches(h, gregexpr("[0-9]{2}\\.[0-9]{3},[0-9]{2}", h))[[1]])
  if (length(v) != 365) stop("UF ", a, ": se esperaban 365 valores diarios y hay ", length(v))
  mean(v)
}
uf2018 <- uf_promedio(2018); uf2025 <- uf_promedio(2025)

# ---- Parámetros (D14) ----
gen <- read.csv(file.path(dir_proc, "oecd_genericos.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
ven <- read.csv(file.path(dir_proc, "oecd_ventas_chile_atc.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
expo <- read.csv(file.path(dir_proc, "exposicion_clase_atc.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
sii <- read.csv(file.path(dir_proc, "sii_industria_farmaceutica.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE,
                colClasses = c(codigo = "character"))

s0 <- gen$valor[gen$pais_cod == "CHL" & gen$mercado == "COMMUNITY" & gen$tipo == "valor" & gen$anio == 2025] / 100
total_oecd <- function(a) ven$valor[ven$atc == "_T" & ven$anio == a]         # millones de pesos
# FNE (2020), tabla 3: millones de UF de 2018, netos de IVA
fne <- c(publico = 21.64, cadenas = 34.74, independientes = 8.51, instituciones = 7.08)
part_farmacias <- (fne[["cadenas"]] + fne[["independientes"]]) / sum(fne)
T_2025 <- part_farmacias * total_oecd(2025)                                  # millones de pesos
chequeo_fne <- sum(fne) * uf2018 / total_oecd(2018)                          # FNE neto de IVA / OCDE, 2018

iva <- 0.19
margen_farmacia <- 0.38
r_principal <- 2
r_sens <- c("Danzon et al. 2015 (genéricos 30% más baratos)" = 1 / 0.7,
            "FNE 2020, gráfico 19 (referente / bioequivalente)" = 2,
            "FNE 2020, gráfico 18 (con marca / sin marca)" = 3)

con_peso <- !is.na(expo$peso_ventas)
E_bar <- sum(expo$peso_ventas[con_peso] * expo$expo_productos[con_peso]) / sum(expo$peso_ventas[con_peso])

# ---- 1. Efectos por fuente (pp, valor) ----
pa <- read.csv(file.path("output", "tablas", "pieza_a_resultados.csv"), stringsAsFactors = FALSE)
pb <- read.csv(file.path("output", "tablas", "pieza_b_resultados.csv"), stringsAsFactors = FALSE)
pc <- read.csv(file.path("output", "tablas", "pieza_c_resultados.csv"), stringsAsFactors = FALSE)
de_b <- function(p) pb[pb$pais == p & pb$especificacion == "valor", c("efecto_promedio", "ic_inf_promedio", "ic_sup_promedio")]
fuentes <- rbind(
  data.frame(fuente = "Chile 2014 (pieza C)",
             setNames(pc[pc$tipo == "valor" & pc$especificacion == "principal", c("efecto_promedio", "ic_inf_promedio", "ic_sup_promedio")],
                      c("tau", "inf", "sup")), en_chile = TRUE),
  data.frame(fuente = "Francia 2015 (pieza B)", setNames(de_b("FRA"), c("tau", "inf", "sup")), en_chile = FALSE),
  data.frame(fuente = "España 2012 (pieza B)", setNames(de_b("ESP"), c("tau", "inf", "sup")), en_chile = FALSE),
  data.frame(fuente = "Promedio OCDE (pieza A, no concluyente)",
             setNames(pa[pa$especificacion == "Principal (valor)", c("att", "ic_inf", "ic_sup")], c("tau", "inf", "sup")), en_chile = FALSE)
)

# ---- 2. Escenarios y ajuste por exposición ----
esc <- data.frame(
  escenario = c("Base (A2 + B1)", "Base (A2 + B1)", "Alternativo 1 (A3 + B1)", "Alternativo 1 (A3 + B1)",
                "Alternativo 2 (sustitución obligatoria)", "Alternativo 2 (sustitución obligatoria)"),
  fuente = fuentes$fuente[c(1, 2, 1, 2, 3, 4)],
  etiqueta = c("Base: Chile 2014", "Base: Francia", "Alt. 1: Chile 2014", "Alt. 1: Francia",
               "Alt. 2: España", "Alt. 2: promedio OCDE"),
  exposicion_completa = c(FALSE, FALSE, TRUE, TRUE, FALSE, FALSE),
  stringsAsFactors = FALSE)
esc <- cbind(esc, fuentes[match(esc$fuente, fuentes$fuente), c("tau", "inf", "sup", "en_chile")])
esc$factor <- ifelse(esc$en_chile | esc$exposicion_completa, 1, E_bar)
for (v in c("tau", "inf", "sup")) esc[[paste0("dS_", v)]] <- esc[[v]] * esc$factor

# ---- 3 y 4. De participación a pesos ----
# V: ventas que pierden los originales (millones de pesos, precios minoristas con IVA)
montos <- function(dS_pp, T, s = s0, r = r_principal, m = margen_farmacia) {
  dS <- dS_pp / 100; s1 <- s + dS
  V <- dS * T / (1 / r + s1 * (1 - 1 / r))
  ahorro <- V * (1 - 1 / r); neto <- ahorro / (1 + iva)
  data.frame(ventas_originales = -V, ventas_genericos = V / r, gasto_hogares = -ahorro,
             iva = -ahorro * iva / (1 + iva), margen_farmacias = -neto * m,
             laboratorios_originales = -V / (1 + iva) * (1 - m), laboratorios_genericos = V / r / (1 + iva) * (1 - m),
             laboratorios_neto = -neto * (1 - m))
}
a_mm <- function(x) x / 1000   # millones -> miles de millones de pesos

filas <- list()
for (i in seq_len(nrow(esc))) for (punto in c("tau", "inf", "sup")) {
  m <- montos(esc[[paste0("dS_", punto)]][i], T_2025)
  filas[[length(filas) + 1]] <- data.frame(escenario = esc$escenario[i], fuente = esc$fuente[i],
                                          punto = c(tau = "central", inf = "límite inferior", sup = "límite superior")[[punto]],
                                          dS_pp = esc[[paste0("dS_", punto)]][i], a_mm(m))
}
res <- do.call(rbind, filas)

# Sensibilidad: razón de precios y tamaño de mercado (valor central y límite superior)
sens <- list()
for (i in seq_len(nrow(esc))) for (punto in c("tau", "sup")) for (nr in names(r_sens)) for (ft in c(1, 1 + iva)) {
  m <- montos(esc[[paste0("dS_", punto)]][i], T_2025 * ft, r = r_sens[[nr]])
  sens[[length(sens) + 1]] <- data.frame(escenario = esc$escenario[i], fuente = esc$fuente[i],
                                        punto = if (punto == "tau") "central" else "límite superior",
                                        razon_precios = nr, r = r_sens[[nr]],
                                        mercado = if (ft == 1) "0,60 × OCDE" else "0,60 × OCDE × 1,19",
                                        dS_pp = esc[[paste0("dS_", punto)]][i],
                                        ventas_originales = a_mm(m$ventas_originales), gasto_hogares = a_mm(m$gasto_hogares))
}
sen <- do.call(rbind, sens)

# Reparto por clase ATC: proporcional a peso en ventas × exposición
cls <- expo[con_peso, c("atc1", "peso_ventas", "expo_productos")]
cls$participacion_cambio <- cls$peso_ventas * cls$expo_productos / sum(cls$peso_ventas * cls$expo_productos)
cls <- cls[order(-cls$participacion_cambio), ]

# Contexto: montos en UF de 2025 frente a ventas SII 2024 (millones de UF)
sii24 <- setNames(sii$ventas_uf[sii$anio == 2024] / 1e6, sii$codigo[sii$anio == 2024])
parametros <- data.frame(
  parametro = c("Participación de genéricos en valor, Chile 2025 (s)", "Ventas farmacéuticas OCDE 2025 (miles de millones de pesos)",
                "Participación de farmacias en el mercado (FNE 2018)", "Mercado de farmacias privadas 2025, T (miles de millones de pesos)",
                "Exposición ponderada por ventas (Ē)", "Razón de precios principal (r)", "Margen bruto de farmacias",
                "UF promedio 2018", "UF promedio 2025", "Total FNE 2018 neto de IVA / total OCDE 2018",
                "Ventas SII 2024, fabricación (millones de UF)", "Ventas SII 2024, venta mayorista (millones de UF)",
                "Ventas SII 2024, farmacias (millones de UF)", "Mercado de farmacias privadas 2025 (millones de UF)",
                "Ventas de originales en farmacias privadas 2025 (miles de millones de pesos)",
                "Ventas de genéricos en farmacias privadas 2025 (miles de millones de pesos)"),
  valor = c(s0, a_mm(total_oecd(2025)), part_farmacias, a_mm(T_2025), E_bar, r_principal, margen_farmacia,
            uf2018, uf2025, chequeo_fne, sii24[["210000"]], sii24[["464907"]], sii24[["477201"]], T_2025 * 1e6 / uf2025 / 1e6,
            a_mm((1 - s0) * T_2025), a_mm(s0 * T_2025)))

# Montos relativos: frente a las ventas de originales y genéricos en farmacias privadas 2025, y a
# las ventas SII 2024 (en UF de 2025; el SII incluye todo lo que venden las empresas del rubro)
rel <- res[res$punto != "límite inferior", ]
en_uf <- function(x) x * 1e9 / uf2025 / 1e6   # miles de millones de pesos -> millones de UF
rel <- data.frame(rel[, c("escenario", "fuente", "punto", "dS_pp")],
                  originales_pct = 100 * rel$ventas_originales / a_mm((1 - s0) * T_2025),
                  genericos_pct = 100 * rel$ventas_genericos / a_mm(s0 * T_2025),
                  ahorro_hogares_pct = -100 * rel$gasto_hogares / a_mm(T_2025),
                  lab_neto_pct_fabricacion_mayorista = 100 * en_uf(rel$laboratorios_neto) / (sii24[["210000"]] + sii24[["464907"]]),
                  farmacias_pct_sii = 100 * en_uf(rel$margen_farmacias) / sii24[["477201"]])

write.csv(rel, file.path("output", "tablas", "traslado_relativos.csv"), row.names = FALSE)
write.csv(esc, file.path("output", "tablas", "traslado_escenarios.csv"), row.names = FALSE)
write.csv(res, file.path("output", "tablas", "traslado_montos.csv"), row.names = FALSE)
write.csv(sen, file.path("output", "tablas", "traslado_sensibilidad.csv"), row.names = FALSE)
write.csv(cls, file.path("output", "tablas", "traslado_clases_atc.csv"), row.names = FALSE)
write.csv(parametros, file.path("output", "tablas", "traslado_parametros.csv"), row.names = FALSE)

# Figura: cambio en la participación por escenario y ventas que pierden los originales
png(file.path("output", "figuras", "traslado_escenarios.png"), width = 2200, height = 1100, res = 170)
par(mfrow = c(1, 2), mar = c(4, 15, 3, 1))
etq <- esc$etiqueta
y <- rev(seq_len(nrow(esc)))
plot(esc$dS_tau, y, xlim = range(c(esc$dS_inf, esc$dS_sup)), pch = 19, yaxt = "n", ylab = "",
     xlab = "Cambio en la participación de genéricos (pp)", main = "Cambio proyectado (valor)")
segments(esc$dS_inf, y, esc$dS_sup, y); abline(v = 0, lty = 3)
axis(2, at = y, labels = etq, las = 1, cex.axis = 0.85)
cen <- -res$ventas_originales[res$punto == "central"]; sup <- -res$ventas_originales[res$punto == "límite superior"]
plot(cen, y, xlim = range(c(0, cen, sup)), pch = 19, yaxt = "n", ylab = "",
     xlab = "Miles de millones de pesos de 2025", main = "Ventas que pierden los originales")
segments(pmin(cen, sup), y, pmax(cen, sup), y, lty = 2); points(sup, y, pch = 4); abline(v = 0, lty = 3)
axis(2, at = y, labels = etq, las = 1, cex.axis = 0.85)
legend("topright", c("Central", "Límite superior"), pch = c(19, 4), bty = "n", cex = 0.85)
dev.off()

options(width = 200)
cat("\n=== Parámetros ===\n"); print(parametros, digits = 4, row.names = FALSE)
cat("\n=== Escenarios (pp) ===\n"); print(esc[, c("escenario", "fuente", "factor", "tau", "dS_tau", "dS_inf", "dS_sup")], digits = 3, row.names = FALSE)
cat("\n=== Montos (miles de millones de pesos de 2025, r = 2) ===\n"); print(res, digits = 3, row.names = FALSE)
cat("\n=== Montos relativos (%) ===\n"); print(rel, digits = 3, row.names = FALSE)
cat("\n=== Reparto por clase ATC ===\n"); print(cls, digits = 3, row.names = FALSE)
cat("\n=== Sensibilidad (ventas que pierden los originales) ===\n")
print(sen[sen$punto == "límite superior" | grepl("España", sen$fuente), c("escenario", "fuente", "punto", "r", "mercado", "ventas_originales", "gasto_hogares")],
      digits = 3, row.names = FALSE)
