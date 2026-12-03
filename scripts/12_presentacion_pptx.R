# 12_presentacion_pptx.R
# Tarea 8. Presentación en PowerPoint (16:9) con los resultados de las Tareas 2 a 7.
# Las cifras propias se leen de output/tablas y data/processed. Las de la literatura se
# escriben con su cita en la misma diapositiva. Salida: presentacion/impacto_dci_industria.pptx

source("scripts/00_config.R")
suppressPackageStartupMessages({library(officer); library(mschart); library(rvg); library(flextable)})
dir.create("presentacion", showWarnings = FALSE)

tab <- function(f, dir = file.path("output", "tablas")) read.csv(file.path(dir, f), fileEncoding = "UTF-8", stringsAsFactors = FALSE)

# ---- Datos ----
par_t <- tab("traslado_parametros.csv")
prm <- function(txt) par_t$valor[startsWith(par_t$parametro, txt)]
s_valor  <- 100 * prm("Participación de genéricos en valor")
T_mm     <- prm("Mercado de farmacias privadas 2025, T")
E_bar    <- prm("Exposición ponderada")
gen      <- tab("oecd_genericos.csv", dir_proc)
s_cajas  <- gen$valor[gen$pais_cod == "CHL" & gen$mercado == "COMMUNITY" & gen$tipo == "volumen" & gen$anio == 2025]
expo_pa  <- tab("exposicion_principio_activo.csv", dir_proc)
expo_cl  <- tab("exposicion_clase_atc.csv", dir_proc)
trat     <- tab("tratamiento_paises.csv", file.path("data", "manual"))
pa <- tab("pieza_a_resultados.csv"); pa <- pa[pa$especificacion == "Principal (valor)", ]
pb <- tab("pieza_b_resultados.csv"); pb <- pb[pb$especificacion == "valor", ]
pc <- tab("pieza_c_resultados.csv"); pc <- pc[pc$tipo == "valor", ]
pc_pre <- tab("pieza_c_ajuste_previo.csv"); pc_pre <- pc_pre[pc_pre$tipo == "valor" & pc_pre$especificacion == "principal", ]
pc_anu <- tab("pieza_c_brechas_anuales.csv"); pc_anu <- pc_anu[pc_anu$tipo == "valor" & pc_anu$especificacion == "principal", ]
esc  <- tab("traslado_escenarios.csv")
mon  <- tab("traslado_montos.csv")
rel  <- tab("traslado_relativos.csv")
cls  <- tab("traslado_clases_atc.csv")

# Formato chileno: coma decimal, punto de miles y signo menos tipográfico
num <- function(x, d = 1) sub("^-", "−", formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = "."))
nombre_atc <- c(A = "Digestivo y metabolismo", B = "Sangre", C = "Cardiovascular", G = "Genitourinario y hormonas sexuales",
                H = "Hormonas sistémicas", J = "Antiinfecciosos", M = "Musculoesquelético", N = "Sistema nervioso", R = "Respiratorio")
fila_b <- function(p) pb[pb$pais == p, ]
fila_c <- function(e) pc[pc$especificacion == e, ]
# Chile 2014 y Francia aparecen en el base y en el alternativo 1: se filtra también por escenario
e_base <- "Base (A2 + B1)"; e_alt2 <- "Alternativo 2 (sustitución obligatoria)"
f_c <- "Chile 2014 (pieza C)"; f_f <- "Francia 2015 (pieza B)"; f_e <- "España 2012 (pieza B)"; f_a <- "Promedio OCDE (pieza A, no concluyente)"
esc_de <- function(f) if (f %in% c(f_c, f_f)) e_base else e_alt2
monto  <- function(f, punto) mon[mon$escenario == esc_de(f) & mon$fuente == f & mon$punto == punto, ]
relat  <- function(f, punto, col) rel[[col]][rel$escenario == esc_de(f) & rel$fuente == f & rel$punto == punto]

# ---- Estilo ----
W <- 13.333; H <- 7.5; M <- 0.6
C <- list(oscuro = "#14281D", verde = "#2D6A4F", tinte = "#E8F1EC", ambar = "#B7791F", tinte_ambar = "#F6EBD9",
          gris = "#595959", gris2 = "#A6A6A6", linea = "#D9D9D9", negro = "#000000", blanco = "#FFFFFF")
FT <- "Cambria"; FB <- "Calibri"

ft <- function(s, size = 16, bold = FALSE, color = C$negro, font = FB, italic = FALSE)
  ftext(s, fp_text(font.size = size, bold = bold, color = color, font.family = font, italic = italic))
p_ <- function(..., align = "left", after = 0) fpar(..., fp_p = fp_par(text.align = align, padding.bottom = after))
caja <- function(x, contenido, left, top, width, height, bg = NULL, geom = NULL)
  invisible(ph_with(x, contenido, location = ph_location(left = left, top = top, width = width, height = height, bg = bg, geom = geom)))
nueva <- function(x) add_slide(x, layout = "Blank", master = "Office Theme")
titulo <- function(x, s) caja(x, p_(ft(s, 30, TRUE, font = FT)), M, 0.35, W - 2 * M, 1.0)
fuente <- function(x, s) caja(x, p_(ft(s, 10, color = C$gris)), M, H - 0.6, W - 2 * M, 0.45)
notas <- function(x, s) set_notes(x, s, location = notes_location_type("body"))
cifra <- function(x, n, etiqueta, left, top, width, height = 1.75, bg = C$tinte, size = 40)
  caja(x, block_list(p_(ft(n, size, TRUE, font = FT), after = 4), p_(ft(etiqueta, 14))), left, top, width, height, bg = bg, geom = "roundRect")
tarjeta <- function(x, cab, cuerpo, left, top, width, height, bg = C$tinte, tam = 14)
  caja(x, block_list(p_(ft(cab, tam + 2, TRUE), after = 6), p_(ft(cuerpo, tam))), left, top, width, height, bg = bg, geom = "roundRect")
tabla <- function(df, anchos, tam = 14) {
  flextable(df) |> font(fontname = FB, part = "all") |> fontsize(size = tam, part = "all") |>
    bold(part = "header") |> color(color = C$negro, part = "all") |> bg(bg = C$tinte, part = "header") |>
    border_remove() |> hline(border = fp_border(color = C$linea), part = "body") |>
    hline_bottom(border = fp_border(color = C$gris2, width = 1.5), part = "body") |>
    valign(valign = "center", part = "all") |> padding(padding = 6, part = "all") |> width(width = anchos)
}
# Gráfico de puntos con intervalos (vectorial y editable en PowerPoint vía rvg)
intervalos <- function(etq, est, inf, sup, col_pt, xlab, sep = NULL) {
  function() {
    n <- length(est); y <- rev(seq_len(n)); xl <- range(c(inf, sup, 0)); xl <- xl + c(-0.08, 0.08) * diff(xl)
    par(mar = c(4, 15, 0.5, 11), family = "sans")
    plot(NA, xlim = xl, ylim = c(0.5, n + 0.5), axes = FALSE, xlab = "", ylab = "")
    if (!is.null(sep)) abline(h = sep, col = C$linea)
    abline(v = 0, col = C$gris2, lty = 2)
    segments(inf, y, sup, y, lwd = 4, col = "#C9C9C9", lend = 1)
    points(est, y, pch = 19, cex = 2.2, col = col_pt)
    tk <- pretty(xl); axis(1, at = tk, labels = num(tk, 0), col = C$gris2, col.axis = "#404040", cex.axis = 0.95)
    mtext(xlab, side = 1, line = 2.7, cex = 0.95, col = "#404040")
    mtext(etq, side = 2, at = y, las = 1, line = 0.6, adj = 1, cex = 1)
    mtext(paste0(num(est), "   (", num(inf), " a ", num(sup), ")"), side = 4, at = y, las = 1, line = 0.8, adj = 0, cex = 0.95)
  }
}

x <- read_pptx(local({
  # Plantilla 16:9: la plantilla por defecto de officer con el tamaño de diapositiva cambiado
  tmp <- file.path(tempdir(), "plantilla"); unlink(tmp, recursive = TRUE); dir.create(tmp)
  zip::unzip(system.file("template", "template.pptx", package = "officer"), exdir = tmp)
  f <- file.path(tmp, "ppt", "presentation.xml")
  xml <- paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  writeLines(sub("<p:sldSz[^>]*/>", "<p:sldSz cx=\"12192000\" cy=\"6858000\"/>", xml), f, useBytes = TRUE)
  destino <- file.path(tempdir(), "plantilla_16x9.pptx"); unlink(destino)
  zip::zip(destino, files = list.files(tmp, recursive = TRUE, all.files = TRUE), root = tmp)
  destino
}))

# ---- 1. Portada ----
x <- nueva(x)
caja(x, p_(ft("")), 0, 0, W, H, bg = C$oscuro, geom = "rect")
caja(x, block_list(p_(ft("Receta por DCI en Chile", 46, TRUE, C$blanco, FT), after = 14),
                   p_(ft("Qué impacto puede esperar la industria farmacéutica", 26, color = C$blanco))),
     M + 0.3, 2.3, W - 2 * M - 0.6, 2.2)
caja(x, p_(ft("Diego Pakomio · Economía, FEN Universidad de Chile · septiembre de 2026", 14, color = "#CFE3D8")),
     M + 0.3, 5.9, W - 2 * M - 0.6, 0.5)
x <- notas(x, "Estudio del impacto que tendría en la industria farmacéutica la prescripción obligatoria por Denominación Común Internacional (DCI), según el texto del Boletín 17.355-11 aprobado por la Comisión de Salud del Senado. Todo el trabajo está en el repositorio del proyecto, con fuentes y código.")

# ---- 2. Qué cambia con el proyecto ----
x <- nueva(x)
titulo(x, "El proyecto obliga a recetar por DCI, pero no cambia la regla en la farmacia")
comp <- data.frame(
  Aspecto = c("Receta", "Cambio en la farmacia", "Excepción", "Receta electrónica", "Estado"),
  Hoy = c("Por marca; la DCI se agrega como información", "A un bioequivalente, solo si el paciente lo pide",
          "No aplica", "Permitida", "Vigente desde el 14-02-2014"),
  Proyecto = c("Por DCI, obligatoria; la marca es opcional", "Sin cambios: solo si el paciente lo pide",
               "Medicamentos con 3 o más principios activos", "Obligatoria (objetivo original del proyecto)",
               "Aprobado en la Comisión de Salud; pasa a Hacienda (sept. 2026)"),
  check.names = FALSE)
names(comp) <- c("Aspecto", "Hoy (Código Sanitario, art. 101; Ley 20.724)", "Proyecto (Boletín 17.355-11)")
caja(x, tabla(comp, c(2.6, 4.75, 4.75), 16) |> padding(padding = 9, part = "all"), M, 1.55, W - 2 * M, 4.0)
tarjeta(x, "Escenario base del estudio", "El texto de la Comisión de Salud: DCI obligatoria con marca opcional y cambio a pedido del paciente. Se compara con dos alternativas: receta solo por DCI, y sustitución obligatoria en la farmacia.",
        M, 5.15, W - 2 * M, 1.25, bg = C$tinte_ambar, tam = 15)
fuente(x, "Fuente: Código Sanitario, art. 101 (BCN); Boletín 17.355-11, comparado del segundo informe de la Comisión de Salud del Senado (23-09-2026).")
x <- notas(x, "El proyecto nació para hacer obligatoria la receta electrónica; la DCI entró por indicación del Ejecutivo (22-05-2026). El inciso segundo del artículo 101, que fija el intercambio a solicitud del paciente, queda igual. Ese es el escenario base (decisión D3). Escenarios alternativos: receta exclusivamente por DCI (indicación del senador Gahona) y sustitución obligatoria por el farmacéutico.")

# ---- 3. Dos ejes ----
x <- nueva(x)
titulo(x, "La política tiene dos ejes: cómo se receta y qué pasa en la farmacia")
matriz <- function() {
  par(mar = c(6.2, 11, 0.5, 0.5), family = "sans", xaxs = "i", yaxs = "i")
  plot(NA, xlim = c(0.5, 5.5), ylim = c(0.5, 4.5), axes = FALSE, xlab = "", ylab = "")
  rect(3.5, 0.5, 5.5, 4.5, col = C$tinte_ambar, border = NA)
  abline(v = seq(1.5, 4.5), h = seq(1.5, 3.5), col = C$linea)
  box(col = C$linea)
  # Etiquetas con mtext: axis() omite las que se superponen
  mtext(c("B0\nSin cambio", "B1\nA pedido\ndel paciente", "B2\nEl farmacéutico\npuede sustituir",
          "B3\nEl más barato\npor defecto", "B4\nCambio obligatorio\nal más barato"),
        side = 1, at = 1:5, line = 0.6, padj = 1, cex = 0.85)
  mtext(c("A0  Solo marca", "A1  Marca + DCI\ninformativa", "A2  DCI obligatoria,\nmarca opcional", "A3  Solo DCI"),
        side = 2, at = 1:4, line = 0.6, las = 1, adj = 1, cex = 0.85)
  mtext("Regla en la farmacia", side = 1, line = 4.9, cex = 0.95, font = 2)
  mtext("Forma de la receta", side = 2, line = 9.8, cex = 0.95, font = 2)
  text(4.5, 0.72, "Sustitución por defecto u obligatoria\n(alternativo 2)", cex = 0.8, col = "#7A5214")
  arrows(2, 2.18, 2, 2.8, length = 0.1, lwd = 2.5, col = C$verde)
  points(2, 2, pch = 21, bg = "white", col = C$negro, cex = 2.4)
  text(2, 2, "Chile hoy", pos = 4, offset = 1, cex = 0.85)
  points(2, 3, pch = 19, col = C$verde, cex = 2.8)
  text(2, 3, "Proyecto\n(escenario base)", pos = 2, offset = 1, cex = 0.85, font = 2)
  points(2, 4, pch = 23, bg = "white", col = C$gris, cex = 2.2)
  text(2, 4, "Alternativo 1", pos = 4, offset = 1, cex = 0.85, col = C$gris)
  pts <- data.frame(x = c(3, 4, 4, 5), y = c(3, 3, 4, 4),
                    etq = c("Francia 2015", "Italia 2013\nPortugal 2012", "Estonia 2010", "España 2012\nEslovaquia 2012"))
  points(pts$x, pts$y, pch = 19, col = C$gris, cex = 2)
  text(pts$x, pts$y, pts$etq, pos = 1, offset = 0.9, cex = 0.8)
}
caja(x, dml(code = matriz(), bg = "transparent", fonts = list(sans = FB)), M, 1.35, 8.3, 5.4)
tarjeta(x, "Lectura", "El proyecto mueve a Chile hacia arriba (la receta), no hacia la derecha (la farmacia). Los países que se usan como evidencia están en esta misma grilla.",
        9.25, 1.6, 3.5, 2.2)
tarjeta(x, "Escenarios", "Base: A2 + B1.\nAlternativo 1: solo DCI (A3 + B1).\nAlternativo 2: sustitución obligatoria (B3 o B4).",
        9.25, 4.1, 3.5, 2.0, bg = C$tinte_ambar)
fuente(x, "Fuente: clasificación propia a partir de las normas de cada país (Tarea 4), Vogler et al. (2012) y OMS (2018).")
x <- notas(x, "La clasificación de cada país está en data/manual/tratamiento_paises.csv, con su norma y fuente. Eslovaquia se clasifica con la encuesta OMS de 2017. Portugal tiene DCI obligatoria desde 2000-2002; con la Lei 11/2012 la marca es opcional (A2) y la farmacia entrega el más barato salvo que el paciente elija otro (B3).")

# ---- 4. Lo que ya se sabe ----
x <- nueva(x)
titulo(x, "Lo que ya se sabe: en Chile el cambio en la farmacia ha sido débil")
cifra(x, "3 de 16", "principios activos mostraron sustitución hacia bioequivalentes después de 2014 (Mansilla et al. 2019)", M, 1.6, 3.8, 2.1)
cifra(x, "96%", "de los consumidores compra lo que recetó el médico (encuesta de la FNE 2020)", M + 4.07, 1.6, 3.8, 2.1)
cifra(x, "72%", "de los medicamentos clínicos tuvo un solo competidor en ventas, como mínimo (FNE 2020)", M + 8.14, 1.6, 3.8, 2.1)
tarjeta(x, "Italia", "La DCI obligatoria de 2012 subió la receta de genéricos entre 1,6 y 3,2 pp sobre una base de 45% (Dhingra et al. 2026).",
        M, 4.2, 5.95, 1.55, bg = "#F2F2F2", tam = 15)
tarjeta(x, "Suecia", "La sustitución obligatoria bajó los precios 10% en promedio, más en las marcas que en los genéricos (Granlund 2010).",
        M + 6.2, 4.2, 5.95, 1.55, bg = "#F2F2F2", tam = 15)
fuente(x, "Fuente: fichas de literatura del proyecto (Tarea 3). La FNE advierte que una receta por DCI con marca opcional sigue transmitiendo la preferencia por una marca (2020, párr. 663).")
x <- notas(x, "Mansilla et al. (2019, BMJ Global Health) usan datos de IQVIA del mercado privado y series de tiempo interrumpidas, noviembre 2011 a octubre 2016. La encuesta y el dato de competidores son de la FNE, Estudio de Mercado sobre Medicamentos (2020), p. 15 y p. 19.")

# ---- 5. El mercado ----
x <- nueva(x)
titulo(x, paste0("El mercado en juego: $", num(T_mm / 1000), " billones al año en farmacias privadas"))
cifra(x, paste0("$", num(T_mm / 1000), " billones"), "ventas de medicamentos en farmacias privadas, 2025 (estimación)", M, 1.6, 4.3, 1.9)
cifra(x, "2 veces", "cuesta el producto referente frente a su bioequivalente, en farmacias (FNE 2020)", M, 3.8, 4.3, 1.9)
part <- data.frame(medida = rep(c("Cajas", "Valor"), each = 2), tipo = rep(c("Originales", "Genéricos"), 2),
                   pct = c(100 - s_cajas, s_cajas, 100 - s_valor, s_valor))
part$medida <- factor(part$medida, levels = c("Cajas", "Valor")); part$tipo <- factor(part$tipo, levels = c("Originales", "Genéricos"))
g5 <- ms_barchart(part, x = "medida", y = "pct", group = "tipo") |>
  chart_settings(grouping = "percentStacked", overlap = 100, gap_width = 50, dir = "horizontal") |>
  chart_data_fill(values = c(Originales = C$ambar, "Genéricos" = C$verde)) |>
  chart_data_stroke(values = c(Originales = C$ambar, "Genéricos" = C$verde)) |>
  chart_data_labels(show_val = TRUE, num_fmt = "0.0", position = "ctr") |>
  chart_labels_text(values = fp_text(font.size = 16, bold = TRUE, color = C$blanco, font.family = FB)) |>
  chart_ax_y(num_fmt = "0%") |>
  chart_labels(title = "Participación en farmacias privadas, 2025 (%)", xlab = NULL, ylab = NULL) |>
  set_theme(mschart_theme(main_title = fp_text(font.size = 16, bold = TRUE, font.family = FB),
                          axis_text = fp_text(font.size = 14, font.family = FB, color = "#404040"),
                          legend_text = fp_text(font.size = 14, font.family = FB), grid_major_line = fp_border(color = "#E5E5E5"),
                          legend_position = "b"))
caja(x, g5, M + 4.7, 1.5, W - 2 * M - 4.7, 4.4)
fuente(x, "Fuente: OCDE Health Statistics (datos de IQVIA; genéricos incluye similares de marca y genéricos sin marca); FNE (2020), tabla 3 y gráfico 19. El mercado es 60% de las ventas OCDE 2025, la participación de las farmacias en 2018 según la FNE.")
x <- notas(x, paste0("Las ventas farmacéuticas de la OCDE para Chile suman compras públicas desde 2011, así que el mercado de farmacias privadas se estima aparte: ", num(100 * prm("Participación de farmacias")), "% de $", num(prm("Ventas farmacéuticas OCDE 2025") / 1000, 2), " billones. Los originales tienen ", num(100 - s_valor), "% del valor pero solo ", num(100 - s_cajas), "% de las cajas. La razón de 2 veces es dentro del mismo medicamento; la razón agregada (unas 5 veces) mezcla moléculas distintas y no se usa."))

# ---- 6. Exposición ----
x <- nueva(x)
titulo(x, paste0("Hasta ", round(100 * E_bar), "% del mercado tiene alternativas bioequivalentes"))
ex <- expo_cl[!is.na(expo_cl$peso_ventas), ]
ex$clase <- paste0(ex$atc1, " ", nombre_atc[ex$atc1]); ex <- ex[order(ex$expo_productos), ]
ex$clase <- factor(ex$clase, levels = ex$clase); ex$serie <- "Exposición"
g6 <- ms_barchart(ex, x = "clase", y = "expo_productos", group = "serie") |>
  chart_settings(dir = "horizontal", gap_width = 50) |>
  chart_data_fill(values = c(Exposición = C$verde)) |> chart_data_stroke(values = c(Exposición = C$verde)) |>
  chart_data_labels(show_val = TRUE, num_fmt = "0%", position = "outEnd") |>
  chart_labels_text(values = fp_text(font.size = 12, font.family = FB, color = "#404040")) |>
  chart_ax_y(num_fmt = "0%", limit_min = 0, limit_max = 1) |>
  chart_labels(title = "Productos en principios activos expuestos, por clase ATC", xlab = NULL, ylab = NULL) |>
  set_theme(mschart_theme(main_title = fp_text(font.size = 15, bold = TRUE, font.family = FB),
                          axis_text = fp_text(font.size = 12, font.family = FB, color = "#404040"),
                          grid_major_line = fp_border(color = "#E5E5E5"), legend_position = "n"))
caja(x, g6, M, 1.45, 7.6, 5.3)
cifra(x, paste0(num(sum(expo_pa$expuesto), 0), " de ", num(nrow(expo_pa), 0)),
      "principios activos (o pares) con al menos un bioequivalente y dos productos registrados", 8.6, 1.6, 4.1, 2.2)
cifra(x, num(E_bar, 2), "exposición ponderada por ventas: es un techo, porque cuenta registros y no ventas", 8.6, 4.1, 4.1, 2.2)
fuente(x, "Fuente: registro sanitario del ISP (productos vigentes con receta y 1 o 2 principios activos), códigos ATC de Wikidata y ventas por clase de la OCDE 2025.")
x <- notas(x, "Un principio activo está expuesto si tiene al menos un bioequivalente vigente y al menos dos productos registrados: hay entre qué elegir con la receta por DCI. La FNE encontró que en al menos 72% de los medicamentos clínicos hubo un solo competidor en ventas, así que la exposición efectiva es menor.")

# ---- 7. Método ----
x <- nueva(x)
titulo(x, "Tres estimaciones y un traslado a Chile")
n_paises <- pa$n_paises; n_trat <- sum(trat$rol == "tratado")
ancho <- 2.75; y0 <- 1.7; alto <- 2.9
tarjeta(x, "A. Diferencias en diferencias", paste0(n_paises, " países de la OCDE; ", n_trat, " adoptan la DCI obligatoria entre 2010 y 2015 (estimador de Callaway y Sant'Anna)."), M, y0, ancho, alto, tam = 15)
tarjeta(x, "B. Control sintético por país", "Cada país que adoptó la DCI frente a una combinación de países sin reforma (paquete scpi).", M + 3.0, y0, ancho, alto, tam = 15)
tarjeta(x, "C. Chile 2014", "Control sintético para la Ley 20.724, que trajo la DCI informativa y el cambio a pedido del paciente.", M + 6.0, y0, ancho, alto, tam = 15)
caja(x, p_(ft("")), M + 8.9, y0 + alto / 2 - 0.35, 0.6, 0.7, bg = C$gris2, geom = "rightArrow")
caja(x, block_list(p_(ft("Traslado a Chile", 17, TRUE, C$blanco), after = 6),
                   p_(ft("Efecto × exposición × mercado de farmacias privadas, con la diferencia de precio dentro de cada medicamento.", 15, color = C$blanco))),
     M + 9.65, y0, W - 2 * M - 9.65, alto, bg = C$oscuro, geom = "roundRect")
tarjeta(x, "Medida principal", "Participación de los genéricos en el valor vendido (OCDE, 2000-2025). El volumen se usa como medida secundaria. Las especificaciones y las reglas del traslado se fijaron antes de estimar.",
        M, 4.95, W - 2 * M, 1.3, bg = "#F2F2F2", tam = 15)
fuente(x, "Detalle en docs/tarea6_estrategia_empirica.md y docs/tarea7_estimacion.md. Series con quiebres documentados por la OCDE se tratan por tramos.")
x <- notas(x, "Pieza A: Callaway y Sant'Anna con controles aún no tratados; robustez con Borusyak, Jaravel y Spiess, permutaciones y HonestDiD. Pieza B y C: scpi (Cattaneo, Feng, Palomba y Titiunik), pesos no negativos que suman uno, con constante, intervalos de predicción y placebos. No se usa un instrumento Bartik: el traslado es una ponderación simple por exposición.")

# ---- 8. Evidencia internacional ----
x <- nueva(x)
titulo(x, "Solo con cambio obligatorio al más barato aparece un efecto grande")
ev <- data.frame(etq = c("Chile 2014 (A1 + B1)", "Francia 2015 (A2 + B2)", "Estonia 2010 (A3 + B3)", "España 2012 (A3 + B4)", "Promedio OCDE (pieza A)"),
                 est = c(fila_c("principal")$efecto_promedio, fila_b("FRA")$efecto_promedio, fila_b("EST")$efecto_promedio, fila_b("ESP")$efecto_promedio, pa$att),
                 inf = c(fila_c("principal")$ic_inf_promedio, fila_b("FRA")$ic_inf_promedio, fila_b("EST")$ic_inf_promedio, fila_b("ESP")$ic_inf_promedio, pa$ic_inf),
                 sup = c(fila_c("principal")$ic_sup_promedio, fila_b("FRA")$ic_sup_promedio, fila_b("EST")$ic_sup_promedio, fila_b("ESP")$ic_sup_promedio, pa$ic_sup))
caja(x, dml(code = intervalos(ev$etq, ev$est, ev$inf, ev$sup, c(C$verde, C$verde, C$gris, C$ambar, C$gris),
                              "Efecto en la participación de genéricos en valor (pp)", sep = 1.5)(), bg = "transparent", fonts = list(sans = FB)),
     M, 1.45, W - 2 * M, 4.9)
fuente(x, "Fuente: piezas A, B y C (Tarea 7). Punto: efecto promedio de los años posteriores; entre paréntesis, intervalo de predicción (B y C) o de confianza al 95% (A). Italia, Eslovaquia y Portugal no son informativos. El promedio OCDE no es concluyente: falla la prueba de tendencias previas.")
x <- notas(x, paste0("España combinó el cambio obligatorio al más barato con recortes de precios en plena crisis, y su serie solo deja dos años posteriores por un quiebre en 2014. Francia es el caso más parecido al proyecto chileno, con DCI obligatoria y sustitución permitida al farmacéutico. El promedio OCDE (", num(pa$att), " pp) no se lee como causal porque la prueba de tendencias previas rechaza (p = ", num(pa$p_pretest, 3), ")."))

# ---- 9. Chile 2014 ----
x <- nueva(x)
titulo(x, "Chile 2014: la ley vigente no movió la participación de genéricos")
g9 <- function() {
  a <- c(pc_pre$anio, pc_anu$anio); obs <- c(pc_pre$observado, pc_anu$observado); sin <- c(pc_pre$sintetico, pc_anu$sintetico)
  yl <- range(c(obs, sin, pc_anu$sint_inf, pc_anu$sint_sup))
  par(mar = c(3, 4.5, 0.5, 0.5), family = "sans")
  plot(NA, xlim = range(a), ylim = yl, axes = FALSE, xlab = "", ylab = "")
  polygon(c(pc_anu$anio, rev(pc_anu$anio)), c(pc_anu$sint_inf, rev(pc_anu$sint_sup)), col = C$tinte, border = NA)
  abline(v = 2013.5, lty = 2, col = C$gris2)
  lines(a, sin, lwd = 2.5, lty = 2, col = C$verde); points(a, sin, pch = 21, bg = "white", col = C$verde, cex = 1.3)
  lines(a, obs, lwd = 2.5); points(a, obs, pch = 19, cex = 1.3)
  tk <- pretty(yl); axis(2, at = tk, labels = num(tk, 0), las = 1, col = C$gris2, cex.axis = 0.95)
  axis(1, at = seq(min(a), max(a), 2), col = C$gris2, cex.axis = 0.95)
  mtext("% genéricos en valor", side = 2, line = 3.2, cex = 0.95)
  text(2013.6, yl[2], "Ley 20.724", adj = c(0, 1), cex = 0.9, col = C$gris)
  legend("topleft", c("Chile", "Chile sintético", "Intervalo de predicción"), lty = c(1, 2, NA), pch = c(19, 21, 15),
         col = c(C$negro, C$verde, C$tinte), pt.bg = c(NA, "white", NA), pt.cex = c(1.2, 1.2, 2.2), bty = "n", cex = 0.95)
}
caja(x, dml(code = g9(), bg = "transparent", fonts = list(sans = FB)), M, 1.45, 7.9, 5.1)
cifra(x, paste0(num(fila_c("principal")$efecto_promedio), " pp"), "efecto promedio 2014-2019", 8.9, 1.5, 3.8, 1.5, size = 36)
cifra(x, paste0(num(fila_c("principal")$ic_inf_promedio), " a ", num(fila_c("principal")$ic_sup_promedio)), "intervalo de predicción (pp)", 8.9, 3.15, 3.8, 1.5, size = 36)
cifra(x, paste0("+", num(fila_c("placebo en el tiempo (2011)")$efecto_promedio), " pp"), "placebo con fecha falsa en 2011: el método no inventa efectos", 8.9, 4.8, 3.8, 1.5, size = 36, bg = "#F2F2F2")
donantes_c <- trat$pais[match(strsplit(fila_c("principal")$donantes, " ")[[1]], trat$pais_cod)]
fuente(x, paste0("Fuente: pieza C (Tarea 7e). Donantes: ", paste(donantes_c, collapse = ", "), ". Ajuste previo 2007-2013 con error medio de ", num(fila_c("principal")$rmspe_pre), " pp."))
x <- notas(x, paste0("Es el efecto del paquete de 2014: DCI informativa, cambio a pedido del paciente, prohibición de incentivos y químico farmacéutico todo el horario. Donantes: países de control con el mismo régimen de DCI y sustitución en 2011 y 2017. Entre todas las especificaciones que ajustan, el efecto va de ", num(min(pc$efecto_promedio[pc$especificacion != 'sin constante' & !grepl('placebo', pc$especificacion)])), " a ", num(max(pc$efecto_promedio[pc$especificacion != 'sin constante' & !grepl('placebo', pc$especificacion)])), " pp. En volumen no hay conclusión: el placebo en el tiempo ya muestra una brecha antes de la ley."))

# ---- 10. Escenarios ----
x <- nueva(x)
e_esp <- esc[esc$fuente == f_e, ]
titulo(x, paste0("Proyección: cerca de cero en el escenario base; +", num(e_esp$dS_tau), " pp con sustitución obligatoria"))
caja(x, dml(code = intervalos(esc$etiqueta, esc$dS_tau, esc$dS_inf, esc$dS_sup,
                              ifelse(grepl("Alt. 2", esc$etiqueta), C$ambar, C$verde),
                              "Cambio proyectado en la participación de genéricos en valor (pp)", sep = c(2.5, 4.5))(),
             bg = "transparent", fonts = list(sans = FB)), M, 1.45, W - 2 * M, 4.9)
fuente(x, paste0("Los efectos medidos fuera de Chile se multiplican por la exposición chilena (", num(E_bar, 2), "); el de Chile 2014 se usa directo. Alternativo 1: sin ese descuento. Entre paréntesis, el intervalo de la estimación original, trasladado igual."))
x <- notas(x, "Base: DCI obligatoria con marca opcional y cambio a pedido del paciente (A2 + B1). Alternativo 1: receta exclusivamente por DCI (A3 + B1). Alternativo 2: sustitución obligatoria por el farmacéutico. Reglas del traslado fijadas antes de calcular (decisión D14).")

# ---- 11. Montos ----
x <- nueva(x)
titulo(x, "Cuánto dinero cambiaría de manos al año")
fila_m <- function(esc_txt, fuente_txt, f, punto) {
  m <- monto(f, punto)
  data.frame(e = esc_txt, f = fuente_txt, dS = num(m$dS_pp), v = num(-m$ventas_originales, 0),
             pct = paste0(num(-relat(f, punto, "originales_pct")), "%"), ah = num(-m$gasto_hogares, 0))
}
cen_base <- range(esc$dS_tau[esc$escenario == e_base])
mt <- rbind(
  data.frame(e = "Base", f = "Chile 2014 y Francia, central", dS = paste0(num(cen_base[1]), " a ", num(cen_base[2])),
             v = "no distinguible de cero", pct = "", ah = ""),
  fila_m("Base, máximo del intervalo", "Chile 2014", f_c, "límite superior"),
  fila_m("Base, máximo del intervalo", "Francia", f_f, "límite superior"),
  fila_m("Sustitución obligatoria, central", "España", f_e, "central"),
  fila_m("Sustitución obligatoria, máximo", "España", f_e, "límite superior"),
  fila_m("Sustitución obligatoria, central", "Promedio OCDE (no concluyente)", f_a, "central"))
names(mt) <- c("Escenario", "Fuente del efecto", "Cambio en genéricos (pp)", "Ventas que pierden los originales",
               "% de sus ventas", "Ahorro de los hogares")
caja(x, tabla(mt, c(3.1, 3.0, 1.6, 2.1, 1.1, 1.2), 16) |> padding(padding = 10, part = "all"), M, 1.5, W - 2 * M, 4.8)
fuente(x, "Miles de millones de pesos de 2025 al año, a precios de farmacia con IVA. Supuesto: cambian las cajas, no los precios; el referente cuesta 2 veces su bioequivalente (FNE 2020). Si la OCDE no incluyera IVA, los montos suben 19%.")
x <- notas(x, paste0("Ventas de originales en farmacias privadas 2025: $", num(prm("Ventas de originales en farmacias"), 0), " mil millones. La razón de precios casi no cambia las ventas que pierden los originales, porque están amarradas al cambio de participación; sí cambia el ahorro de los hogares. En el escenario base, el efecto central es levemente negativo y no distinguible de cero, así que no se traduce a pesos."))

# ---- 12. Quién gana y quién pierde ----
x <- nueva(x)
titulo(x, "Con sustitución obligatoria, el costo recae en los laboratorios de originales")
m_e <- monto(f_e, "central")
act <- data.frame(actor = c("Laboratorios de originales", "Farmacias (margen bruto)", "Fisco (IVA)", "Laboratorios de genéricos", "Hogares (menor gasto)"),
                  v = c(m_e$laboratorios_originales, m_e$margen_farmacias, m_e$iva, m_e$laboratorios_genericos, -m_e$gasto_hogares))
act$actor <- factor(act$actor, levels = rev(act$actor))
act_l <- rbind(data.frame(actor = act$actor, serie = "Pierden", v = pmin(act$v, 0)),
               data.frame(actor = act$actor, serie = "Ganan", v = pmax(act$v, 0)))
g12 <- ms_barchart(act_l, x = "actor", y = "v", group = "serie") |>
  chart_settings(dir = "horizontal", grouping = "clustered", overlap = 100, gap_width = 45) |>
  chart_data_fill(values = c(Pierden = C$ambar, Ganan = C$verde)) |> chart_data_stroke(values = c(Pierden = C$ambar, Ganan = C$verde)) |>
  chart_data_labels(show_val = TRUE, num_fmt = "0;-0;;", position = "outEnd") |>
  chart_labels_text(values = fp_text(font.size = 13, bold = TRUE, font.family = FB, color = "#404040")) |>
  chart_ax_y(num_fmt = "0", limit_min = -80, limit_max = 80) |>
  chart_ax_x(tick_label_pos = "low") |>
  chart_labels(title = "Miles de millones de pesos de 2025 al año (referencia España, central)", xlab = NULL, ylab = NULL) |>
  set_theme(mschart_theme(main_title = fp_text(font.size = 15, bold = TRUE, font.family = FB),
                          axis_text = fp_text(font.size = 13, font.family = FB, color = "#404040"),
                          legend_text = fp_text(font.size = 13, font.family = FB), grid_major_line = fp_border(color = "#E5E5E5"),
                          legend_position = "b"))
caja(x, g12, M, 1.45, 8.0, 5.2)
top3 <- head(cls[order(-cls$participacion_cambio), ], 3)
cifra(x, paste0(num(-relat(f_e, "central", "lab_neto_pct_fabricacion_mayorista")), "%"),
      "balance de los laboratorios frente a las ventas SII 2024 de fabricación y venta mayorista", 8.95, 1.6, 3.75, 2.1)
cifra(x, paste0(round(100 * sum(top3$participacion_cambio)), "%"),
      paste0("del cambio se concentra en tres clases: ", paste(tolower(nombre_atc[top3$atc1]), collapse = ", ")), 8.95, 4.0, 3.75, 2.3)
fuente(x, "Supuestos: margen bruto de farmacias de 38% (FNE 2020, gráfico 51), igual para originales y genéricos; IVA de 19%. El SII clasifica a las empresas por su actividad principal e incluye todo lo que venden.")
x <- notas(x, "Los laboratorios de genéricos recuperan la mitad de lo que pierden los de originales porque, con una razón de precios de 2, venden la misma caja a la mitad del precio. El menor gasto de los hogares se reparte entre laboratorios, farmacias y fisco.")

# ---- 13. Supuestos ----
x <- nueva(x)
titulo(x, "Supuestos que conviene tener presentes")
lim <- list(c("De Europa a Chile", "Los efectos vienen de países con reembolso público; en Chile el hogar paga en la farmacia."),
            c("Precios constantes", "Solo cambian las cajas. Entre 2015 y 2019 los referentes no bajaron sus precios de forma sustantiva (FNE 2020)."),
            c("La exposición es un techo", "Cuenta productos registrados, no vendidos."),
            c("Los similares cuentan como genéricos", "Si la ley mueve ventas entre similares y bioequivalentes sin marca, esta medida no lo ve."),
            c("Tamaño del mercado estimado", "Participación de farmacias de la FNE 2018 aplicada a las ventas OCDE 2025."),
            c("Efectos de paquetes de reformas", "Chile 2014 y España 2012 cambiaron varias reglas a la vez."))
for (i in seq_along(lim)) {
  fila <- (i - 1) %/% 3; colu <- (i - 1) %% 3
  tarjeta(x, lim[[i]][1], lim[[i]][2], M + colu * 4.07, 1.7 + fila * 2.35, 3.85, 2.05, bg = if (i == 1) C$tinte_ambar else C$tinte, tam = 16)
}
fuente(x, "El primero es el supuesto más débil del estudio: se declara, no se corrige.")
x <- notas(x, "Todos los supuestos y sus fuentes están en docs/decisiones.md (D12 a D14) y en la sección 7f de docs/tarea7_estimacion.md.")

# ---- 14. Conclusiones ----
x <- nueva(x)
m_c <- monto(f_c, "límite superior")
caja(x, p_(ft("")), 0, 0, W, H, bg = C$oscuro, geom = "rect")
caja(x, p_(ft("Conclusiones", 36, TRUE, C$blanco, FT)), M + 0.3, 0.6, W - 2 * M, 0.9)
concl <- c(
  paste0("Con el texto de la Comisión de Salud no se espera un cambio detectable. El efecto central es cercano a cero y el máximo plausible es +",
         num(esc$dS_sup[esc$fuente == f_c][1]), " pp: hasta $", num(-m_c$ventas_originales, 0), " mil millones al año que dejarían de vender los originales."),
  "Prohibir la marca en la receta no cambia el cuadro. En los casos observados, el efecto viene de la regla en la farmacia, no de la forma de la receta.",
  paste0("Solo la sustitución obligatoria cambia la escala: unos $", num(-m_e$ventas_originales, 0), " mil millones al año menos para los originales (",
         num(-relat(f_e, "central", "originales_pct"), 0), "% de sus ventas) y $", num(-m_e$gasto_hogares, 0), " mil millones de ahorro para los hogares."))
for (i in seq_along(concl)) {
  caja(x, p_(ft(as.character(i), 40, TRUE, "#CFE3D8", FT)), M + 0.3, 1.75 + (i - 1) * 1.65, 0.8, 1.2)
  caja(x, p_(ft(concl[i], 19, color = C$blanco)), M + 1.2, 1.8 + (i - 1) * 1.65, W - 2 * M - 1.5, 1.45)
}
x <- notas(x, "Las cifras vienen de scripts/11_traslado_chile.R. El escenario base usa como referencias a Chile 2014 y Francia 2015; el de sustitución obligatoria, a España 2012.")

salida <- file.path("presentacion", "impacto_dci_industria.pptx")
print(x, target = salida)
message("Presentación: ", salida, " (", length(x), " diapositivas)")
