# 05_ine.R
# Ponderaciones de los medicamentos en la canasta del IPC base 2023 (INE).
# Salida: data/processed/ine_canasta_medicamentos_2023.csv

source("scripts/00_config.R")

k <- as.data.frame(readxl::read_excel(file.path(dir_raw, "ine", "ine_canasta_ipc_2023.xlsx"),
                                      sheet = 1, col_names = FALSE, .name_repair = "minimal"))
names(k) <- c("nivel", "d", "g", "c", "sc", "p", "glosa", "ponderacion")[seq_len(ncol(k))]
k <- k[-1, ]
k$ponderacion <- as.numeric(k$ponderacion)

# Grupo 6.1: medicamentos y productos para la salud
med <- k[which(k$d == "6" & k$g == "1"), c("nivel", "d", "g", "c", "sc", "p", "glosa", "ponderacion")]
write.csv(med, file.path(dir_proc, "ine_canasta_medicamentos_2023.csv"), row.names = FALSE, fileEncoding = "UTF-8")
print(med, row.names = FALSE)
