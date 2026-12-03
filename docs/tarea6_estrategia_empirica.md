# Tarea 6. Estrategia empírica

**Aprobada por Diego el 24-09-2026**, con dos precisiones:

- No se usa Bartik. El traslado a Chile de la sección 4 es una ponderación simple por exposición.
- La medida principal es la participación en valor.

Las cohortes de la pieza A se actualizaron al verificar las normas (decisión D8 y `docs/tarea7_estimacion.md`, parte 7a).

Propuesta original del 24-09-2026: El diseño queda fijado **antes** de mirar la trayectoria de los genéricos después de cada reforma. Hasta ahora solo se revisó qué datos existen y qué años cubren (Tarea 5), no los resultados. Si Diego aprueba, este documento funciona como plan previo al análisis y cualquier cambio posterior queda registrado en `docs/decisiones.md` con su motivo.

## 1. Pregunta y estimando

**Pregunta:** ¿cuánto cambiaría el mercado farmacéutico chileno si la receta pasa a ser obligatoriamente por DCI, con marca opcional y sin sustitución obligatoria (escenario base, D3)?

**Resultado principal:** la participación de genéricos en farmacias, en valor y en volumen. Es el único resultado con series comparables entre países (OCDE).

**Traducción a la industria:** con esa participación se calcula cuánto facturarían menos los productos originales y cuánto más los genéricos, en pesos, usando el tamaño del mercado chileno (OCDE) y el peso de cada eslabón (SII).

**Lo que el estudio no puede medir con datos públicos:**

- **El reparto entre similares de marca y genéricos sin marca.** Es probablemente el margen principal en Chile, pero la serie chilena los junta.
- **Efectos por laboratorio o sobre el empleo.**

## 2. Qué pasa con el instrumento de Bartik (pregunta abierta P1)

Un Bartik como variable instrumental necesita que la política ya haya ocurrido en Chile con intensidad distinta entre mercados. Además exige:

- **O participaciones iniciales exógenas** (Goldsmith-Pinkham, Sorkin y Swift 2020);
- **o muchos shocks independientes** (Borusyak, Hull y Jaravel 2022).

Aquí no se cumple ninguna de las dos condiciones:

- la DCI obligatoria no ha ocurrido en Chile, así que no hay variación que instrumentar;
- las participaciones por molécula que usaría el Bartik solo existen en IQVIA.

**Propuesta:** usar la estructura shift-share para **proyectar**, no para identificar. El efecto causal se identifica con las reformas de otros países (sección 3). La fórmula del Bartik (efecto × exposición de cada mercado, sumado con ponderadores) se usa después para trasladar ese efecto a Chile (sección 4). Así se conserva la intuición de Diego y el supuesto que sostiene el traslado queda a la vista.

## 3. Identificación: tres piezas

### Pieza A (principal): diferencias en diferencias con adopción escalonada en países de la OCDE

**Unidades:** países de la OCDE con serie de participación de genéricos (`oecd_genericos.csv`).

**Tratamiento:** paso a DCI obligatoria. Cohortes previstas, con los años de la Tarea 4:

| País | Año de adopción | Régimen en farmacia |
|---|---|---|
| España | 2011 | B4, cambio obligatorio al más barato |
| Portugal | 2012 | B3, el más barato por defecto |
| Italia | 2012 | B3 |
| Francia | 2015 | B2, sustitución a iniciativa del farmacéutico |
| Letonia | 2020 | B4 |

Grecia (2012) queda fuera porque su serie parte en 2012, sin años previos.

**Controles:** países que nunca adoptaron la DCI obligatoria en el período, más los que aún no la adoptan. Antes de estimar hay que verificar la norma de cada uno de los 31 países; los dudosos se excluyen, no se asumen.

**Resultado:** participación de genéricos en valor y en volumen, por separado. En cada país se usa una sola serie consistente, con la regla fijada de antemano: farmacia comunitaria si cubre la ventana; si no, mercado total; si no, tercer pagador.

**Estimador:** Callaway y Sant'Anna (2021) con controles nunca tratados y aún no tratados, agregado como event study (−5 a +5 años). No se usa TWFE, porque la adopción es escalonada. Como robustez, el estimador de imputación de Borusyak, Jaravel y Spiess (2024).

**Inferencia:**

- Con solo 5 países tratados, el error estándar agrupado por país no es confiable.
- Se reporta inferencia por permutación: se reasignan las fechas de adopción a países de control y se compara el efecto real con esa distribución.
- Se agrega wild cluster bootstrap como complemento.
- Los resultados se leen como sugestivos, no como decisivos.

**Diagnósticos:**

- Prueba conjunta de coeficientes previos a la reforma.
- Sensibilidad de Rambachan y Roth (2023) a desvíos de tendencias paralelas.
- Efecto por cohorte, sin agregar antes de mostrarlo.
- Descomposición de Goodman-Bacon, solo para documentar por qué no se usa TWFE.

**Supuesto de identificación:** sin la reforma, la participación de genéricos de los países que adoptaron la DCI obligatoria habría evolucionado en paralelo a la de los países que aún no la adoptaban.

### Pieza B (robustez y heterogeneidad): control sintético por país

Para cada país tratado se construye un control sintético aumentado (Ben-Michael, Feller y Rothstein 2021) o un DiD sintético (Arkhangelsky et al. 2021). El donante es el conjunto de controles de la pieza A.

**Inferencia:** placebos en el espacio (cada donante como si fuera tratado, con el ratio de RMSPE posterior sobre previo) y placebos en el tiempo (fechas falsas previas).

**Para qué sirve:** muestra el efecto de cada país por separado. Eso importa porque los regímenes de farmacia difieren (B2, B3, B4) y porque Francia (A2 + B2) es el caso más cercano al escenario base.

### Pieza C (ancla chilena): Ley 20.724 de 2014

Chile ya tuvo una reforma parecida al escenario base.

- **Qué cambió en 2014:** la DCI entró a la receta a modo de información y apareció el cambio a bioequivalente a pedido del paciente (A0 → A1 + B1).
- **Diseño:** un control sintético para Chile en 2014, con donantes de la OCDE sin reformas de genéricos entre 2012 y 2016. Hay 14 años previos (2000-2013).
- **Qué entrega:** el efecto del régimen B1 en el propio mercado chileno. Sirve de cota inferior y de contraste con Mansilla et al. (2019).
- **Límite:** en esos mismos años la ley incluyó otras medidas (químico farmacéutico presente todo el horario, prohibición de incentivos) y avanzaba la exigencia de bioequivalencia. El resultado es el del paquete de 2014, no el de la DCI sola.

**Supuesto de identificación:** el Chile sintético, construido con países sin reformas de genéricos entre 2012 y 2016, reproduce la trayectoria que Chile habría seguido sin la Ley 20.724.

## 4. Traslado a Chile y escenarios

### 4.1 Proyección por exposición

El cambio proyectado en la participación de los originales en Chile es:

> ΔS = Σₖ wₖ · τ · Eₖ

- **wₖ:** peso de la clase terapéutica k en las ventas chilenas (OCDE, ventas por grupo ATC).
- **Eₖ:** exposición de la clase k. Es la proporción de sus principios activos con al menos un bioequivalente vigente en el registro del ISP, y alternativamente el número de bioequivalentes por referente. Para construirla hay que normalizar los nombres de principio activo y asignarles su código ATC.
- **τ:** efecto por unidad de exposición, tomado de las piezas A a C según el escenario.

Los medicamentos con tres o más principios activos quedan fuera, igual que en el proyecto de ley.

**Supuesto de traslado (no de identificación):** un efecto medido en otros países aplica a Chile en proporción a su exposición. Es el supuesto más débil del estudio y se dice explícitamente. En Europa los medicamentos los reembolsa un tercero, mientras que en Chile los paga sobre todo el hogar en la farmacia, así que los incentivos del paciente y del farmacéutico no son iguales.

### 4.2 Escenarios fijados de antemano

| Escenario | Régimen | τ se toma de |
|---|---|---|
| Base (D3) | A2 + B1 | Pieza C (Chile 2014) como cota inferior y Francia (pieza B) como cota superior |
| Alternativo 1: receta exclusiva por DCI | A3 + B1 | Igual que el base, con exposición completa (sin marca en la receta) |
| Alternativo 2: sustitución obligatoria | A2/A3 + B3/B4 | Pieza A agregada; Portugal, Italia y España en la pieza B |

El resultado se presenta como un rango, no como un número único.

### 4.3 De participación a pesos

**Paso 1: diferencia de precio entre originales y genéricos.** Se deriva de las propias cifras de la OCDE para Chile (participación en valor frente a volumen). Como ilustración, con los datos de 2025:

- Los originales tienen 35,4% del valor y 9,8% de las cajas.
- Los genéricos tienen 64,6% del valor y 90,2% de las cajas.
- El precio medio por caja de un original sería (35,4 / 9,8) / (64,6 / 90,2) ≈ 5 veces el de un genérico.

En la Tarea 7 este número sale de un script y se compara con Danzon et al. (2015) y con los informes de CLAPES UC. Mide cajas, no dosis, así que es una aproximación.

**Paso 2: facturación que cambia de manos.** ΔS por las ventas del mercado chileno ($3,66 billones en 2025, OCDE) da la facturación que pasaría de originales a genéricos y el ahorro para los hogares. Luego se reparte entre fabricación, distribución y farmacias con los pesos del SII, con la salvedad de que el SII clasifica a las empresas por su actividad principal.

## 5. Amenazas y respuesta

| Amenaza | Dónde afecta | Respuesta prevista |
|---|---|---|
| Reformas en paquete: España, Portugal e Italia adoptaron la DCI en plena crisis, junto con recortes, precios de referencia y cambios de copago | Pieza A | Efectos por país (pieza B); controles con crisis parecida; reportar que el efecto es del paquete y no de la DCI sola |
| Pocos tratados (5) | Pieza A | Inferencia por permutación; conclusiones sugestivas |
| Series no comparables entre países (mercado, valor o volumen, definición de genérico) | Pieza A | Una serie por país, fijada con la regla de la sección 3; diferencias dentro de cada país, nunca niveles entre países |
| Tendencia al alza de los genéricos en todos los países | Piezas A y C | Pruebas previas conjuntas y sensibilidad de Rambachan y Roth |
| Quiebres de fuente en la serie chilena (ventas 2010-2011, volumen 2017-2018) | Pieza C y traslado | Revisarlos antes de estimar; si son quiebres, acortar la ventana o usar solo valor |
| Anticipación (leyes anunciadas antes de regir) | Todas | Fecha de tratamiento en el año de vigencia y chequeo de efectos en el año previo |
| Diferencias de sistema (reembolso europeo frente a pago de bolsillo en Chile) | Traslado | Declararlo como supuesto; usar la pieza C como ancla local |
| Margen invisible (similares frente a genéricos sin marca) | Traslado | Declararlo como límite; no proyectar ese reparto |

## 6. Lo que falta para ejecutar (Tarea 7)

1. **Clasificar los 31 países.** Norma y año de DCI obligatoria de cada uno, con fuente. Hoy solo están verificados los de la Tarea 4.
2. **Preparar la exposición chilena.** Normalizar los nombres de principio activo del ISP y asignar códigos ATC. Hay que buscar una fuente pública de códigos ATC `[POR VERIFICAR]`.
3. **Instalar paquetes de R:** `did` (Callaway y Sant'Anna), `synthdid`, `HonestDiD` y uno de control sintético aumentado (`augsynth` está en GitHub, no en CRAN).
4. **Revisar los quiebres** de la serie chilena.

## 7. Decisiones que se piden a Diego

1. **Bartik:** ¿aprueba usar el shift-share como proyección y no como variable instrumental? Esto cerraría P1.
2. **Diseño:** ¿aprueba las piezas A (principal), B y C?
3. **Pre-especificación:** ¿aprueba que el diseño quede fijado antes de mirar resultados, con cambios registrados en `docs/decisiones.md`?
4. **Medida principal:** ¿valor, volumen o las dos en igualdad? La propuesta es valor como principal, porque es lo que importa para la industria, y volumen como secundaria.
