# Impacto de la prescripción por DCI en la industria farmacéutica chilena

¿Qué le pasaría a la industria farmacéutica en Chile si los médicos tuvieran que recetar por Denominación Común Internacional (DCI), es decir, por el nombre del principio activo y no por la marca? Este repositorio estima ese impacto para el proyecto de ley que hoy lleva la medida (Boletín 17.355-11, receta electrónica), con datos públicos y código reproducible en R.

**Resultado principal.** En el escenario base, recetar por DCI sin obligar a la farmacia a sustituir no produce un cambio detectable en la participación de los genéricos: la estimación central para Chile es de −0,9 puntos porcentuales, con un intervalo de −5,2 a 2,7. El efecto aparece cuando la ley además obliga a la farmacia a dispensar el genérico: con la experiencia de España en 2012, la participación de los genéricos sube cerca de 4,6 puntos, y los laboratorios de originales dejan de vender unos $118 mil millones al año (pesos de 2025), un 15 % de sus ventas en farmacias privadas.

## Qué contiene

El estudio tiene tres piezas:

1. **La política en Chile.** Qué propone el proyecto de ley, en qué trámite está y qué rige hoy en receta, bioequivalencia e intercambiabilidad (`docs/tarea2_politica_chile.md`).
2. **La evidencia.** Fichas de 21 estudios sobre prescripción por DCI y sustitución por genéricos (`literatura/fichas/`), y 13 países clasificados según la forma de la receta y la regla de sustitución en la farmacia (`docs/tarea4_casos_internacionales.md`).
3. **La estimación.** Tres estimaciones con datos de la OCDE: diferencias en diferencias escalonado entre países, control sintético para cada país que adoptó la medida y control sintético para Chile en 2014. Sus efectos se trasladan al mercado chileno de farmacias privadas en pesos (`docs/tarea7_estimacion.md`).

Los resultados se presentan en un PowerPoint (`presentacion/impacto_dci_industria.pptx`) y en una página web con una calculadora de escenarios (`presentacion/web/impacto_dci.html`, se abre en cualquier navegador).

## Cómo reproducirlo

Requisitos: R 4.6 o superior y los paquetes `readxl`, `curl`, `did`, `didimputation`, `HonestDiD`, `scpi`, `Synth` y `fixest` (CRAN). Para la presentación: `officer`, `mschart`, `rvg` y `flextable`. Para leer el listado del ISP se usa `pdftotext` (viene con Git for Windows o con Xpdf/Poppler).

Desde la raíz del proyecto, correr los scripts de `scripts/` en orden:

| Scripts | Qué hacen |
|---|---|
| `00_config.R`, `00b_quiebres.R` | Rutas, funciones comunes y quiebres de serie de la OCDE |
| `01` a `06` | Descargan y limpian las fuentes: OCDE, SII, ISP e INE |
| `07` | Mide la exposición del mercado chileno a la medida |
| `08` a `10` | Las tres estimaciones (piezas A, B y C) |
| `11` | Traslado a Chile, escenarios y montos en pesos |
| `12`, `13` | Generan el PowerPoint y la web interactiva |

Los datos crudos no se versionan: `01_descargar_fuentes.R` los baja de sus fuentes oficiales. El catálogo, con URL, fecha de descarga y condiciones de uso de cada uno, está en `data/README.md`. Los datos procesados sí están en el repositorio.

## Estructura

```
docs/            la política, la evidencia, la estrategia empírica y las decisiones fechadas
docs/fuentes/    normas y documentos oficiales citados (Chile y otros países)
literatura/      una ficha por estudio y referencias.bib (los PDF no se versionan)
data/            datos procesados y catálogo de fuentes
scripts/         código en R, numerado en orden de ejecución
presentacion/    PowerPoint y web interactiva
```

Las decisiones de diseño, cada una con su fecha y su motivo, están en `docs/decisiones.md`.

## Autor

Diego Pakomio, estudiante de Ingeniería Comercial, mención Economía, Facultad de Economía y Negocios, Universidad de Chile. Septiembre de 2026.
