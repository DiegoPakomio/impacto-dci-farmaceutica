# 10_pieza_c_chile.R
# Tarea 7e. Pieza C: control sintético para Chile en torno a la Ley 20.724 (cohorte 2014),
# con el paquete scpi. Especificación fijada en docs/decisiones.md (D12) antes de estimar.
#
# Donantes: controles de D8 con el mismo régimen de DCI y sustitución en 2011 y 2017
# (data/manual/regimen_donantes_2011_2017.csv), con datos completos en la ventana y sin
# quiebre dentro de ella (D10, D11). Principal: 2007-2013 antes, 2014-2019 después, pesos
# simplex con constante. Robustez: sin constante, ventanas alternativas, dejar fuera un
# donante a la vez y placebo en el tiempo (fecha falsa 2011).

source("scripts/00_config.R")
source("scripts/00b_quiebres.R")
suppressPackageStartupMessages(library(scpi))
dir.create(file.path("output", "tablas"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path("output", "figuras"), recursive = TRUE, showWarnings = FALSE)
set.seed(20260925)

trat <- read.csv(file.path("data", "manual", "tratamiento_paises.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
reg  <- read.csv(file.path("data", "manual", "regimen_donantes_2011_2017.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
gen  <- read.csv(file.path(dir_proc, "oecd_genericos.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
trat$mercado <- sub(" .*$", "", trat$serie_valor)
pool <- reg$pais_cod[reg$donante_pieza_c == "SI"]

serie <- function(p, tipo) {
  m <- trat$mercado[trat$pais_cod == p]
  s <- gen[gen$pais_cod == p & gen$mercado == m & gen$tipo == tipo, c("anio", "valor")]
  s[order(s$anio), ]
}

rmspe <- function(x) sqrt(mean(x^2))

# Donantes con datos completos en la ventana y sin quiebre dentro de ella (D10, D11)
donantes_validos <- function(pool, ventana, tipo) {
  pool[vapply(pool, function(d) all(ventana %in% serie(d, tipo)$anio) &&
                length(unique(segmento(d, ventana))) == 1, TRUE)]
}

# Ajusta el control sintético con ventanas dadas; devuelve brechas, intervalos y pesos
ajustar <- function(tr, pre, post, donantes, tipo, constante, inferencia = TRUE) {
  ventana <- c(pre, post)
  if (!all(ventana %in% serie(tr, tipo)$anio)) stop("la unidad tratada no tiene datos completos en la ventana")
  df <- do.call(rbind, lapply(c(tr, donantes), function(u) {
    s <- serie(u, tipo); s <- s[s$anio %in% ventana, ]
    data.frame(id = u, anio = s$anio, y = s$valor)
  }))
  sd <- scdata(df = df, id.var = "id", time.var = "anio", outcome.var = "y",
               period.pre = pre, period.post = post, unit.tr = tr, unit.co = donantes,
               constant = constante, verbose = FALSE)
  ci <- NULL
  if (inferencia) {
    r <- tryCatch(scpi(sd, w.constr = list(name = "simplex"), sims = 200, cores = 1, verbose = FALSE),
                  error = function(e) { message("scpi sin intervalos: ", conditionMessage(e)); NULL })
    if (!is.null(r)) ci <- r$inference.results$CI.all.gaussian
  }
  if (is.null(ci)) r <- scest(sd, w.constr = list(name = "simplex"))
  y_pre <- as.numeric(r$data$Y.pre); y_post <- as.numeric(r$data$Y.post)
  f_pre <- as.numeric(r$est.results$Y.pre.fit); f_post <- as.numeric(r$est.results$Y.post.fit)
  w <- r$est.results$w
  list(
    anual = data.frame(pais = tr, anio = post, observado = y_post, sintetico = f_post,
                       brecha = y_post - f_post,
                       sint_inf = if (is.null(ci)) NA else ci[, 1],
                       sint_sup = if (is.null(ci)) NA else ci[, 2],
                       brecha_inf = if (is.null(ci)) NA else y_post - ci[, 2],
                       brecha_sup = if (is.null(ci)) NA else y_post - ci[, 1]),
    pre = data.frame(pais = tr, anio = pre, observado = y_pre, sintetico = f_pre),
    trayectoria = data.frame(pais = tr, anio = ventana, brecha = c(y_pre - f_pre, y_post - f_post)),
    efecto = mean(y_post - f_post),
    rmspe_pre = rmspe(y_pre - f_pre), rmspe_post = rmspe(y_post - f_post),
    pesos = w[w > 0.001]
  )
}

limpiar <- function(nombres, tr) sub(paste0("^", tr, "\\."), "", nombres)

especs <- list(
  "principal"                     = list(pre = 2007:2013, post = 2014:2019, constante = TRUE),
  "sin constante"                 = list(pre = 2007:2013, post = 2014:2019, constante = FALSE),
  "previa corta (2010-2013)"      = list(pre = 2010:2013, post = 2014:2019, constante = TRUE),
  "previa D10 (2006-2013)"        = list(pre = 2006:2013, post = 2014:2019, constante = TRUE),
  "posterior corta (2014-2017)"   = list(pre = 2007:2013, post = 2014:2017, constante = TRUE),
  "placebo en el tiempo (2011)"   = list(pre = 2007:2010, post = 2011:2013, constante = TRUE)
)

filas <- list(); anual <- list(); prev <- list(); pesos <- list(); tray <- list(); sin_uno <- list()
for (tipo in c("valor", "volumen")) for (nom in names(especs)) {
  e <- especs[[nom]]
  # El placebo en el tiempo usa los donantes válidos en toda la ventana 2007-2013
  ventana_don <- if (grepl("placebo", nom)) 2007:2013 else c(e$pre, e$post)
  don <- donantes_validos(pool, ventana_don, tipo)
  f <- ajustar("CHL", e$pre, e$post, don, tipo, e$constante)
  # Placebos en el espacio: cada donante como tratado, con los demás donantes
  plac <- lapply(don, function(d) tryCatch(ajustar(d, e$pre, e$post, setdiff(don, d), tipo, e$constante, inferencia = FALSE),
                                           error = function(err) NULL))
  plac <- plac[!vapply(plac, is.null, TRUE)]
  ratios <- vapply(plac, function(q) q$rmspe_post / q$rmspe_pre, 0)
  ratio_tr <- f$rmspe_post / f$rmspe_pre
  filas[[length(filas) + 1]] <- data.frame(
    tipo = tipo, especificacion = nom, efecto_promedio = f$efecto,
    ic_inf_promedio = mean(f$anual$brecha_inf), ic_sup_promedio = mean(f$anual$brecha_sup),
    rmspe_pre = f$rmspe_pre, anios_pre = length(e$pre), anios_post = length(e$post),
    n_donantes = length(don), donantes = paste(don, collapse = " "),
    p_placebo = (1 + sum(ratios >= ratio_tr)) / (1 + length(ratios)), n_placebos = length(ratios))
  anual[[length(anual) + 1]] <- cbind(f$anual, tipo = tipo, especificacion = nom)
  prev[[length(prev) + 1]] <- cbind(f$pre, tipo = tipo, especificacion = nom)
  pesos[[length(pesos) + 1]] <- data.frame(tipo = tipo, especificacion = nom,
                                          donante = limpiar(names(f$pesos), "CHL"), peso = as.numeric(f$pesos))
  if (nom == "principal") {
    tray[[length(tray) + 1]] <- cbind(rbind(f$trayectoria, do.call(rbind, lapply(plac, `[[`, "trayectoria"))), tipo = tipo)
    # Dejar fuera un donante a la vez (solo los que tienen peso positivo)
    for (d in limpiar(names(f$pesos), "CHL")) {
      q <- ajustar("CHL", e$pre, e$post, setdiff(don, d), tipo, e$constante, inferencia = FALSE)
      sin_uno[[length(sin_uno) + 1]] <- data.frame(tipo = tipo, donante_fuera = d, efecto_promedio = q$efecto,
                                                  rmspe_pre = q$rmspe_pre)
    }
  }
}
res <- do.call(rbind, filas); anu <- do.call(rbind, anual); pre <- do.call(rbind, prev)
pes <- do.call(rbind, pesos); tra <- do.call(rbind, tray); loo <- do.call(rbind, sin_uno)
write.csv(res, file.path("output", "tablas", "pieza_c_resultados.csv"), row.names = FALSE)
write.csv(anu, file.path("output", "tablas", "pieza_c_brechas_anuales.csv"), row.names = FALSE)
write.csv(pre, file.path("output", "tablas", "pieza_c_ajuste_previo.csv"), row.names = FALSE)
write.csv(pes, file.path("output", "tablas", "pieza_c_pesos.csv"), row.names = FALSE)
write.csv(tra, file.path("output", "tablas", "pieza_c_trayectorias_placebo.csv"), row.names = FALSE)
write.csv(loo, file.path("output", "tablas", "pieza_c_sin_un_donante.csv"), row.names = FALSE)

# Figura: arriba, Chile y su sintético con el intervalo de predicción; abajo, brecha de Chile
# frente a las brechas de los placebos en el espacio (especificación principal)
png(file.path("output", "figuras", "pieza_c_chile.png"), width = 2000, height = 1500, res = 170)
par(mfrow = c(2, 2), mar = c(4, 4, 3, 1))
for (tipo in c("valor", "volumen")) {
  p <- pre[pre$tipo == tipo & pre$especificacion == "principal", ]
  a <- anu[anu$tipo == tipo & anu$especificacion == "principal", ]
  rango <- range(c(p$observado, p$sintetico, a$observado, a$sintetico, a$sint_inf, a$sint_sup), na.rm = TRUE)
  plot(c(p$anio, a$anio), c(p$observado, a$observado), type = "n", ylim = rango, xlab = "",
       ylab = paste0("% genéricos (", tipo, ")"), main = paste0("Chile y Chile sintético (", tipo, ")"))
  if (!all(is.na(a$sint_inf)))
    polygon(c(a$anio, rev(a$anio)), c(a$sint_inf, rev(a$sint_sup)), col = "grey85", border = NA)
  lines(c(p$anio, a$anio), c(p$observado, a$observado), type = "b", pch = 19)
  lines(c(p$anio, a$anio), c(p$sintetico, a$sintetico), type = "b", pch = 1, lty = 2)
  abline(v = 2013.5, lty = 3)
  legend("topleft", c("Chile", "Sintético", "Intervalo de predicción"), pch = c(19, 1, 15),
         lty = c(1, 2, NA), col = c("black", "black", "grey85"), bty = "n", cex = 0.85)
}
for (tipo in c("valor", "volumen")) {
  t <- tra[tra$tipo == tipo, ]
  plot(t$anio, t$brecha, type = "n", xlab = "", ylab = "Brecha (pp)",
       main = paste0("Brecha de Chile y placebos (", tipo, ")"))
  for (u in setdiff(unique(t$pais), "CHL")) lines(t$anio[t$pais == u], t$brecha[t$pais == u], col = "grey70")
  lines(t$anio[t$pais == "CHL"], t$brecha[t$pais == "CHL"], lwd = 2.5)
  abline(h = 0, lty = 3); abline(v = 2013.5, lty = 3)
}
dev.off()

options(width = 180)
cat("\n=== Pieza C: Chile 2014, efecto promedio posterior (pp) ===\n")
print(res[, setdiff(names(res), "donantes")], digits = 3, row.names = FALSE)
cat("\nDonantes por especificación:\n"); print(unique(res[, c("especificacion", "donantes")]), row.names = FALSE)
cat("\nBrechas anuales (principal):\n")
print(anu[anu$especificacion == "principal", c("tipo", "anio", "observado", "sintetico", "brecha", "brecha_inf", "brecha_sup")],
      digits = 3, row.names = FALSE)
cat("\nPesos (principal):\n"); print(pes[pes$especificacion == "principal", ], digits = 2, row.names = FALSE)
cat("\nDejando fuera un donante (principal):\n"); print(loo, digits = 3, row.names = FALSE)
