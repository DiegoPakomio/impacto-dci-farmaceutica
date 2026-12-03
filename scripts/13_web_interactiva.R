# 13_web_interactiva.R
# Tarea 8. Web interactiva: toma las cifras de output/tablas y data/, las guarda como JSON dentro
# de presentacion/web/plantilla.html y escribe presentacion/web/impacto_dci.html.
# La calculadora de la página repite la fórmula de scripts/11_traslado_chile.R; la tabla
# "referencia" permite comprobar que ambas dan lo mismo con los supuestos del estudio.

source("scripts/00_config.R")
tab <- function(f, dir = file.path("output", "tablas")) read.csv(file.path(dir, f), fileEncoding = "UTF-8", stringsAsFactors = FALSE)
num <- function(x, d = 1) sub("^-", "−", formatC(x, format = "f", digits = d, decimal.mark = ",", big.mark = "."))
sg  <- function(x, d = 1) paste0(ifelse(x > 0, "+", ""), num(x, d))

par_t <- tab("traslado_parametros.csv")
prm <- function(txt) par_t$valor[startsWith(par_t$parametro, txt)]
trat <- tab("tratamiento_paises.csv", file.path("data", "manual"))
pa <- tab("pieza_a_resultados.csv"); pa <- pa[pa$especificacion == "Principal (valor)", ]
pb <- tab("pieza_b_resultados.csv"); pb <- pb[pb$especificacion == "valor", ]
pc <- tab("pieza_c_resultados.csv"); pc <- pc[pc$tipo == "valor", ]
pc_pre <- tab("pieza_c_ajuste_previo.csv"); pc_pre <- pc_pre[pc_pre$tipo == "valor" & pc_pre$especificacion == "principal", ]
pc_anu <- tab("pieza_c_brechas_anuales.csv"); pc_anu <- pc_anu[pc_anu$tipo == "valor" & pc_anu$especificacion == "principal", ]
cls <- tab("traslado_clases_atc.csv")
mon <- tab("traslado_montos.csv")

nombre_atc <- c(A = "Digestivo y metabolismo", B = "Sangre", C = "Cardiovascular", G = "Genitourinario y hormonas sexuales",
                H = "Hormonas sistémicas", J = "Antiinfecciosos", M = "Musculoesquelético", N = "Sistema nervioso", R = "Respiratorio")
pc_p <- pc[pc$especificacion == "principal", ]
placebo <- pc$efecto_promedio[pc$especificacion == "placebo en el tiempo (2011)"]

# ---- Fuentes de efecto (valor, pp) ----
fila_b <- function(id, pais, regimen, farmacia, estado, nota) {
  b <- pb[pb$pais == pais, ]
  data.frame(id = id, nombre = paste(trat$pais[trat$pais_cod == pais], b$cohorte), regimen = regimen, farmacia = farmacia,
             metodo = "Control sintético por país (pieza B)", tau = b$efecto_promedio, inf = b$ic_inf_promedio, sup = b$ic_sup_promedio,
             en_chile = FALSE, estado = estado, nota = nota, anios_pre = b$anios_pre, anios_post = b$anios_post,
             n_donantes = b$n_donantes, rmspe_pre = b$rmspe_pre, p_placebo = b$p_placebo)
}
rm_b <- function(p) num(pb$rmspe_pre[pb$pais == p])
fuentes <- rbind(
  data.frame(id = "CHL2014", nombre = "Chile 2014", regimen = "A1 + B1", farmacia = "B1", metodo = "Control sintético para Chile (pieza C)",
             tau = pc_p$efecto_promedio, inf = pc_p$ic_inf_promedio, sup = pc_p$ic_sup_promedio, en_chile = TRUE, estado = "informativo",
             nota = paste0("Paquete de la Ley 20.724: DCI informativa, cambio a pedido del paciente, prohibición de incentivos y químico farmacéutico todo el horario. Con una fecha falsa en 2011, el método da ", sg(placebo), " pp."),
             anios_pre = pc_p$anios_pre, anios_post = pc_p$anios_post, n_donantes = pc_p$n_donantes, rmspe_pre = pc_p$rmspe_pre, p_placebo = pc_p$p_placebo),
  fila_b("FRA", "FRA", "A2 + B2", "B2", "informativo", "Es el caso más parecido al proyecto chileno: DCI obligatoria con sustitución permitida al farmacéutico."),
  fila_b("EST", "EST", "A3 + B3", "B3", "informativo", paste0("Señal débil: sube el año de la reforma, pero solo hay ", pb$anios_pre[pb$pais == "EST"], " años previos.")),
  fila_b("ESP", "ESP", "A3 + B4", "B4", "informativo", paste0("Cambio obligatorio al más barato junto con recortes de precios en plena crisis. Solo ", pb$anios_post[pb$pais == "ESP"], " años posteriores, por un quiebre de serie en 2014.")),
  fila_b("ITA", "ITA", "A2 + B3", "B3", "no informativo", paste0("Con el quiebre de serie de 2011 quedan ", pb$anios_pre[pb$pais == "ITA"], " años previos y el sintético es un solo país.")),
  fila_b("SVK", "SVK", "A3 + B4", "B4", "no informativo", paste0("El sintético no reproduce la trayectoria previa (error de ajuste de ", rm_b("SVK"), " pp).")),
  fila_b("PRT", "PRT", "A2 + B3", "B3", "no informativo", paste0("El sintético no reproduce la trayectoria previa (error de ajuste de ", rm_b("PRT"), " pp). La DCI ya era obligatoria desde 2000-2002; la reforma de 2012 cambió la regla de farmacia.")),
  data.frame(id = "OCDE", nombre = "Promedio OCDE", regimen = "varios", farmacia = NA, metodo = "Diferencias en diferencias escalonado (pieza A)",
             tau = pa$att, inf = pa$ic_inf, sup = pa$ic_sup, en_chile = FALSE, estado = "no concluyente",
             nota = paste0("Promedio de los ", sum(trat$rol == "tratado"), " países que adoptaron la DCI obligatoria. No se lee como causal: la prueba de tendencias previas rechaza (p = ", num(pa$p_pretest, 3), ")."),
             anios_pre = NA, anios_post = NA, n_donantes = NA, rmspe_pre = NA, p_placebo = NA)
)

# ---- Casos de la grilla de dos ejes (clasificación de la Tarea 4) ----
matriz <- data.frame(
  id = c("CHL_HOY", "PROYECTO", "ALT1", "FRA", "ITA", "PRT", "EST", "ESP", "SVK"),
  etiqueta = c("Chile hoy", "Proyecto (base)", "Alternativo 1", "Francia 2015", "Italia 2013", "Portugal 2012", "Estonia 2010", "España 2012", "Eslovaquia 2012"),
  receta = c("A1", "A2", "A3", "A2", "A2", "A2", "A3", "A3", "A3"),
  farmacia = c("B1", "B1", "B1", "B2", "B3", "B3", "B3", "B4", "B4"),
  tipo = c("chile", "proyecto", "alternativo", rep("pais", 6)),
  fuente = c("CHL2014", NA, NA, "FRA", "ITA", "PRT", "EST", "ESP", "SVK"),
  texto = c("Desde la Ley 20.724 de 2014 se receta por marca con la DCI como información, y el paciente puede pedir un bioequivalente.",
            "Texto aprobado por la Comisión de Salud del Senado (Boletín 17.355-11). Es el escenario base del estudio.",
            "Receta exclusivamente por DCI, propuesta durante la discusión del proyecto. No hay un caso observado con esta combinación.",
            "Code de la santé publique: DCI obligatoria desde 2015; el farmacéutico puede sustituir salvo indicación expresa del médico.",
            "Decreto-ley 95/2012: principio activo obligatorio para pacientes nuevos; la farmacia entrega el más barato por defecto.",
            "Lei 11/2012: DCI obligatoria con marca opcional; la farmacia dispensa el de menor precio salvo que el paciente elija otro.",
            "Receta por principio activo obligatoria desde el 1 de abril de 2010; la marca solo con justificación.",
            "Real Decreto-ley 9/2011: receta por principio activo en el sistema público y cambio obligatorio al de menor precio.",
            "DCI obligatoria desde diciembre de 2011; sustitución obligatoria según la encuesta de la OMS de 2017."))

# ---- Serie de Chile 2014 y resumen ----
chile2014 <- rbind(data.frame(anio = pc_pre$anio, observado = pc_pre$observado, sintetico = pc_pre$sintetico, sint_inf = NA, sint_sup = NA),
                   data.frame(anio = pc_anu$anio, observado = pc_anu$observado, sintetico = pc_anu$sintetico, sint_inf = pc_anu$sint_inf, sint_sup = pc_anu$sint_sup))
don <- trat$pais[match(strsplit(pc_p$donantes, " ")[[1]], trat$pais_cod)]

datos <- list(
  generado = as.character(Sys.Date()),
  parametros = list(s0 = prm("Participación de genéricos en valor"), T_mm = prm("Mercado de farmacias privadas 2025, T"),
                    E_bar = prm("Exposición ponderada"), r = prm("Razón de precios"), margen = prm("Margen bruto"), iva = 0.19,
                    part_farmacias = prm("Participación de farmacias")),
  fuentes = fuentes,
  matriz = matriz,
  chile2014 = chile2014,
  chile_resumen = list(efecto = pc_p$efecto_promedio, inf = pc_p$ic_inf_promedio, sup = pc_p$ic_sup_promedio, placebo = placebo,
                       rmspe_pre = pc_p$rmspe_pre, donantes = paste(don, collapse = ", ")),
  clases = data.frame(atc1 = cls$atc1, nombre = unname(nombre_atc[cls$atc1]), peso = cls$peso_ventas, expo = cls$expo_productos,
                      participacion = cls$participacion_cambio),
  referencia = mon[mon$punto == "central", c("escenario", "fuente", "dS_pp", "ventas_originales", "gasto_hogares")]
)

json <- jsonlite::toJSON(datos, auto_unbox = TRUE, digits = NA, na = "null", dataframe = "rows")
json <- gsub("</", "<\\/", json, fixed = TRUE)
plantilla <- paste(readLines(file.path("presentacion", "web", "plantilla.html"), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
if (!grepl("__DATOS__", plantilla, fixed = TRUE)) stop("La plantilla no tiene el marcador __DATOS__")
html <- sub("__DATOS__", json, plantilla, fixed = TRUE)
salida <- file.path("presentacion", "web", "impacto_dci.html")
con <- file(salida, open = "w", encoding = "UTF-8"); writeLines(html, con); close(con)
message("Web: ", salida, " (", round(file.size(salida) / 1024), " KB)")
print(datos$referencia, digits = 4, row.names = FALSE)
