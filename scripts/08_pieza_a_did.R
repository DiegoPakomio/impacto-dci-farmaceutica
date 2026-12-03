# 08_pieza_a_did.R
# Tarea 7c. Pieza A: efecto de la DCI obligatoria sobre la participación de genéricos en
# países de la OCDE, con adopción escalonada. Diseño fijado en docs/tarea6_estrategia_empirica.md
# (D5) y cohortes en data/manual/tratamiento_paises.csv (D8).
#
# Estimador principal: Callaway y Sant'Anna (2021), paquete did, controles "aún no tratados".
# Medida principal: participación de genéricos en valor (D6). Secundaria: volumen.
# Inferencia: además del bootstrap del paquete, permutación de fechas de adopción entre países.
# Contrastes: imputación (Borusyak, Jaravel y Spiess), sensibilidad de Rambachan y Roth,
# solo controles nunca tratados, controles con confirmación reciente, dejar fuera un tratado,
# Letonia 2020.

source("scripts/00_config.R")
# corregir_quiebres <- FALSE   # descomentar para reproducir la versión sin corregir quiebres (D11)
source("scripts/00b_quiebres.R")
suppressPackageStartupMessages({ library(did); library(didimputation); library(HonestDiD) })
dir.create(file.path("output", "tablas"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path("output", "figuras"), recursive = TRUE, showWarnings = FALSE)
set.seed(20260924)

# ---------------------------------------------------------------------------
# Datos: una serie por país según la tabla de tratamiento
# ---------------------------------------------------------------------------
trat <- read.csv(file.path("data", "manual", "tratamiento_paises.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
gen  <- read.csv(file.path(dir_proc, "oecd_genericos.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
trat$mercado <- sub(" .*$", "", trat$serie_valor)            # COMMUNITY, TPP o _T

armar_panel <- function(tipo, incluir = c("tratado", "control"), extra = NULL) {
  t <- trat[trat$rol %in% incluir | trat$pais_cod %in% names(extra), ]
  t$cohorte[t$pais_cod %in% names(extra)] <- extra[t$pais_cod[t$pais_cod %in% names(extra)]]
  d <- merge(gen[gen$tipo == tipo, ], t[, c("pais_cod", "mercado", "cohorte", "rol")],
             by = c("pais_cod", "mercado"))
  # Quiebres documentados (D11): cada segmento es una unidad. En los tratados se conserva
  # solo el segmento que contiene el año de la cohorte.
  d$seg <- NA_integer_
  for (p in unique(d$pais_cod)) { i <- d$pais_cod == p; d$seg[i] <- segmento(p, d$anio[i]) }
  seg_coh <- mapply(function(p, g) if (is.na(g)) NA else segmento(p, g), d$pais_cod, d$cohorte)
  d <- d[is.na(d$cohorte) | d$seg == seg_coh, ]
  d$unidad <- ifelse(d$seg > 0, paste0(d$pais_cod, "_", d$seg), d$pais_cod)
  d$g  <- ifelse(is.na(d$cohorte), 0, d$cohorte)
  d$id <- as.integer(factor(d$unidad))
  d[order(d$unidad, d$anio), c("pais_cod", "unidad", "id", "anio", "g", "valor", "mercado")]
}

# ---------------------------------------------------------------------------
# Estimación CS
# ---------------------------------------------------------------------------
cs <- function(d, control = "notyettreated", base = "varying", boot = TRUE) {
  att_gt(yname = "valor", tname = "anio", idname = "id", gname = "g", data = d,
         control_group = control, base_period = base, allow_unbalanced_panel = TRUE,
         est_method = "reg", bstrap = boot, cband = FALSE, biters = 999)
}
resumen <- function(att, etiqueta) {
  es <- aggte(att, type = "dynamic", min_e = -5, max_e = 5, na.rm = TRUE)
  data.frame(especificacion = etiqueta,
             att = es$overall.att, ee = es$overall.se,
             ic_inf = es$overall.att - 1.96 * es$overall.se,
             ic_sup = es$overall.att + 1.96 * es$overall.se,
             p_pretest = if (is.null(att$Wpval)) NA else att$Wpval,
             n_paises = length(unique(att$DIDparams$data$id)))
}

res <- list(); ev <- list()
for (tipo in c("valor", "volumen")) {
  d <- armar_panel(tipo)
  a <- cs(d)
  res[[paste("principal", tipo)]] <- resumen(a, paste0("Principal (", tipo, ")"))
  # Event study con período base universal (para gráfico y HonestDiD)
  au <- cs(d, base = "universal")
  esu <- aggte(au, type = "dynamic", min_e = -5, max_e = 5, na.rm = TRUE)
  ev[[tipo]] <- data.frame(tipo = tipo, e = esu$egt, att = esu$att.egt, ee = esu$se.egt)
  # Prueba conjunta de tendencias previas sobre el event study (e = -5..-2, base -1).
  # Reemplaza la prueba de att_gt, que no se calcula con tan pocos países (matriz singular).
  pre <- esu$egt >= -5 & esu$egt <= -2
  bpre <- esu$att.egt[pre]
  ipre <- esu$inf.function$dynamic.inf.func.e[, pre, drop = FALSE]
  Vpre <- crossprod(ipre) / nrow(ipre)^2
  w <- tryCatch(as.numeric(t(bpre) %*% solve(Vpre) %*% bpre), error = function(e) NA)
  res[[paste("principal", tipo)]]$p_pretest <- if (is.na(w)) NA else 1 - pchisq(w, df = length(bpre))
  # Efecto por cohorte
  gr <- aggte(a, type = "group", na.rm = TRUE)
  write.csv(data.frame(cohorte = gr$egt, att = gr$att.egt, ee = gr$se.egt),
            file.path("output", "tablas", paste0("pieza_a_cohortes_", tipo, ".csv")), row.names = FALSE)
  if (tipo == "valor") { d_valor <- d; a_valor <- a; au_valor <- au; esu_valor <- esu }
}

# ---------------------------------------------------------------------------
# Robustez (medida principal: valor)
# ---------------------------------------------------------------------------
res[["nunca"]] <- resumen(cs(d_valor, control = "nevertreated"), "Solo controles nunca tratados")
conf <- c("AUT", "BEL", "DEU", "NLD", "NOR", "FIN", "SWE")
d_conf <- d_valor[d_valor$g > 0 | d_valor$pais_cod %in% conf, ]
d_conf$id <- as.integer(factor(d_conf$unidad))
res[["conf"]] <- resumen(cs(d_conf), "Controles con confirmación reciente (7)")
d_lva <- armar_panel("valor", extra = c(LVA = 2020))
res[["lva"]] <- resumen(cs(d_lva), "Agrega Letonia 2020")
for (p in unique(d_valor$pais_cod[d_valor$g > 0])) {
  dd <- d_valor[d_valor$pais_cod != p, ]; dd$id <- as.integer(factor(dd$unidad))
  res[[paste("sin", p)]] <- resumen(cs(dd), paste("Sin", p))
}

# Imputación (Borusyak, Jaravel y Spiess)
imp <- did_imputation(data = d_valor, yname = "valor", gname = "g", tname = "anio", idname = "id",
                      horizon = 0:5, pretrends = -5:-1)
imp_prom <- did_imputation(data = d_valor, yname = "valor", gname = "g", tname = "anio", idname = "id")
res[["imp"]] <- data.frame(especificacion = "Imputación (BJS), promedio post",
                           att = imp_prom$estimate[1], ee = imp_prom$std.error[1],
                           ic_inf = imp_prom$conf.low[1], ic_sup = imp_prom$conf.high[1],
                           p_pretest = NA, n_paises = length(unique(d_valor$id)))
write.csv(as.data.frame(imp), file.path("output", "tablas", "pieza_a_imputacion_eventos.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# Inferencia por permutación: se reasignan las 5 fechas de adopción a 5 países al azar
# (entre los 20), exigiendo al menos 2 años previos y 1 posterior en la serie de cada uno.
# ---------------------------------------------------------------------------
fechas <- sort(unique(d_valor[d_valor$g > 0, c("unidad", "g")])$g)
rango  <- aggregate(anio ~ unidad, data = d_valor, FUN = range)
rango  <- data.frame(unidad = rango$unidad, desde = rango$anio[, 1], hasta = rango$anio[, 2])
valido <- function(p, g) { r <- rango[rango$unidad == p, ]; r$desde <= g - 2 && r$hasta >= g }
obs <- res[["principal valor"]]$att
n_perm <- 1000; perm <- numeric(0); intentos <- 0
while (length(perm) < n_perm && intentos < 20 * n_perm) {
  intentos <- intentos + 1
  paises <- sample(rango$unidad, length(fechas)); gs <- sample(fechas)
  if (!all(mapply(valido, paises, gs))) next
  dp <- d_valor; dp$g <- 0
  for (i in seq_along(paises)) dp$g[dp$unidad == paises[i]] <- gs[i]
  est <- tryCatch({
    ap <- cs(dp, boot = FALSE)
    aggte(ap, type = "dynamic", min_e = -5, max_e = 5, na.rm = TRUE, bstrap = FALSE)$overall.att
  }, error = function(e) NA)
  if (!is.na(est)) perm <- c(perm, est)
}
p_perm <- (1 + sum(abs(perm) >= abs(obs))) / (1 + length(perm))
write.csv(data.frame(att_permutado = perm), file.path("output", "tablas", "pieza_a_permutaciones.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# Sensibilidad de Rambachan y Roth (magnitudes relativas) sobre el promedio post 0..5
# ---------------------------------------------------------------------------
hon <- tryCatch({
  sel <- esu_valor$egt >= -5 & esu_valor$egt <= 5 & esu_valor$egt != -1
  e   <- esu_valor$egt[sel]; b <- esu_valor$att.egt[sel]
  inf <- esu_valor$inf.function$dynamic.inf.func.e[, sel, drop = FALSE]
  V   <- crossprod(inf) / nrow(inf)^2
  npre <- sum(e < 0); npost <- sum(e >= 0)
  HonestDiD::createSensitivityResults_relativeMagnitudes(
    betahat = b, sigma = V, numPrePeriods = npre, numPostPeriods = npost,
    Mbarvec = c(0.5, 1, 1.5, 2), l_vec = rep(1 / npost, npost))
}, error = function(e) { message("HonestDiD: ", conditionMessage(e)); NULL })
if (!is.null(hon)) write.csv(as.data.frame(hon), file.path("output", "tablas", "pieza_a_honestdid.csv"), row.names = FALSE)

# ---------------------------------------------------------------------------
# Salidas
# ---------------------------------------------------------------------------
tab <- do.call(rbind, res); rownames(tab) <- NULL
write.csv(tab, file.path("output", "tablas", "pieza_a_resultados.csv"), row.names = FALSE)
evs <- do.call(rbind, ev)
write.csv(evs, file.path("output", "tablas", "pieza_a_event_study.csv"), row.names = FALSE)

png(file.path("output", "figuras", "pieza_a_event_study.png"), width = 1800, height = 800, res = 180)
par(mfrow = c(1, 2), mar = c(4, 4, 3, 1))
for (tipo in c("valor", "volumen")) {
  x <- evs[evs$tipo == tipo, ]
  plot(x$e, x$att, pch = 19, ylim = range(c(x$att - 1.96 * x$ee, x$att + 1.96 * x$ee), na.rm = TRUE),
       xlab = "Años desde la DCI obligatoria", ylab = "Puntos porcentuales",
       main = paste("Participación de genéricos en", tipo))
  arrows(x$e, x$att - 1.96 * x$ee, x$e, x$att + 1.96 * x$ee, angle = 90, code = 3, length = 0.03)
  abline(h = 0, lty = 2); abline(v = -0.5, lty = 3, col = "grey40")
}
dev.off()

options(width = 150)
cat("\n=== Resultados (puntos porcentuales; promedio de efectos 0 a 5 años) ===\n")
print(tab, digits = 3, row.names = FALSE)
cat("\nPermutación: ", length(perm), " asignaciones válidas de ", intentos, " intentos | p = ",
    round(p_perm, 3), "\n", sep = "")
cat("\nEvent study (valor, base universal):\n"); print(evs[evs$tipo == "valor", ], digits = 3, row.names = FALSE)
cat("\nPor cohorte (valor):\n"); print(read.csv(file.path("output", "tablas", "pieza_a_cohortes_valor.csv")), digits = 3)
if (!is.null(hon)) { cat("\nHonestDiD (magnitudes relativas):\n"); print(as.data.frame(hon), digits = 3) }
