# Tarea 7. Estimación y proyección para Chile

La Tarea 7 se hace por partes. Este documento se completa a medida que se cierra cada una.

| Parte | Contenido | Estado |
|---|---|---|
| 7a | Clasificación de países (tratados, controles, excluidos) y herramientas | hecha (2026-09-24) |
| 7b | Exposición chilena: normalizar principios activos del ISP y asignar códigos ATC | hecha (2026-09-24) |
| 7c | Pieza A: DiD escalonado (Callaway y Sant'Anna) en valor y volumen | hecha (2026-09-25), corregida por quiebres (D11): no concluyente |
| 7d | Pieza B: control sintético por país tratado | hecha (2026-09-25) |
| 7e | Pieza C: Chile 2014 con control sintético | hecha (2026-09-25): sin efecto detectable en valor; volumen no informativo |
| 7f | Traslado a Chile, escenarios y cálculo en pesos | hecha (2026-09-25) |

## 7a. Clasificación de países y herramientas

### Herramientas

Diego pidió consultar una skill de AER para elegir la mejor herramienta, sin objetivo de paper.

- **Skill consultada:** `aer-statspai`. Su motor (StatsPAI) está en Python, que no está instalado, y la propia skill exige contrastar cada resultado con la implementación de referencia en el lenguaje nativo.
- **Decisión:** usar R directo, con paquetes de CRAN:
  - **Pieza A:** `did` (Callaway y Sant'Anna 2021), con `didimputation` (Borusyak, Jaravel y Spiess 2024) como contraste. `HonestDiD` (Rambachan y Roth 2023) para la sensibilidad a tendencias.
  - **Piezas B y C:** `scpi` (Cattaneo, Feng, Palomba y Titiunik). Es control sintético con intervalos de predicción y sirve para una o varias unidades tratadas. `Synth` como contraste clásico.
  - **Inferencia con pocos tratados:** permutación de fechas de adopción entre países, programada a mano.
- **Descartados:** `synthdid` y `augsynth` no están en CRAN y no hay Rtools para compilarlos.

### Clasificación de los 30 países con serie en valor

La tabla completa está en `data/manual/tratamiento_paises.csv`. Para cada país trae:

- el estatus de la DCI en 2011 (Vogler 2012), en 2017 (OMS 2018, tabla 4.8) y reciente (Vander Stichele et al. 2026);
- la norma y la fecha de vigencia de los tratados;
- la serie usada;
- el motivo de cada exclusión.

**Tratados (cohorte = primer año con al menos 6 meses de vigencia):**

| País | Cohorte | Norma | Serie en valor |
|---|---|---|---|
| Estonia | 2010 | Reglamento de recetas, §5-6 (RTL 2010, 10, 180), vigente desde el 08-03-2010 | Comunitaria 2006-2025 |
| España | 2012 | RDL 9/2011, art. 85, vigente desde noviembre de 2011 | Tercer pagador 2000-2025 |
| Eslovaquia | 2012 | DCI obligatoria desde diciembre de 2011 (Vogler 2012); norma primaria `[POR VERIFICAR]` | Comunitaria 2000-2024 |
| Italia | 2013 | DL 95/2012, art. 15 c. 11-bis, vigente desde agosto de 2012 | Comunitaria 2004-2025 |
| Francia | 2015 | Code de la santé publique L5121-1-2, vigente desde el 01-01-2015 | Comunitaria 2010-2024 |

**Controles (15):** Austria, Bélgica, Chequia, Alemania, Dinamarca, Finlandia, Reino Unido, Irlanda, Luxemburgo, Países Bajos, Noruega, Eslovenia, Suecia, Suiza y Turquía.

- En todos, la DCI no era obligatoria ni en 2011 ni en 2017.
- Solo siete tienen además confirmación reciente: Austria, Bélgica, Alemania, Países Bajos, Noruega, Finlandia y Suecia. Se usarán como grupo de control restringido en una robustez.
- Irlanda cambió su régimen de farmacia en el período (la sustitución pasó de no permitida a permitida) y queda marcada.

**Excluidos (10) y por qué:**

- **Portugal:** DCI obligatoria desde 2000-2002, sin años previos. Su reforma de 2012 cambia la regla de farmacia y se usa solo en escenarios alternativos.
- **Grecia:** sin datos antes de 2012.
- **Letonia:** ya era obligatoria para pacientes nuevos antes de 2017. Se usa solo como robustez con 2020.
- **Australia:** sin datos entre 2008 y 2022.
- **Rumania y Perú:** 1 o 2 años de datos.
- **Chile:** es el objetivo y se usa en la pieza C.
- **Canadá, Japón y Nueva Zelanda:** norma no verificada. Además, Canadá tiene series fragmentadas, Japón aplica una política intensa de genéricos y Nueva Zelanda tiene una serie corta.

### Cambios respecto de la Tarea 6

Hay que dejar dos cosas registradas:

- **Qué cambió y por qué.** El conjunto de tratados cambió por la verificación de normas, no por resultados: entraron Estonia y Eslovaquia, y salieron Portugal y Letonia. Queda registrado en la decisión D8.
- **Un vistazo a valores posteriores a una reforma.** Al revisar los años disponibles de Australia se vieron sus valores 2023-2025, posteriores a su reforma. No influye en nada, porque Australia se excluye por falta de datos.

### Limitaciones de la clasificación

- **Series de distinto tipo.** Las series no son del mismo mercado en todos los países (farmacia comunitaria, total o tercer pagador). Por eso se comparan cambios dentro de cada país, no niveles.
- **Controles sin confirmación reciente.** En ocho de los quince no hay fuente posterior a 2017.
- **Norma de Eslovaquia.** Se apoya en Vogler (2012) y la OMS (2018); falta la norma primaria.

## 7b. Exposición del mercado chileno

Scripts: `scripts/06_isp_registro.R` (descarga) y `scripts/07_exposicion_chile.R` (cálculo). Todas las cifras de esta sección salen de esos scripts.

### Datos

**Universo del registro.** Para tener el denominador (todos los productos de cada principio activo), el buscador del ISP se consultó por condición de venta. Así se obtuvo el universo de productos vigentes, 9.211, y a cada uno se le agregó su condición de equivalencia.

**Alcance del escenario base: 7.645 productos.** Se quedan los productos con receta (8.002) que tienen uno o dos principios activos. Quedan fuera:

- los 1.209 de venta directa;
- los 244 con tres o más principios activos, que el proyecto de ley excluye;
- los 113 sin principio activo informado.

**Códigos ATC.** Salen de Wikidata (CC0), que trae los códigos ATC con sus nombres en español.

- **Normalización:** los nombres del ISP se pasan sin tildes y sin sales ("LOSARTÁN POTÁSICO" → "LOSARTAN").
- **Búsqueda:** primero por nombre en español; si no calza, por reglas hacia el inglés (-ina → -ine, -ona → -one) y, como último paso, por palabra, siempre que todos los candidatos compartan clase.
- **Combinaciones:** toman el código del primer componente que calce.
- **Sustancias con varios códigos:** se decide por la forma farmacéutica (oftálmica, tópica, vaginal, inhalatoria) y, si no hay pista, por un orden de preferencia de clases.
- **Revisión:** se revisaron dos muestras de 40 productos. La primera mostró errores sistemáticos (corticoides sistémicos clasificados como de uso bucal, etinilestradiol como antineoplásico), que se corrigieron en el orden de preferencia.

**Cobertura.** El 93,0% de los productos del alcance tiene código ATC. Lo que queda sin código es sobre todo biológicos, vacunas y minerales (inmunoglobulinas, insulinas, albúmina, hierro), que igual no admiten intercambio por bioequivalente.

### Medida de exposición

Un principio activo (o par) se considera **expuesto** si tiene al menos un bioequivalente vigente y al menos dos productos registrados, es decir, si hay entre qué elegir con la receta por DCI.

**Por principio activo:**

- 479 de 1.235 principios activos o pares están expuestos.
- Esos 479 concentran 5.540 de los 7.645 productos del alcance.
- La mediana de bioequivalentes por principio activo expuesto es 4.
- Los más expuestos son metformina (84 bioequivalentes), rivaroxabán (77), pregabalina (58), quetiapina (58) y rosuvastatina (50).

**Por clase ATC de nivel 1** (`data/processed/exposicion_clase_atc.csv`):

| Clase | Productos | Proporción de productos en principios expuestos | Peso en ventas 2025 (OCDE) |
|---|---|---|---|
| N Sistema nervioso | 1.501 | 0,873 | 15,2% |
| C Cardiovascular | 920 | 0,861 | 6,3% |
| J Antiinfecciosos | 688 | 0,849 | 12,0% |
| A Digestivo y metabolismo | 666 | 0,716 | 20,2% |
| R Respiratorio | 477 | 0,660 | 9,4% |
| G Genitourinario y hormonas sexuales | 398 | 0,756 | 6,7% |
| B Sangre | 331 | 0,653 | 5,4% |
| M Musculoesquelético | 304 | 0,888 | 4,7% |
| H Hormonas sistémicas | 206 | 0,850 | 2,4% |
| L Antineoplásicos e inmunomoduladores | 957 | 0,688 | sin dato OCDE |
| D Dermatológicos | 278 | 0,442 | sin dato OCDE |
| S Órganos de los sentidos | 251 | 0,554 | sin dato OCDE |

La OCDE entrega ventas de Chile solo para las clases A, B, C, G, H, J, M, N y R, que suman el 82,3% de las ventas de 2025. El resto está en "otros".

**Exposición ponderada por ventas, en esas nueve clases: 0,782.** Es la proporción del mercado en la que la receta por DCI podría llevar a un cambio entre productos intercambiables.

### Advertencias

- **Registro no es venta.** La exposición cuenta productos registrados, no vendidos. Un producto puede estar registrado y no comercializarse. La FNE (2020, p. 15) encontró que en al menos 72% de los medicamentos clínicos hubo un solo competidor en ventas. Por eso 0,782 es una **cota superior** de la exposición efectiva.
- **Solo la primera clase de cada combinación.** Una combinación queda en la clase de su primer componente; a nivel 1 casi siempre coincide.
- **Cálculo sin ventas por molécula.** Dentro de cada clase, la exposición se pondera por número de productos, no por ventas.

## 7c. Pieza A: diferencias en diferencias con adopción escalonada

Script: `scripts/08_pieza_a_did.R`. Las salidas quedan en `output/tablas/pieza_a_*.csv` y `output/figuras/pieza_a_event_study.png` (se regeneran con el script). El diseño, las cohortes y las pruebas son los fijados antes de mirar resultados (D5, D8); después de ver los resultados no se cambió ninguna especificación.

### Muestra

**Tratados (5):** Estonia (2010), España (2012), Eslovaquia (2012), Italia (2013) y Francia (2015).

**Controles (15):** los de la parte 7a.

**Resultado:** participación de genéricos en puntos porcentuales, una serie por país. Panel no balanceado, 2000-2025.

**Estimador:** Callaway y Sant'Anna, con controles aún no tratados. El efecto que se reporta es el promedio de los efectos entre 0 y 5 años después de la reforma.

### Resultados

| Especificación | Efecto (pp) | Error estándar | IC 95% |
|---|---|---|---|
| **Principal, valor** | **−0,37** | 3,12 | −6,5 a 5,7 |
| Principal, volumen | −0,24 | 2,68 | −5,5 a 5,0 |
| Solo controles nunca tratados | −0,35 | 3,10 | −6,4 a 5,7 |
| Solo los 7 controles con confirmación reciente | −0,43 | 3,10 | −6,5 a 5,6 |
| Agrega Letonia 2020 | −0,61 | 2,63 | −5,8 a 4,6 |
| Imputación (Borusyak, Jaravel y Spiess) | 0,65 | 3,98 | −7,2 a 8,4 |
| Sin España | −1,57 | 3,42 | −8,3 a 5,1 |
| Sin Estonia | −0,52 | 4,05 | −8,5 a 7,4 |
| Sin Francia | −0,67 | 3,67 | −7,9 a 6,5 |
| Sin Italia | −1,30 | 3,58 | −8,3 a 5,7 |
| Sin Eslovaquia | 2,24 | 1,14 | 0,0 a 4,5 |

**Inferencia por permutación.** Las fechas de adopción se reasignaron al azar 1.000 veces entre los 20 países. En el 86% de las reasignaciones el efecto es igual o mayor en valor absoluto que el observado (p = 0,86).

**Por cohorte (valor):**

| Cohorte | Efecto (pp) | Error estándar |
|---|---|---|
| Estonia 2010 | −0,59 | 1,44 |
| España y Eslovaquia 2012 | −4,49 | 8,19 |
| Italia 2013 | 7,33 | 1,23 |
| Francia 2015 | 0,71 | 1,01 |

**Tendencias previas: la prueba falla.** La prueba conjunta sobre los coeficientes previos del event study (años −5 a −2, base −1) rechaza tendencias paralelas: p = 0,002 en valor y p = 0,0005 en volumen.

| Años respecto de la reforma | −5 | −4 | −3 | −2 | −1 | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Efecto en valor (pp) | −3,31 | −3,50 | −2,64 | −1,32 | 0 | 0,87 | 0,91 | 0,58 | 0,68 | −3,36 | −1,88 |

Antes de la reforma, la participación de genéricos de los países tratados ya subía cerca de 0,7 pp por año más que la de los controles. Después de la reforma esa diferencia deja de crecer.

**Sensibilidad de Rambachan y Roth** (magnitudes relativas, promedio de los años 0 a 5):

| Violación permitida (Mbar) | Intervalo robusto (pp) |
|---|---|
| 0,5 | −7,5 a 7,4 |
| 1 | −10,6 a 10,9 |
| 2 | −17,9 a 18,3 |

### Lectura

1. **El promedio no identifica un efecto creíble.** La prueba fijada de antemano rechaza tendencias paralelas, así que el −0,37 no se puede leer como efecto causal. Los intervalos, tanto el convencional como el robusto y el de permutación, son compatibles con efectos de unos 6 puntos en cualquier dirección.
2. **Los países tratados ya venían subiendo.** Adoptaron la DCI cuando su participación de genéricos ya crecía más rápido que la de los controles. Es coherente con que la reforma llegara junto con otras medidas de promoción de genéricos (Tarea 4: España e Italia en plena crisis), o con que se adoptara precisamente cuando el mercado se movía. Con este diseño no se distingue entre ambas.
3. **El resultado depende de un solo país.** Sacar Eslovaquia cambia el signo del promedio (+2,2 pp). Italia sola muestra +7,3 pp con un error estándar de 1,2.
4. **No es evidencia de efecto cero.** Es evidencia de que la pieza A, con estos datos, no alcanza a medir el efecto. Esta posibilidad estaba prevista en el diseño (Tarea 6, sección 5: pocos tratados, reformas en paquete).

### Qué sigue

El diseño previó la pieza B (control sintético por país) justamente para esto. El control sintético arma, para cada país tratado, una combinación de controles que reproduce su trayectoria previa, así que la tendencia distinta de cada país queda absorbida en la comparación. Los resultados por país también permiten ver si el caso de Italia se sostiene.

### 7c corregida: quiebres de serie (D11)

**Qué se corrigió y por qué.** La tabla de resultados de arriba es la **versión sin corregir**. Al estimar la pieza B apareció una caída de Eslovaquia en 2016 que la OCDE documenta como quiebre por cambio de fuente. Se revisaron las notas de todos los países y se aplicó una regla única (D11): cada serie con quiebre se divide en segmentos. Los resultados corregidos son los principales.

| Especificación (corregida) | Efecto (pp) | Error estándar | IC 95% |
|---|---|---|---|
| **Principal, valor** | **2,56** | 2,22 | −1,8 a 6,9 |
| Principal, volumen | 2,46 | 3,37 | −4,2 a 9,1 |
| Solo controles nunca tratados | 2,51 | 2,33 | −2,1 a 7,1 |
| Solo los 7 controles con confirmación reciente | 2,55 | 2,16 | −1,7 a 6,8 |
| Agrega Letonia 2020 | 1,91 | 1,82 | −1,7 a 5,5 |
| Imputación (Borusyak, Jaravel y Spiess) | 2,43 | 1,04 | 0,4 a 4,5 |
| Dejar fuera un tratado a la vez | entre 0,70 (sin España) y 3,33 (sin Estonia) | | |

**Inferencia y sensibilidad:**

- **Permutación:** p = 0,19 (1.000 asignaciones válidas).
- **Tendencias previas:** se siguen rechazando (p = 0,011 en valor y 0,036 en volumen).
- **Rambachan y Roth:** con Mbar = 0,5, el intervalo va de −4,9 a 10,6.

**Por cohorte:**

| Cohorte | Efecto (pp) | Error estándar |
|---|---|---|
| Estonia 2010 | −0,49 | 2,24 |
| España y Eslovaquia 2012 | 5,00 | 7,04 |
| Italia 2013 | 7,33 | 1,68 |
| Francia 2015 | 0,71 | 1,52 |

**Lectura corregida.** El quiebre eslovaco explicaba casi toda la diferencia con la versión anterior (−0,37 pp). Corregido, el promedio es positivo: unos 2,5 pp con los dos estimadores. Aun así, la prueba de tendencias previas sigue rechazando y el intervalo principal incluye el cero. La pieza A sigue siendo **no concluyente**.

## 7d. Pieza B: control sintético por país

Script: `scripts/09_pieza_b_sc.R`, con `scpi` (Cattaneo, Feng, Palomba y Titiunik). La especificación quedó fijada en D10 antes de estimar, con la corrección de quiebres de D11. Las salidas quedan en `output/tablas/pieza_b_*.csv` y `output/figuras/pieza_b_sinteticos_valor.png`.

### Resultados en valor (especificación principal: simplex con constante)

| País (cohorte) | Régimen | Efecto promedio (pp) | Intervalo de predicción | RMSPE previo | Años pre / post | Donantes (peso) | p placebo |
|---|---|---|---|---|---|---|---|
| Estonia (2010) | A3 + B3 | 1,79 | −3,5 a 5,6 | 0,41 | 4 / 6 | Noruega 0,71, Bélgica 0,29 | 0,33 |
| España (2012) | A3 + B4 | 5,83 | −0,7 a 9,7 | 1,06 | 8 / 2 | Suecia 0,66, Bélgica 0,34 | 0,38 |
| Eslovaquia (2012) | A3 + B4 (OMS 2017) | −2,39 | −9,1 a 8,8 | 2,09 | 8 / 4 | Noruega 0,65, Países Bajos 0,35 | 0,88 |
| Italia (2013) | A2 + B3 | −0,65 | −11,8 a 1,1 | 0,25 | 2 / 6 | Países Bajos 1,00 | 0,67 |
| Francia (2015) | A2 + B2 | −1,34 | −7,1 a 0,9 | 0,38 | 5 / 6 | Países Bajos 0,66, Finlandia 0,23, Chequia 0,11 | 0,50 |
| Portugal (2012, alternativo) | A2 + B3 | −0,64 | −13,6 a 10,2 | 2,39 | 8 / 6 | Bélgica 1,00 | 1,00 |

**En volumen (principal):**

- España: +10,4 pp (−1,3 a 16,9).
- Eslovaquia: −12,1 (−22,5 a −1,9).
- Estonia: −2,5 (−8,2 a 3,2).
- Francia: +0,5 (−8,1 a 6,7).
- Italia no tiene ventana ni donantes suficientes en volumen.

**Sin constante (robustez):** en valor, España da 4,8, Estonia 2,2 y Francia −1,5. Eslovaquia (RMSPE previo 9,6) y Portugal ajustan mal.

### Lectura por país

- **Francia**, el caso más cercano al escenario base (DCI obligatoria con sustitución a iniciativa del farmacéutico), ajusta bien antes de 2015 y después no se despega: el efecto va de −1,3 a +0,8 pp según los donantes. Antes de corregir quiebres, con Irlanda como donante, daba +0,8. **No hay señal de efecto.**
- **Estonia** sube en el año de la reforma (+1,8 pp en valor), pero cae en volumen y tiene solo 4 años previos. Señal débil.
- **España**, con cambio obligatorio al más barato, muestra el efecto más grande: +5,8 pp en valor y +10,4 en volumen.
  - Solo cubre 2 años posteriores, porque hay un quiebre en 2014.
  - La divergencia empieza en 2011, antes del primer año tratado: la regla rigió desde noviembre de 2011 y coincidió con otros recortes. El efecto es del paquete y probablemente está subestimado, porque 2011 queda en el período de ajuste.
- **Italia** no es informativa: con el quiebre de 2011 le quedan 2 años previos y el sintético es un solo país.
- **Eslovaquia y Portugal** ajustan mal antes de la reforma y no permiten conclusiones.

**Inferencia.** Con 6 a 11 donantes, el p mínimo posible por placebos es cercano a 0,1. Ningún país alcanza significancia por esa vía, y la mayoría de los intervalos de predicción incluye el cero.

### Qué dicen las piezas A y B juntas (antes de la pieza C)

1. **La DCI sin una regla fuerte en la farmacia no muestra efectos detectables.** Francia y Estonia están entre −1,3 y +1,8 pp en valor.
2. **Solo aparece un efecto grande donde la farmacia debe cambiar al más barato.** En España son +5,8 pp en valor y +10,4 en volumen, con reformas en paquete y mucha incertidumbre.
3. **El promedio de la pieza A es intermedio.** Da +2,5 pp, pero no es creíble como causal porque falla la prueba de tendencias previas.
4. **Consecuencia para los escenarios.** Esto ordena los escenarios de la Tarea 6:
   - **Base (A2 + B1):** su techo es el caso francés, alrededor de cero.
   - **Alternativos con sustitución obligatoria:** el caso español marca el orden de magnitud.
   - **Falta la pieza C (Chile 2014)** como ancla local del escenario base.

## 7e. Pieza C: Chile 2014 (Ley 20.724)

Script: `scripts/10_pieza_c_chile.R`, con `scpi`. La especificación quedó fijada en D12 y se registró en git antes de estimar (commit `dbcbd3f`). Las salidas quedan en `output/tablas/pieza_c_*.csv` y `output/figuras/pieza_c_chile.png`.

**Qué se mide.** El efecto del paquete de 2014 sobre la participación de genéricos en las farmacias privadas de Chile. Ese paquete trajo la DCI a modo de información en la receta, el intercambio a pedido del paciente, la prohibición de incentivos y el químico farmacéutico durante todo el horario (A0 → A1 + B1). No aísla el efecto de la DCI sola.

**Donantes.** Dinamarca, Finlandia, Países Bajos, Noruega, Eslovenia y Suecia: los controles con el mismo régimen de DCI y de sustitución en 2011 y 2017 que además tienen datos completos entre 2007 y 2019 y ningún quiebre en ese tramo.

### Resultados en valor

**Especificación principal (2007-2013 antes, 2014-2019 después, simplex con constante):**

- **Efecto promedio:** −0,90 pp, con intervalo de predicción de −5,2 a 2,7.
- **Ajuste previo:** RMSPE de 0,53 pp en 7 años.
- **Pesos:** Suecia 0,42, Dinamarca 0,35 y Noruega 0,23.
- **Placebos en el espacio:** p = 0,57 (6 placebos).

| Año | Chile | Sintético | Brecha (pp) | Intervalo |
|---|---|---|---|---|
| 2014 | 65,1 | 64,1 | 0,95 | −2,1 a 3,6 |
| 2015 | 64,4 | 65,0 | −0,64 | −4,8 a 2,7 |
| 2016 | 64,6 | 64,8 | −0,23 | −4,3 a 3,7 |
| 2017 | 64,4 | 64,9 | −0,48 | −4,7 a 3,4 |
| 2018 | 63,2 | 65,6 | −2,42 | −7,4 a 0,9 |
| 2019 | 64,0 | 66,6 | −2,56 | −8,1 a 1,7 |

**Robustez en valor:**

| Especificación | Donantes | Efecto (pp) | Intervalo | p placebo |
|---|---|---|---|---|
| Principal | 6 | −0,90 | −5,2 a 2,7 | 0,57 |
| Ventana previa corta (2010-2013) | 9 | −1,22 | −5,6 a 0,5 | 0,50 |
| Ventana de D10 (2006-2013) | 4 | 0,32 | −2,8 a 2,5 | 1,00 |
| Ventana posterior corta (2014-2017) | 8 | −0,13 | −4,5 a 4,1 | 1,00 |
| Dejando fuera un donante con peso | 5 | −1,45 a 0,05 | | |
| Placebo en el tiempo (fecha falsa 2011) | 8 | 0,94 | −4,8 a 7,0 | 0,78 |

- **Sin constante** no hay ajuste (RMSPE previo de 35 pp). Chile tiene entre 60% y 64% de genéricos en valor entre 2007 y 2013, y los donantes entre 10% y 29%, porque en Chile la serie cuenta como genéricos a los similares de marca. El sintético solo puede reproducir la trayectoria de Chile, no su nivel; por eso la constante está en la especificación principal (D10).
- **Placebo en el tiempo.** Con una fecha falsa en 2011, el método encuentra +0,9 pp, dentro del ruido. En valor no fabrica efectos donde no hubo ley.

### Volumen: no informativo

- **Principal:** −4,4 pp (−8,9 a 3,0).
- **Placebo en el tiempo:** da −4,4 pp (−8,0 a −0,1) con la fecha falsa de 2011, antes de la ley.
- **Por qué:** en volumen Chile se estanca cerca de 83-84% desde 2010, mientras los donantes siguen subiendo. La brecha negativa empieza en 2012, antes de la ley, así que no se le puede atribuir.
- **La ventana previa corta** da −0,9, pero con todo el peso en un solo país (Luxemburgo).
- **El salto de 2017 a 2018** (84,2% a 88,2%) no cambia la lectura: con la ventana posterior corta, que lo deja fuera, el resultado es parecido (−5,0).

La prueba de placebo en el tiempo estaba fijada de antemano (D12). El volumen se reporta, pero no se usa en el traslado.

### Lectura

1. **La reforma de 2014 no movió la participación de genéricos en valor de forma detectable.** El efecto central está entre −1,5 y +0,3 pp en todas las especificaciones que ajustan. En la principal, el intervalo llega como máximo a +2,7 pp (4,1 con la ventana posterior corta).
2. **Coincide con Mansilla et al. (2019).** Con datos de IQVIA por principio activo, encontraron sustitución en solo 3 de 16 principios activos después de 2014. La encuesta de la FNE (2020) apunta a lo mismo: 96% compra lo que recetó el médico.
3. **Límites:**
   - Es el efecto del paquete de 2014, que además coincidió con el avance de la exigencia de bioequivalencia.
   - La serie no separa similares de marca de genéricos sin marca: si la ley movió ventas entre ellos, aquí no se ve.
   - Los donantes son países europeos con reembolso público, mientras que en Chile el hogar paga en la farmacia. El supuesto es que, sin la ley, Chile habría seguido la trayectoria de ese promedio de países.

### Qué dicen las tres piezas juntas

| Pieza | Régimen | Efecto en valor (pp) | Intervalo | Lectura |
|---|---|---|---|---|
| C: Chile 2014 | A0 → A1 + B1 | −0,90 | −5,2 a 2,7 | Sin efecto detectable |
| B: Francia 2015 | A2 + B2 | −1,34 | −7,1 a 0,9 | Sin efecto detectable |
| B: Estonia 2010 | A3 + B3 | 1,79 | −3,5 a 5,6 | Señal débil |
| B: España 2012 | A3 + B4 | 5,83 | −0,7 a 9,7 | Efecto grande, en paquete |
| A: promedio OCDE | varios | 2,56 | −1,8 a 6,9 | No concluyente (tendencias previas) |

- **Escenario base (A2 + B1).** Las dos referencias que la Tarea 6 fijó para este escenario, Chile 2014 como cota inferior y Francia como cota superior, dan efectos centrales cercanos a cero. El escenario base no tiene un techo positivo claro: el rango plausible sale de los intervalos, con un máximo de +2,7 pp en Chile y +0,9 en Francia.
- **Escenarios con sustitución obligatoria.** El orden de magnitud lo da España (unos +6 pp en valor), con la cautela de que fue un paquete de reformas en plena crisis.

## 7f. Traslado a Chile, escenarios y cálculo en pesos

Script: `scripts/11_traslado_chile.R`. Las reglas quedaron fijadas en D14 antes de calcular (commit `6873b07`). Las salidas quedan en `output/tablas/traslado_*.csv` y `output/figuras/traslado_escenarios.png`. Los montos son anuales, en pesos de 2025, y se miden a precios de farmacia con IVA.

### Tres correcciones al plan de la Tarea 6

1. **El mercado relevante son las farmacias privadas, no el total de la OCDE.**
   - La participación de genéricos (IQVIA) se mide solo en farmacias privadas.
   - En cambio, las ventas de la OCDE para Chile suman compras públicas desde 2011. Ese es el salto de 2010 a 2011 que quedó pendiente en la Tarea 5: la OCDE lo documenta como quiebre, igual que otro en 2018.
   - El mercado de farmacias privadas en 2025 se estima en **$2.197 miles de millones** (56,1 millones de UF). Es el 60,1% de las ventas de la OCDE, la participación de las farmacias en 2018 según la FNE (2020, tabla 3).
2. **La diferencia de precio relevante es dentro del mismo medicamento: unas 2 veces, no 5.**
   - El 5 de la Tarea 6 sale de cifras agregadas y compara cajas de moléculas distintas. Los originales se concentran en medicamentos caros y protegidos.
   - La FNE (2020, gráfico 19) mide, en ventas minoristas, que el referente cuesta cerca de 2 veces lo que su bioequivalente.
3. **Chequeo del tamaño.** El total de la OCDE de 2018 coincide con el total de la FNE neto de IVA (razón 0,997). Si la OCDE no incluyera IVA, el mercado sería 19% mayor. Esa variante se reporta como sensibilidad.

### Parámetros

| Parámetro | Valor | Fuente |
|---|---|---|
| Participación de genéricos en valor, farmacias privadas 2025 | 64,6% | OCDE (IQVIA) |
| Mercado de farmacias privadas 2025 | $2.197 miles de millones | OCDE 2025 × FNE 2018 |
| Ventas de originales / genéricos en ese mercado | $778 / $1.419 miles de millones | Idem |
| Exposición ponderada por ventas (Ē) | 0,782 (cota superior) | 7b |
| Razón de precios referente / bioequivalente (r) | 2 (sensibilidad: 1,43 y 3) | FNE 2020, gráficos 18 y 19; Danzon et al. 2015 |
| Margen bruto de farmacias | 38% | FNE 2020, gráfico 51 |
| IVA | 19% | |

### Cambio proyectado en la participación de genéricos (valor)

| Escenario | Fuente del efecto | Ajuste por exposición | Cambio central (pp) | Intervalo |
|---|---|---|---|---|
| **Base (A2 + B1)** | Chile 2014 (pieza C) | sin ajuste (medido en Chile) | −0,90 | −5,2 a 2,7 |
| | Francia 2015 (pieza B) | × 0,782 | −1,05 | −5,5 a 0,7 |
| **Alternativo 1 (A3 + B1)** | Chile 2014 | sin ajuste | −0,90 | −5,2 a 2,7 |
| | Francia 2015 | exposición completa | −1,34 | −7,1 a 0,9 |
| **Alternativo 2 (sustitución obligatoria)** | España 2012 (pieza B) | × 0,782 | 4,56 | −0,5 a 7,6 |
| | Promedio OCDE (pieza A, no concluyente) | × 0,782 | 2,00 | −1,4 a 5,4 |

### Ventas que cambian de manos (miles de millones de pesos de 2025, al año)

| Escenario y fuente | Cambio (pp) | Ventas que pierden los originales | % de sus ventas | Ahorro de los hogares |
|---|---|---|---|---|
| Base, Chile 2014, central | −0,90 | ninguna (ganan 24) | | ninguno |
| Base, Chile 2014, máximo del intervalo | 2,67 | 70 | 9,0% | 35 |
| Base, Francia, máximo del intervalo | 0,71 | 19 | 2,4% | 9 |
| Alt. 1, Francia, máximo del intervalo | 0,91 | 24 | 3,1% | 12 |
| Alt. 2, España, central | 4,56 | 118 | 15,2% | 59 |
| Alt. 2, España, máximo del intervalo | 7,59 | 194 | 24,9% | 97 |
| Alt. 2, promedio OCDE, central | 2,00 | 53 | 6,8% | 26 |

**Cómo se reparte en la cadena.** Ejemplo con España, valor central:

- **Laboratorios de originales:** pierden 62, que es la parte neta de IVA y de margen de farmacia de sus 118 de ventas.
- **Laboratorios de genéricos:** ganan 31.
- **Balance de los laboratorios:** −31, que equivale al 0,3% de las ventas del SII 2024 en fabricación y venta mayorista.
- **Farmacias:** pierden 19 de margen bruto, el 0,4% de las ventas del SII 2024 del rubro.
- **Fisco:** recauda 9 menos de IVA.
- **Hogares:** gastan 59 menos, el 2,7% de su gasto en medicamentos en farmacias.

Las cifras del SII incluyen todo lo que venden las empresas del rubro, así que estos porcentajes solo dan el orden de magnitud.

**Dónde se concentra.** El cambio se reparte según peso en ventas × exposición:

| Clase | Peso en ventas | Exposición | % del cambio |
|---|---|---|---|
| A Digestivo y metabolismo | 20,2% | 0,72 | 22,5% |
| N Sistema nervioso | 15,2% | 0,87 | 20,6% |
| J Antiinfecciosos | 12,0% | 0,85 | 15,8% |
| R Respiratorio | 9,4% | 0,66 | 9,7% |
| C Cardiovascular | 6,3% | 0,86 | 8,4% |
| G Genitourinario | 6,7% | 0,76 | 7,9% |
| M Musculoesquelético | 4,7% | 0,89 | 6,5% |
| B Sangre | 5,4% | 0,65 | 5,5% |
| H Hormonas sistémicas | 2,4% | 0,85 | 3,1% |

### Sensibilidad

- **Razón de precios.** Mover r entre 1,43 y 3 cambia poco las ventas que pierden los originales, porque están amarradas al cambio de participación: en España, valor central, van de 110 a 126. Lo que sí cambia es el ahorro de los hogares, que va de 33 a 84.
- **Tamaño del mercado.** Si la OCDE no incluyera IVA, todos los montos suben 19%. En España, valor central, las ventas que pierden los originales serían 141.

### Límites del traslado

1. **Del reembolso europeo al pago de bolsillo chileno.** Francia y España reembolsan medicamentos; en Chile el hogar paga en la farmacia. Es el supuesto más débil y se declara, no se corrige.
2. **Precios constantes.** Se supone que solo cambian las cajas. La FNE observó que entre 2015 y 2019 los referentes no bajaron sus precios de forma sustantiva mientras los bioequivalentes sí, lo que apoya el supuesto a corto plazo. Pero en España el efecto vino junto con recortes de precios.
3. **La exposición es una cota superior** (registros, no ventas). El ajuste de las fuentes europeas supone además que allá la exposición era completa.
4. **Los pesos por clase son del mercado total**, que incluye compras públicas, no solo el de farmacias.
5. **Margen de farmacia igual para originales y genéricos.** La FNE muestra márgenes de laboratorio muy distintos según la marca: 42% en un bioequivalente sin marca frente a 69% con marca. Si las farmacias empujan sus propias marcas, el reparto cambia.
6. **Los similares cuentan como genéricos.** Si la ley mueve ventas entre similares de marca y bioequivalentes sin marca, esta medida no lo ve.
7. **Es un flujo anual** con el mercado de 2025, no un efecto acumulado.

### Lectura para la presentación

1. **Con el texto aprobado en comisión (escenario base), la evidencia no anticipa un cambio detectable.** Chile en 2014 y Francia en 2015 dan efectos centrales cercanos a cero. El máximo plausible es +2,7 pp: los originales perderían hasta unos 70 mil millones al año (9% de sus ventas en farmacias) y los hogares ahorrarían hasta unos 35 mil millones.
2. **Prohibir la marca en la receta (alternativo 1) no cambia el cuadro.** En los casos observados, la forma de la receta no movió la participación de genéricos.
3. **Solo la sustitución obligatoria cambia el orden de magnitud.** Con la referencia española, los originales perderían unos 118 mil millones al año (15% de sus ventas en farmacias), con un rango de hasta 194. Los hogares ahorrarían unos 59 mil millones.
4. **Quién pierde y quién gana.** En los escenarios con efecto, el costo recae sobre todo en los laboratorios de originales. Los de genéricos recuperan la mitad de lo que aquellos pierden (con r = 2), porque venden más barato. Las farmacias y el fisco pierden en proporción al menor gasto.
