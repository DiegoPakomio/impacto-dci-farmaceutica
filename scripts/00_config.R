# 00_config.R
# Rutas y paquetes comunes. Todos los scripts se corren desde la raíz del proyecto
# (abriendo impacto-dci-farmaceutica.Rproj en RStudio o con Rscript desde esa carpeta).

dir_raw  <- file.path("data", "raw")
dir_proc <- file.path("data", "processed")
for (d in c(file.path(dir_raw, c("oecd", "sii", "isp", "ine")), dir_proc)) {
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
}

# Paquetes: solo readxl, además de R base.
if (!requireNamespace("readxl", quietly = TRUE)) {
  install.packages("readxl", repos = "https://cloud.r-project.org")
}

# pdftotext (Xpdf) viene con Git for Windows. Se usa para leer el listado del ISP.
pdftotext_bin <- Sys.which("pdftotext")
if (!nzchar(pdftotext_bin)) {
  pdftotext_bin <- "C:/Program Files/Git/mingw64/bin/pdftotext.exe"
}

# Descarga un archivo solo si no existe. method = "libcurl" para seguir redirecciones.
descargar <- function(url, destino) {
  if (file.exists(destino)) {
    message("Ya existe: ", destino)
  } else {
    message("Descargando: ", url)
    download.file(url, destino, mode = "wb", method = "libcurl", quiet = TRUE)
  }
  invisible(destino)
}

# Convierte números con punto como separador de miles (formato SII) a numérico.
num_cl <- function(x) as.numeric(gsub(",", ".", gsub(".", "", x, fixed = TRUE), fixed = TRUE))
