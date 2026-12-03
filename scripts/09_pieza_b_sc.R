# 09_pieza_b_sc.R
# Tarea 7d. Pieza B: control sintético por país tratado, con el paquete scpi
# (Cattaneo, Feng, Palomba y Titiunik). Especificación fijada en docs/decisiones.md (D10).
#
# Para cada país: ventana previa de hasta 8 años y posterior de hasta 5; donantes = los 15
# controles de D8 con datos completos en la ventana. Principal: pesos simplex con constante.
# Robustez: sin constante. Inferencia: intervalos de predicción de scpi y placebos en el
# espacio (ratio de RMSPE posterior/previo).

source("scripts/00_config.R")
# corregir_quiebres <- FALSE   # descomentar para reproducir la versión sin corregir quiebres (D11)
source("scripts/00b_quiebres.R")
suppressPackageStartupMessages(library(scpi))
dir.create(file.path("output", "tablas"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path("output", "figuras"), recursive = TRUE, showWarnings = FALSE)
set.seed(20260925)

trat <- read.csv(file.path("data", "manual", "tratamiento_paises.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
gen  <- read.csv(file.path(dir_proc, "oecd_genericos.csv"), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
trat$mercado <- sub(" .*$", "", trat$serie_valor)

casos <- rbind(
  data.frame(pais = trat$pais_cod[trat$rol == "tratado"], cohorte = trat$cohorte[trat$rol == "tratado"],
             tipo_caso = "DCI obligatoria (base)"),
  data.frame(pais = "PRT", cohorte = 2012, tipo_caso = "Regla de farmacia B3 (alternativo)")
)
controles <- trat$pais_cod[trat$rol == "control"]

serie <- function(p, tipo) {
  m <- trat$mercado[trat$pais_cod == p]
  s <- gen[gen$pais_cod == p & gen$mercado == m & gen$tipo == tipo, c("anio", "valor")]
  s[order(s$anio), ]
}

rmspe <- function(x) sqrt(mean(x^2))

# Ajusta el control sintético de un caso; devuelve brecha por año e intervalos
ajustar <- function(tr, cohorte, donantes, tipo, constante, inferencia = TRUE) {
  st <- serie(tr, tipo)
  st <- st[segmento(tr, st$anio) == segmento(tr, cohorte), ]      # segmento de la cohorte (D11)
  if (!nrow(st) || min(st$anio) > cohorte - 2) return(NULL)
  pre  <- seq(max(min(st$anio), cohorte - 8), cohorte - 1)
  post <- seq(cohorte, min(cohorte + 5, max(st$anio)))
  ventana <- c(pre, post)
  if (!all(ventana %in% st$anio)) return(NULL)
  # Donantes: datos completos en la ventana y sin quiebre dentro de ella
  ok <- donantes[vapply(donantes, function(d) all(ventana %in% serie(d, tipo)$anio) &&
                          length(unique(segmento(d, ventana))) == 1, TRUE)]
  if (length(ok) < 3) return(NULL)
  df <- do.call(rbind, lapply(c(tr, ok), function(u) {
    s <- serie(u, tipo); s <- s[s$anio %in% ventana, ]
    data.frame(id = u, anio = s$anio, y = s$valor)
  }))
  sd <- scdata(df = df, id.var = "id", time.var = "anio", outcome.var = "y",
               period.pre = pre, period.post = post, unit.tr = tr, unit.co = ok,
               constant = constante, verbose = FALSE)
  if (inferencia) {
    r <- scpi(sd, w.constr = list(name = "simplex"), sims = 200, cores = 1, verbose = FALSE)
    ci <- r$inference.results$CI.all.gaussian
  } else {
    r <- scest(sd, w.constr = list(name = "simplex")); ci <- NULL
  }
  y_pre <- as.numeric(r$data$Y.pre); y_post <- as.numeric(r$data$Y.post)
  f_pre <- as.numeric(r$est.results$Y.pre.fit); f_post <- as.numeric(r$est.results$Y.post.fit)
  w <- r$est.results$w
  list(
    anual = data.frame(pais = tr, anio = post, observado = y_post, sintetico = f_post,
                       brecha = y_post - f_post,
                       brecha_inf = if (is.null(ci)) NA else y_post - ci[, 2],
                       brecha_sup = if (is.null(ci)) NA else y_post - ci[, 1]),
    pre = data.frame(pais = tr, anio = pre, observado = y_pre, sintetico = f_pre),
    efecto = mean(y_post - f_post),
    rmspe_pre = rmspe(y_pre - f_pre), rmspe_post = rmspe(y_post - f_post),
    donantes = ok, pesos = w[w > 0.001]
  )
}

filas <- list(); anual <- list(); prev <- list(); pesos <- list()
for (tipo in c("valor", "volumen")) for (constante in c(TRUE, FALSE)) for (i in seq_len(nrow(casos))) {
  tr <- casos$pais[i]; g <- casos$cohorte[i]
  espec <- paste0(tipo, if (constante) "" else " (sin constante)")
  f <- tryCatch(ajustar(tr, g, controles, tipo, constante), error = function(e) { message(tr, " ", espec, ": ", conditionMessage(e)); NULL })
  if (is.null(f)) { message(tr, " ", espec, ": sin ventana o donantes suficientes"); next }
  # Placebos en el espacio: cada donante como tratado, con los demás donantes (sin el tratado real)
  ratio_tr <- f$rmspe_post / f$rmspe_pre
  ratios <- vapply(f$donantes, function(d) {
    q <- tryCatch(ajustar(d, g, setdiff(f$donantes, d), tipo, constante, inferencia = FALSE), error = function(e) NULL)
    if (is.null(q)) NA else q$rmspe_post / q$rmspe_pre
  }, 0)
  ratios <- ratios[!is.na(ratios)]
  filas[[length(filas) + 1]] <- data.frame(
    pais = tr, cohorte = g, caso = casos$tipo_caso[i], especificacion = espec,
    efecto_promedio = f$efecto,
    ic_inf_promedio = mean(f$anual$brecha_inf), ic_sup_promedio = mean(f$anual$brecha_sup),
    rmspe_pre = f$rmspe_pre, anios_pre = nrow(f$pre), anios_post = nrow(f$anual),
    n_donantes = length(f$donantes), p_placebo = (1 + sum(ratios >= ratio_tr)) / (1 + length(ratios)),
    n_placebos = length(ratios))
  anual[[length(anual) + 1]] <- cbind(f$anual, especificacion = espec)
  prev[[length(prev) + 1]] <- cbind(f$pre, especificacion = espec)
  pesos[[length(pesos) + 1]] <- data.frame(pais = tr, especificacion = espec,
                                          donante = sub(paste0("^", tr, "\\."), "", names(f$pesos)),
                                          peso = as.numeric(f$pesos))
}
res <- do.call(rbind, filas); anu <- do.call(rbind, anual); pre <- do.call(rbind, prev); pes <- do.call(rbind, pesos)
write.csv(res, file.path("output", "tablas", "pieza_b_resultados.csv"), row.names = FALSE)
write.csv(anu, file.path("output", "tablas", "pieza_b_brechas_anuales.csv"), row.names = FALSE)
write.csv(pre, file.path("output", "tablas", "pieza_b_ajuste_previo.csv"), row.names = FALSE)
write.csv(pes, file.path("output", "tablas", "pieza_b_pesos.csv"), row.names = FALSE)

# Figura: observado y sintético (valor, especificación principal)
png(file.path("output", "figuras", "pieza_b_sinteticos_valor.png"), width = 2100, height = 1300, res = 170)
par(mfrow = c(2, 3), mar = c(4, 4, 3, 1))
for (i in seq_len(nrow(casos))) {
  tr <- casos$pais[i]; g <- casos$cohorte[i]
  a <- rbind(pre[pre$pais == tr & pre$especificacion == "valor", c("anio", "observado", "sintetico")],
             anu[anu$pais == tr & anu$especificacion == "valor", c("anio", "observado", "sintetico")])
  if (!nrow(a)) next
  plot(a$anio, a$observado, type = "b", pch = 19, ylim = range(a[, -1]), xlab = "", ylab = "% genéricos (valor)",
       main = paste0(tr, " (", g, ")", if (tr == "PRT") " - alternativo" else ""))
  lines(a$anio, a$sintetico, type = "b", pch = 1, lty = 2)
  abline(v = g - 0.5, lty = 3)
  if (i == 1) legend("topleft", c("Observado", "Sintético"), pch = c(19, 1), lty = c(1, 2), bty = "n")
}
dev.off()

options(width = 160)
cat("\n=== Pieza B: efecto promedio posterior (pp) ===\n")
print(res[, c("pais", "cohorte", "especificacion", "efecto_promedio", "ic_inf_promedio", "ic_sup_promedio",
              "rmspe_pre", "anios_pre", "anios_post", "n_donantes", "p_placebo", "n_placebos")],
      digits = 3, row.names = FALSE)
cat("\nPesos (valor, principal):\n")
print(pes[pes$especificacion == "valor", ], digits = 2, row.names = FALSE)
