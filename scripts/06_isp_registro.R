# 06_isp_registro.R
# Descarga desde el buscador público del registro sanitario del ISP
# (https://registrosanitario.ispch.gob.cl/) los productos vigentes según su condición
# de equivalencia terapéutica: "Equivalente Terapéutico", "Referente" y
# "Equivalente Terapéutico - Referente". Uso autorizado por Diego el 2026-09-24.
#
# El sitio es un formulario ASP.NET. Se replica lo que hace un usuario:
#   1) abrir la página, 2) marcar "Equivalencia Terapéutica" (el sitio recarga y muestra
#   el selector), 3) buscar, 4) pulsar "Exportar a Excel". La exportación es una tabla HTML.
# El sitio corre en varios servidores; si cada paso abre una conexión nueva puede caer en
# otro servidor y rechazar el formulario ("Validation of viewstate MAC failed"). Por eso se
# usa el paquete curl con un solo handle, que reutiliza la conexión entre pasos.

source("scripts/00_config.R")
if (!requireNamespace("curl", quietly = TRUE)) install.packages("curl", repos = "https://cloud.r-project.org")

url_isp <- "https://registrosanitario.ispch.gob.cl/"
tmp <- file.path(tempdir(), "isp"); dir.create(tmp, showWarnings = FALSE)

# Envía un formulario codificado como application/x-www-form-urlencoded (UTF-8).
postear <- function(h, campos, salida) {
  cuerpo <- paste(curl::curl_escape(names(campos)), curl::curl_escape(enc2utf8(unlist(campos))),
                  sep = "=", collapse = "&")
  curl::handle_setopt(h, post = TRUE, postfields = cuerpo)
  curl::curl_download(url_isp, salida, handle = h)
  Sys.sleep(1)
  invisible(salida)
}

ocultos <- function(html) {
  x <- paste(readLines(html, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  nombres <- c("__VIEWSTATE", "__VIEWSTATEGENERATOR", "__EVENTVALIDATION", "__VIEWSTATEENCRYPTED")
  out <- list()
  for (n in nombres) {
    m <- regmatches(x, regexec(paste0('id="', n, '" value="([^"]*)"'), x))[[1]]
    if (length(m) == 2) out[[n]] <- m[2]
  }
  out
}

est <- "ctl00$ContentPlaceHolder1$ddlEstado"

# Tipos de búsqueda usados: casilla 4 = "Equivalencia Terapéutica" (selector dllEquivalencia)
# y casilla 5 = "Condición de Venta" (selector ddlCondicion).
descargar_isp <- function(valor, archivo, casilla = 4, selector = "dllEquivalencia") {
  chk <- paste0("ctl00$ContentPlaceHolder1$chkTipoBusqueda$", casilla)
  sel <- paste0("ctl00$ContentPlaceHolder1$", selector)
  destino <- file.path(dir_raw, "isp", archivo)
  if (file.exists(destino)) { message("Ya existe: ", destino); return(invisible(destino)) }
  p0 <- file.path(tmp, "p0.html"); p1 <- file.path(tmp, "p1.html"); p2 <- file.path(tmp, "p2.html")
  h <- curl::new_handle(useragent = "Mozilla/5.0", timeout = 600)
  curl::curl_download(url_isp, p0, handle = h)
  # Marcar la casilla (el sitio hace una recarga automática)
  postear(h, c(setNames(list(chk, ""), c("__EVENTTARGET", "__EVENTARGUMENT")), ocultos(p0),
               setNames(list("on", "Sí"), c(chk, est))), p1)
  if (!any(grepl(selector, readLines(p1, warn = FALSE)))) stop("El sitio no mostró el selector ", selector)
  # Buscar
  postear(h, c(setNames(list("", ""), c("__EVENTTARGET", "__EVENTARGUMENT")), ocultos(p1),
               setNames(list("on", valor, "Sí", "Buscar"),
                        c(chk, sel, est, "ctl00$ContentPlaceHolder1$btnBuscar"))), p2)
  # Exportar a Excel
  tmp_xls <- file.path(tmp, "export.xls")
  postear(h, c(setNames(list("", ""), c("__EVENTTARGET", "__EVENTARGUMENT")), ocultos(p2),
               setNames(list("on", valor, "Sí", "10", "10"),
                        c(chk, sel, est, "ctl00$ContentPlaceHolder1$ImgBntExcel.x",
                          "ctl00$ContentPlaceHolder1$ImgBntExcel.y"))), tmp_xls)
  if (!grepl("^\\s*<table", paste(readLines(tmp_xls, n = 2, warn = FALSE), collapse = ""))) {
    stop("La exportación no devolvió una tabla (revisar ", tmp_xls, ")")
  }
  file.copy(tmp_xls, destino)
  message("Descargado: ", destino, " (", file.size(destino), " bytes)")
  invisible(destino)
}

# Convierte la tabla HTML exportada (codificación Windows-1252) a data.frame.
leer_export <- function(archivo) {
  x <- paste(readLines(archivo, warn = FALSE), collapse = " ")
  x <- iconv(x, from = "WINDOWS-1252", to = "UTF-8")
  filas <- regmatches(x, gregexpr("<tr>.*?</tr>", x, perl = TRUE))[[1]]
  celdas <- lapply(filas, function(f) {
    cc <- regmatches(f, gregexpr("<td[^>]*>.*?</td>", f, perl = TRUE))[[1]]
    cc <- gsub("<[^>]+>", "", cc)
    cc <- gsub("&amp;", "&", gsub("&nbsp;", " ", cc))
    trimws(gsub("\\s+", " ", cc))
  })
  celdas <- celdas[lengths(celdas) == 7]
  d <- as.data.frame(do.call(rbind, celdas), stringsAsFactors = FALSE)[, 2:7]
  names(d) <- c("registro", "nombre", "fecha_registro", "empresa", "principio_activo", "control_legal")
  d
}

tipos <- c(
  "EQUIVALENTE TERAPÉUTICO"             = "isp_registro_equivalentes.xls",
  "REFERENTE"                           = "isp_registro_referentes.xls",
  "EQUIVALENTE TERAPÉUTICO - REFERENTE" = "isp_registro_equivalentes_referentes.xls"
)

todo <- list()
for (v in names(tipos)) {
  descargar_isp(v, tipos[[v]])
  d <- leer_export(file.path(dir_raw, "isp", tipos[[v]]))
  d$condicion <- v
  todo[[v]] <- d
  message(v, ": ", nrow(d), " productos vigentes")
}
reg <- do.call(rbind, todo); rownames(reg) <- NULL
write.csv(reg, file.path(dir_proc, "isp_registro_equivalencia.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# Resumen por principio activo (nombre tal como lo registra el ISP, en mayúsculas)
reg$pa <- toupper(reg$principio_activo)
res <- aggregate(registro ~ pa + condicion, data = reg, FUN = length)
res <- reshape(res, idvar = "pa", timevar = "condicion", direction = "wide")
names(res) <- sub("^registro\\.", "n_", names(res))
res[is.na(res)] <- 0
write.csv(res, file.path(dir_proc, "isp_registro_por_principio_activo.csv"), row.names = FALSE, fileEncoding = "UTF-8")
cat("Productos:", nrow(reg), "| principios activos distintos:", nrow(res), "\n")
print(table(reg$condicion))

# Universo del registro vigente, por condición de venta (agregado en la Tarea 7b).
# Sirve de denominador: todos los productos vigentes de cada principio activo.
condiciones <- c(
  "Directa"                                   = "isp_registro_venta_directa.xls",
  "Receta Simple"                             = "isp_registro_receta_simple.xls",
  "Receta Retenida"                           = "isp_registro_receta_retenida.xls",
  "Receta Retenida con Control de Existencia" = "isp_registro_receta_retenida_control.xls",
  "Receta Cheque"                             = "isp_registro_receta_cheque.xls"
)
uni <- list()
for (v in names(condiciones)) {
  descargar_isp(v, condiciones[[v]], casilla = 5, selector = "ddlCondicion")
  d <- leer_export(file.path(dir_raw, "isp", condiciones[[v]]))
  d$condicion_venta <- v
  uni[[v]] <- d
  message(v, ": ", nrow(d), " productos vigentes")
}
uni <- do.call(rbind, uni); rownames(uni) <- NULL
# Condición de equivalencia de cada producto (vacía si no es referente ni equivalente)
uni$equivalencia <- reg$condicion[match(uni$registro, reg$registro)]
write.csv(uni, file.path(dir_proc, "isp_registro_universo.csv"), row.names = FALSE, fileEncoding = "UTF-8")
cat("Universo vigente:", nrow(uni), "productos |", length(unique(uni$registro)), "registros distintos\n")
print(table(uni$condicion_venta, !is.na(uni$equivalencia)))
