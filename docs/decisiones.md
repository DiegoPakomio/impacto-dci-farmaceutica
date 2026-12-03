# Registro de decisiones

## 2026-09-24

- **D1. Repositorio.** Se crea `impacto-dci-farmaceutica` en `D:\Diego\Desktop`, junto a los otros proyectos de investigación. Remoto privado en GitHub.
- **D2. Lenguaje.** R, por continuidad con los otros proyectos. Se revisa si algún paquete necesario solo existe en Python o Stata.

- **D3. Escenario base de la política.** Se proyecta el texto del Boletín 17.355-11 aprobado por la Comisión de Salud del Senado (comparado del 23-09-2026): prescripción obligatoria por DCI con marca opcional a modo de información, intercambio por bioequivalente solo a solicitud del paciente (inciso segundo del artículo 101 sin cambios) y excepción para medicamentos de tres o más principios activos. Escenarios alternativos: receta "exclusivamente" por DCI (indicación N° 3, senador Gahona) y sustitución obligatoria por el farmacéutico. Motivo: es el texto con respaldo del Ejecutivo y aprobado 5 a 0 en comisión; las alternativas acotan el rango si el proyecto cambia en su tramitación. Ver `docs/tarea2_politica_chile.md`, sección 4.

- **D4. Fuentes sin Transparencia.** Diego pidió conseguir solo datos de acceso público, sin solicitudes por Ley de Transparencia (Tarea 5). También autorizó usar el buscador público del registro sanitario del ISP (`scripts/06_isp_registro.R`).

- **D5 (aprobada por Diego el 2026-09-24). Estrategia empírica.** Identificación con reformas de otros países (DiD escalonado de Callaway y Sant'Anna en la OCDE, control sintético por país) y con la Ley 20.724 de 2014 en Chile (control sintético). Diseño fijado antes de mirar resultados post-reforma. Detalle en `docs/tarea6_estrategia_empirica.md`. Diego aclaró que no hace falta usar Bartik: el traslado a Chile es una ponderación simple por exposición, sin presentarlo como shift-share.
- **D6. Medida principal.** Participación de genéricos en **valor**; volumen como secundaria (Diego, 2026-09-24).
- **D7. Herramientas.** Se consultó la skill `aer-statspai` por pedido de Diego (sin objetivo de paper AEJ, solo la mejor herramienta). Su motor (StatsPAI) es Python y exige contrastar con la implementación nativa, así que se usa R directo: `did` (Callaway y Sant'Anna), `didimputation` (Borusyak, Jaravel y Spiess, como robustez), `HonestDiD` (Rambachan y Roth), `scpi` (control sintético con intervalos de predicción, para piezas B y C) y `Synth` como contraste. `synthdid` y `augsynth` no están en CRAN y no hay Rtools, así que no se usan. Inferencia por permutación de fechas de adopción programada a mano.
- **D8. Clasificación de países y cohortes (Tarea 7a, antes de estimar).** Tabla en `data/manual/tratamiento_paises.csv`, con fuente por país. Regla de fechas: el primer año tratado es el año en que la norma rige al menos 6 meses; si no, el siguiente. Cambios respecto de la Tarea 6, todos por verificación de normas y cobertura, no por resultados:
  - **Entran:** Estonia (2010) y Eslovaquia (2012).
  - **Sale Portugal:** DCI obligatoria desde 2000-2002, sin años previos. Su reforma de 2012 cambia la regla de farmacia y queda para escenarios alternativos.
  - **Sale Letonia del análisis principal:** ya era obligatoria para pacientes nuevos en 2017. Queda como robustez con 2020.
  - **Salen Grecia, Australia, Rumania y Perú:** por cobertura.
  - **Salen Canadá, Japón y Nueva Zelanda:** norma no verificada o control contaminado.
  - **Cohortes finales:** Estonia 2010, España 2012, Eslovaquia 2012, Italia 2012 → 2013 (vigente desde agosto 2012), Francia 2015.
  - **Transparencia:** al revisar los años con datos de Australia se vieron sus valores 2023-2025 (posteriores a su reforma). No influyó en la decisión, porque Australia se excluye por no tener datos entre 2008 y 2022.
  - **Serie por país:** se eligió solo por cobertura, con prioridad farmacia comunitaria > total > tercer pagador, exigiendo años previos a la cohorte.

## 2026-09-25

- **D9. Resultado de la pieza A (Tarea 7c).** [Actualizado por D11: con la corrección de quiebres el promedio es +2,56 pp (IC 95% −1,8 a 6,9; permutación p = 0,19) y la prueba de tendencias previas sigue rechazando (p = 0,011); sigue no concluyente.] La prueba de tendencias previas fijada de antemano rechaza tendencias paralelas (p = 0,002 en valor). El efecto promedio (−0,37 pp, IC 95% −6,5 a 5,7; permutación p = 0,86) se reporta como **no concluyente**, no como efecto nulo. No se cambió la especificación después de ver los resultados. Se sigue con la pieza B (control sintético por país), prevista en el diseño para este caso.

- **D10. Especificación de la pieza B (fijada antes de estimar).**
  - **Unidades:** Estonia 2010, España 2012, Eslovaquia 2012, Italia 2013 y Francia 2015 (evidencia para el escenario base). Portugal 2012 va aparte, como reforma de la regla de farmacia (B3), solo para escenarios alternativos.
  - **Ventana:** años previos desde max(inicio de la serie, cohorte − 8) hasta cohorte − 1; años posteriores desde la cohorte hasta min(cohorte + 5, último año).
  - **Donantes:** los 15 controles de D8 con datos completos en la ventana, en su serie designada.
  - **Especificación principal:** pesos no negativos que suman 1 (simplex), con constante. La constante permite que el nivel difiera, porque las series vienen de mercados distintos, pero exige que la trayectoria calce. Robustez: sin constante.
  - **Efecto:** promedio de la brecha en los años posteriores.
  - **Inferencia:** intervalos de predicción de `scpi` y placebos en el espacio (cada donante como tratado, ratio de RMSPE posterior sobre previo, p = rango / (N + 1)).
  - **Medidas:** valor como principal, volumen como secundaria.

- **D11. Quiebres de serie documentados por la OCDE (corrección posterior a ver resultados).**
  - **Cómo se detectó:** en la pieza B, Eslovaquia mostró una caída de 41,5% a 21,6% entre 2015 y 2016. La nota metodológica de la OCDE ("Generic drug market") documenta un quiebre en 2016 por cambio de fuente.
  - **Revisión sistemática:** se revisaron las notas de todos los países de la muestra y se registraron los quiebres en `data/manual/quiebres_oecd.csv` (columna `aplica`). Afectan a:
    - tratados: Eslovaquia 2016, España 2014 e Italia 2011;
    - controles: Alemania 2004 y 2018, Irlanda 2013, Luxemburgo 2010 y 2021, y Suiza 2016.
  - **Regla, aplicada igual a todos:** una serie con quiebre se divide en segmentos.
    - En la pieza A, cada segmento es una unidad y los tratados conservan solo el segmento que contiene su cohorte.
    - En la pieza B, la ventana se corta en el quiebre y los donantes con un quiebre dentro de la ventana quedan fuera.
  - **Qué se reporta:** la versión corregida es la principal. La versión sin corregir queda guardada (`output/tablas/sin_quiebres_*.csv` y registro en `docs/tarea7_estimacion.md`) y se reproduce con `corregir_quiebres <- FALSE`.
  - **Costo:** Italia queda con solo 2 años previos (2011-2012) y España con 2 posteriores (2012-2013).

- **D12. Especificación de la pieza C, Chile 2014 (fijada antes de estimar).**
  - **Tratamiento:** Ley 20.724, publicada el 14-02-2014. Su único artículo transitorio da seis meses para ajustar los incentivos del artículo 100; el artículo 101 rige desde la publicación. Con la regla de D8, la cohorte es 2014 (`docs/fuentes/ley20724_vigencia_bcn_2026-09-25.txt`). Se estima el efecto del paquete de 2014, no el de la DCI sola.
  - **Serie de Chile:** farmacias comunitarias, 2000-2025 (IQVIA vía OCDE). La OCDE no documenta quiebres para Chile en esta serie. El salto de las ventas entre 2010 y 2011 está en otra base (ventas farmacéuticas) y se revisa en la 7f.
  - **Donantes:** controles de D8 con el mismo régimen de DCI y de sustitución en 2011 (Vogler et al. 2012, tabla 3) y en 2017 (OMS 2018, tabla 4.8). Así se aplica la regla de la Tarea 6 ("sin reformas de genéricos entre 2012 y 2016") con fuente, en `data/manual/regimen_donantes_2011_2017.csv`.
    - Salen Bélgica e Irlanda, que cambiaron su regla de sustitución.
    - Salen Suiza y Turquía, que no están en Vogler 2012 y no se pueden verificar.
    - Salen los países tratados de las piezas A y B.
    - Luego se aplican las reglas de D10 y D11: datos completos en la ventana y ningún quiebre dentro de ella.
  - **Ventana principal:** 2007-2013 antes y 2014-2019 después, con 6 donantes (Dinamarca, Finlandia, Países Bajos, Noruega, Eslovenia y Suecia).
    - La regla de D10 (hasta 8 años previos) daría 2006-2013, pero deja solo 4 donantes, porque Dinamarca y Finlandia parten en 2007.
    - Se fija la ventana previa más larga, dentro del tope de D10, que deje al menos 5 donantes. Se decidió solo con la cobertura de años, sin mirar valores.
    - La Tarea 6 hablaba de 14 años previos (2000-2013); con esos años solo quedan 3 donantes.
  - **Especificación:** la de D10 (pesos simplex con constante; efecto = promedio de la brecha posterior; intervalos de predicción de `scpi`; placebos en el espacio con el ratio de RMSPE).
  - **Robustez, fijada de antemano:**
    - sin constante;
    - ventana previa corta, 2010-2013 (entran Austria, Chequia y Luxemburgo: 9 donantes);
    - ventana de D10 al pie de la letra, 2006-2013 (4 donantes);
    - ventana posterior corta, 2014-2017 (entran Alemania y Reino Unido: 8 donantes);
    - dejar fuera, uno a uno, a cada donante con peso positivo;
    - placebo en el tiempo: fecha falsa 2011, con 2007-2010 como años previos y 2011-2013 como posteriores.
  - **Medidas:** valor como principal, volumen como secundaria. El salto de volumen entre 2017 y 2018 (84,2% a 88,2%, visto en la Tarea 5) no está documentado como quiebre. Por eso el volumen se lee también con la ventana posterior corta (2014-2017), que lo deja fuera.
  - **Transparencia:** la serie chilena completa se vio en la Tarea 5, al describir los datos, antes de diseñar esta pieza. Todavía no se ha visto el Chile sintético ni sus brechas.
  - **Nota de ejecución:** en el placebo en el tiempo, la regla de donantes se aplica a su propia ventana (2007-2013), así que entran también Alemania y Reino Unido (8 donantes).

- **D13. Resultado de la pieza C (Tarea 7e).**
  - **Valor:** −0,90 pp (intervalo de predicción −5,2 a 2,7; placebos p = 0,57). Entre −1,5 y +0,3 en todas las especificaciones que ajustan. El placebo en el tiempo da +0,9, dentro del ruido. Se lee como **sin efecto detectable** del paquete de 2014.
  - **Volumen:** se reporta pero no se usa en el traslado. El placebo en el tiempo, fijado de antemano, da −4,4 pp antes de la ley: Chile se estanca desde 2010 mientras los donantes suben.
  - Detalle en `docs/tarea7_estimacion.md`, sección 7e.

- **D14. Reglas del traslado a Chile (Tarea 7f, fijadas antes de calcular).**
  - **Medida:** participación de genéricos en valor (D6). El volumen no se traslada (D13).
  - **Efecto por escenario (τ), con sus intervalos:**
    - **Base (A2 + B1):** pieza C (Chile 2014) y Francia (pieza B), como fijó la Tarea 6.
    - **Alternativo 1 (A3 + B1):** las mismas fuentes, sin descuento por exposición ("exposición completa", Tarea 6).
    - **Alternativo 2 (sustitución obligatoria):** España (pieza B) como referencia, y el promedio de la pieza A como alternativa marcada como no concluyente. Portugal e Italia no se usan porque no fueron informativos (7d).
  - **Exposición:**
    - Los efectos medidos en otros países se trasladan como ΔS = τ × Ē, suponiendo que allá se midieron con exposición completa. Ē = 0,782 es la exposición chilena ponderada por ventas (7b).
    - La pieza C se midió en el propio mercado chileno y se usa sin ajuste.
    - Como Ē es una cota superior, el ΔS trasladado también lo es.
    - El monto se reparte entre las nueve clases ATC con ventas de la OCDE en proporción a peso en ventas × exposición.
  - **Mercado relevante: farmacias privadas**, donde IQVIA mide la participación de genéricos.
    - Desde 2011 las ventas de la OCDE para Chile suman compras públicas (quiebres documentados en 2011 y 2018, nota "Total pharmaceutical sales" de la OCDE).
    - Tamaño 2025 = 0,60 × ventas OCDE 2025. El 0,60 es la participación de las farmacias en el mercado nacional en 2018 según la FNE (2020, tabla 3: 43,25 de 71,97 millones de UF).
    - Sensibilidad: el mismo tamaño × 1,19, por si el total de la OCDE no incluyera IVA. Se chequea comparando el total OCDE 2018 con el de la FNE, que viene neto de IVA.
  - **De participación a pesos:**
    - **Modelo:** cambio de cajas de originales a genéricos del mismo medicamento, con precios y volumen total constantes.
    - **Ventas que pierden los originales:** V = ΔS·T / [1/r + s'(1 − 1/r)], con s = 64,6% (2025) y s' = s + ΔS.
    - **Ventas que ganan los genéricos:** V/r. **Ahorro de los hogares:** V(1 − 1/r).
    - **Razón de precios dentro del mismo medicamento, r = 2:** FNE (2020, gráfico 19), referente frente a bioequivalente, ventas minoristas 2015-2019.
    - **Sensibilidad de r:** 1,43 (Danzon et al. 2015: genéricos unos 30% más baratos) y 3 (FNE 2020, gráfico 18: con marca frente a sin marca).
    - **No se usa la razón de ~5 de la Tarea 6.** Sale de cifras agregadas de la OCDE y mezcla moléculas distintas: los originales se concentran en medicamentos caros y protegidos.
  - **Reparto en la cadena:**
    - **IVA:** 19% sobre el precio neto.
    - **Farmacias:** margen bruto de 38% del precio neto, igual para originales y genéricos. Es el centro del rango de las grandes cadenas en 2015-2018 (FNE 2020, gráfico 51: cerca de 35% a 41%).
    - **Laboratorios e importadores:** el resto, que incluye la distribución mayorista.
  - **Contexto:** los montos se comparan con las ventas del SII 2024 de fabricación, venta mayorista y farmacias, con la salvedad de que el SII clasifica a las empresas por su actividad principal.

## Preguntas abiertas

- **P1. Estrategia de identificación (Tarea 6).** Idea inicial de Diego: un instrumento shift-share (Bartik) u otra variable instrumental. Punto a resolver: un Bartik identifica efectos a partir de variación en la exposición que ya ocurrió, y en Chile la política aún no se aplica. Lo más probable es que el efecto haya que estimarlo en países que sí la adoptaron y después trasladarlo a Chile ponderando por la exposición de cada mercado (por ejemplo, la participación de marcas por principio activo). Eso se parece más a una proyección con pesos de exposición que a una variable instrumental en sentido estricto. Se decide cuando se sepa qué evidencia y qué datos hay (Tareas 3 a 5).
  **Cerrada el 2026-09-24:** no se usa Bartik (Diego). El efecto se identifica con reformas de otros países y se traslada a Chile con una ponderación simple por exposición (D5).
