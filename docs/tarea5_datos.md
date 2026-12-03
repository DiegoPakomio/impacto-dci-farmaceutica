# Tarea 5. Datos disponibles sin solicitud por Transparencia

Información vigente al 24-09-2026. Todas las fuentes de esta nota son de descarga pública. El catálogo con URLs está en `data/README.md`. Los scripts `scripts/01` a `scripts/05` descargan y ordenan los datos; las cifras de esta nota salen de esos scripts.

## 1. Qué se consiguió

### 1.1 OCDE: participación de genéricos, ventas y consumo por país

**Participación de genéricos:** 31 países, en valor y en volumen, por tipo de mercado (farmacia comunitaria, tercer pagador, hospitalario, total).

Cobertura de los países que importan para el proyecto:

| País | Reforma (Tarea 4) | Serie de genéricos disponible | ¿Sirve para antes y después? |
|---|---|---|---|
| Chile | Proyecto 17.355-11 | Farmacia comunitaria, 2000-2025 | Línea base |
| España | 2011 | Tercer pagador, 2000-2025 | Sí |
| Portugal | 2012 | Tercer pagador y total, 2000-2025 | Sí |
| Italia | 2012 | Todos los mercados, 2004-2025 | Sí |
| Francia | 2015 | Comunitaria: volumen 2004-2024, valor 2010-2024 | Sí |
| Letonia | 2020 | 2014-2025 | Sí, con 6 años previos |
| Grecia | 2012 | 2012-2025 | No: sin años previos |
| Suecia | Sustitución obligatoria | 2000-2025 | Comparador |
| Reino Unido | DCI voluntaria | Tercer pagador 2000-2017; resto desde 2019 | Comparador, con quiebre |
| Perú | 1997 / 2009 | Solo 2024 | No |
| Argentina, Colombia, México, Brasil | | Sin datos | No |

**Chile en la OCDE:**

- **Participación de genéricos en farmacias privadas en 2025:** 64,6% en valor y 90,2% en volumen (cajas).
- **Ventas farmacéuticas en 2025:** $3.656.376 millones.

**Advertencias:**

- **Qué cuenta como genérico en Chile.** El dato viene de IQVIA y cuenta como "genérico" tanto a los genéricos de marca (similares) como a los sin marca. La serie de Chile separa originales de todo lo demás, no marcas de genéricos sin marca.
- **Posibles quiebres de fuente.** La serie de Chile tiene saltos que parecen quiebres de fuente:
  - las ventas pasan de $826.116 millones en 2010 a $1.179.279 millones en 2011;
  - la participación en volumen salta de 84,2% en 2017 a 88,2% en 2018.

  Hay que tratarlos antes de estimar.

### 1.2 SII: tamaño de la industria en Chile, 2005-2024

Número de empresas, ventas y trabajadores por actividad económica y por tramo de ventas. Cifras de 2024:

| Actividad (código SII) | Empresas | Ventas (millones de UF) | Trabajadores |
|---|---|---|---|
| Fabricación de productos farmacéuticos (210000) | 184 | 90,7 | 13.200 |
| Venta al por mayor (464907) | 905 | 157,3 | 8.830 |
| Farmacias (477201) | 3.895 | 126,6 | 81.225 |

**Concentración:** es alta. En farmacias, las 12 empresas del tramo "Grande 4" venden 87,8 millones de UF de un total de 126,6 millones (`sii_industria_farmaceutica_tramos.csv`).

**Límite de la fuente:** el SII clasifica a cada empresa por su actividad principal y cuenta todas sus ventas, no solo las de medicamentos.

### 1.3 ISP: principios activos con bioequivalencia exigida

El listado vigente es de productos de liberación convencional y está actualizado al 22-04-2024. Tiene 778 filas de productos comparadores y 371 principios activos distintos.

| Estado de la exigencia | Filas |
|---|---|
| Plazo vencido | 588 |
| Plazo con fecha (casi todas al 30-09-2025) | 171 |
| Exigencia suspendida (DE 127/18) | 19 |

Además, el PDF trae 45 principios activos "maduros" de larga experiencia de uso (DE 29/21 + 60/22).

**Para qué sirve:** marca qué principios activos pueden intercambiarse bajo el escenario base. Esa es la primera variable de exposición.

### 1.4 INE: peso de los medicamentos en el IPC

- **Peso en la canasta 2023:** los medicamentos pesan 2,39% (grupo "medicamentos y productos para la salud": 3,17%).
- **Desagregación:** el INE los separa en 10 productos por grupo terapéutico. Por ejemplo, digestivo y metabólico pesa 0,58% y sistema nervioso central, 0,48%.
- **Serie general:** se descargó la serie empalmada del IPC general desde 2009, para deflactar.

### 1.5 ISP: registro sanitario por condición de equivalencia (agregado el 2026-09-24)

Con autorización de Diego, `scripts/06_isp_registro.R` consulta el buscador público del registro sanitario y descarga los productos vigentes según su condición:

| Condición | Productos vigentes |
|---|---|
| Equivalente terapéutico (bioequivalente certificado) | 3.982 |
| Referente (producto con el que se compara) | 727 |
| Equivalente terapéutico - referente | 123 |

Son 769 nombres de principio activo tal como los registra el ISP. Todavía no están normalizados (sales, tildes, combinaciones). Con esto se puede contar, para cada principio activo, cuántos bioequivalentes compiten con el referente. Es la mejor medida de exposición disponible sin IQVIA.

## 2. Lo que no se pudo conseguir y por qué

| Dato | Situación |
|---|---|
| Ventas por principio activo y tipo de producto (original, similar, genérico) en Chile | Solo existe en IQVIA, que es privada y de pago. Es la base que usaron la FNE (2020) y Mansilla et al. (2019). No hay alternativa pública. |
| Listado actualizado de productos con equivalencia terapéutica certificada | **Conseguido después** (ver sección 1.5), con el buscador del ISP autorizado por Diego. |
| Archivos del ISP en datos.gob.cl (equivalentes terapéuticos 2017, cronograma de exigencia 2013) | Desactualizados y no descargados. Se pueden bajar con el paquete R `curl` usando OpenSSL (ver `CLAUDE.md`). |
| Serie mensual del IPC por producto (los 10 grupos de medicamentos) | No la encontré como archivo descargable. El INE la publicaría en su plataforma INE.Stat `[POR VERIFICAR]`. |
| Precios minoristas por producto | El comparador del Minsal (tufarmacia.gob.cl) ya no existe: el dominio no resuelve. CLAPES UC publica un índice mensual (IPC-Med, 100 productos de las tres cadenas, separado en original, similar y genérico), pero solo en informes PDF agregados. |
| Precios de compras públicas por producto | ChileCompra publica descargas masivas de órdenes de compra, pero son archivos muy grandes y no se revisaron. Quedan como opción. |
| Genéricos en Argentina, Colombia, México y Brasil | No están en la OCDE y no hay fuente pública equivalente. |

## 3. Qué significa para la estrategia empírica (Tarea 6)

1. **No hay datos públicos por molécula y tipo de producto en Chile.** Un instrumento de Bartik (shift-share) necesita las participaciones de marca por principio activo, y esas solo están en IQVIA.

   Con datos públicos, la exposición se puede aproximar con:
   - la lista del ISP (si el principio activo tiene bioequivalencia exigida y cuántos comparadores tiene);
   - las ventas de la OCDE por grupo ATC, como ponderador por clase terapéutica;
   - el conteo de productos con equivalencia terapéutica en el registro del ISP (sección 1.5).
2. **Sí hay datos para estimar el efecto en otros países.** Las reformas de España, Portugal, Italia, Francia y Letonia tienen series de la OCDE antes y después, con adopción en años distintos. Eso permite un event study o un control sintético sobre la participación de genéricos. Suecia y los países sin reforma sirven de controles.
3. **El resultado de otros países mide algo distinto a lo que importa en Chile.** En Europa, "genérico" en la OCDE suele ser el producto que no es original, igual que en Chile. En cambio, lo que la DCI movería en Chile es sobre todo la competencia entre similares de marca y genéricos sin marca, que la serie chilena no separa. Esta diferencia tiene que quedar explícita en la proyección.
4. **El tamaño de la industria para traducir porcentajes a pesos ya está.**
   - Ventas farmacéuticas de Chile: OCDE, $3,66 billones en 2025.
   - Ventas, empresas y empleo por eslabón (fabricación, distribución, farmacias): SII, 2005-2024.

## 4. Decisiones pendientes para ti

1. **Buscador del ISP.** ¿Me autorizas a usar el buscador público del registro sanitario del ISP para descargar el listado vigente de productos con equivalencia terapéutica? Es un formulario de consulta pública, sin datos personales.
2. **Archivos de datos.gob.cl.** Si los quieres, habría que bajarlos a mano desde tu navegador y dejarlos en `data/raw/isp/`.
3. **ChileCompra.** ¿Vale la pena revisar los precios de compras públicas? Probablemente no para el escenario base, que es sobre farmacias privadas.
