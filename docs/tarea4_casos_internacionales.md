# Tarea 4. Casos internacionales de prescripción por DCI

Información vigente al 24-09-2026. Las normas se leyeron en su fuente oficial y quedaron guardadas en `docs/fuentes/paises/`, salvo donde se indica. Los estudios citados tienen ficha en `literatura/fichas/`.

## 1. Cómo se clasifican los países

La ley chilena separa dos decisiones: cómo se escribe la receta y qué puede pasar en la farmacia. Cada país se clasifica en esos dos ejes.

**Eje A, forma de la receta:**

- **A0:** marca, sin exigencia de DCI.
- **A1:** marca con la DCI a modo de información (Chile hoy).
- **A2:** DCI obligatoria, marca opcional (escenario base chileno).
- **A3:** DCI obligatoria; la marca solo cabe en casos tasados o con justificación.

**Eje B, qué pasa en la farmacia:**

- **B0:** no se puede cambiar el producto recetado sin autorización del médico.
- **B1:** cambio a pedido del paciente.
- **B2:** el farmacéutico puede ofrecer o hacer el cambio, salvo que el médico lo prohíba.
- **B3:** la farmacia entrega por defecto el más barato, salvo que el paciente elija otro.
- **B4:** cambio obligatorio al más barato.

## 2. Tabla de países

| País | Norma (año) | Receta | Farmacia | Alcance | Norma leída en fuente oficial |
|---|---|---|---|---|---|
| **Chile hoy** | Código Sanitario art. 101 (Ley 20.724, 2014) | A1 | B1, solo en principios activos con bioequivalencia exigida | Todo el mercado | Sí |
| **Chile, escenario base** | Boletín 17.355-11, texto de la Comisión de Salud (2026) | A2 | B1, sin cambios | Todo el mercado; excepción para 3 o más principios activos | Sí |
| Argentina | Ley 25.649 (2002), arts. 2, 3 y 7 | A2 | B1, más obligación de informar alternativas y precios | Todo el mercado | Sí |
| Perú | Ley 26.842 (1997), art. 26, modificado por Ley 29.459 (2009); art. 33 | A2 desde 2009 (antes, DCI obligatoria junto a la marca si la tenía) | B2 (el químico farmacéutico puede ofrecer equivalentes) | Todo el mercado | Sí |
| Colombia | Decreto 2200 (2005), arts. 16, 17 y 20; hoy Decreto 780 (2016), arts. 2.5.3.10.15, .16 y .19 | A2 o A3 (la norma exige DCI y no menciona la marca) | El dispensador no puede cambiar el principio activo ni inducir a reemplazar lo recetado | Todo el mercado | Sí |
| Brasil | Lei 9.787 (1999), arts. 2 y 3 | A2 solo en el sistema público (SUS); la ley no lo exige en el privado | B2, respetando la decisión expresa de no intercambiabilidad del prescriptor | SUS y privado distintos | Sí |
| México | Reglamento de Insumos para la Salud, arts. 31 y 32 (reforma 2008) | A2 para genéricos; en instituciones públicas solo denominación genérica | B0: si la receta trae marca, solo se cambia con autorización del prescriptor | Todo el mercado | Sí |
| Portugal | Lei 11/2012 | A2, con justificaciones tasadas para impedir el cambio | B3 | Todo el mercado; regla adicional para reembolso del SNS | Sí (en el navegador) |
| España | Real Decreto Legislativo 1/2015, arts. 87 y 89 (origen: Real Decreto-ley 9/2011) | A3 "de forma general" en agudos y primera receta de crónicos; marca en continuidad si es la de menor precio | B4 | Sistema Nacional de Salud | Sí |
| Italia | DL 95/2012 art. 15 c. 11-bis; DL 1/2012 art. 11 c. 12 | A2 para pacientes nuevos | B3 | Servicio Sanitario Nacional | Sí (texto citado en nota oficial de AIFA) |
| Francia | Code de la santé publique L5121-1-2 (DCI obligatoria desde 2015) y L5125-23 | A2 | B2, salvo mención expresa y justificada del médico | Todo el mercado | Sí (Légifrance) |
| Letonia | Regla desde el 01-04-2020 | A3 en reembolsados de la lista A | B4 | Reembolsados | No; según Gavrilova et al. (2022) |
| Suecia | Sustitución obligatoria | `[POR VERIFICAR]` | B4 | `[POR VERIFICAR]` | No; según Vogler (2012) y Vander Stichele et al. (2026) |
| Reino Unido | DCI voluntaria; sin sustitución | A0 (DCI voluntaria con alta adopción) | B0 | NHS | No; según Vogler (2012) |

## 3. Descripción por país

### Argentina

**Receta:** la Ley 25.649 (sancionada el 28-08-2002, publicada el 18-09-2002) obliga a recetar "expresando el nombre genérico del medicamento o denominación común internacional" (art. 2).

**Marca:** la receta puede agregarla, pero en ese caso "el profesional farmacéutico, a pedido del consumidor, tendrá la obligación de sustituir la misma por una especialidad medicinal de menor precio que contenga los mismos principios activos" (art. 2).

**Receta sin nombre genérico:** "se tendrá por no prescrita" (art. 3).

**Información en la farmacia:** las farmacias deben informar al público todas las especialidades con el mismo principio activo y sus precios (art. 7). El incumplimiento se sanciona con la ley de defensa del consumidor.

**Comparación con el escenario base:** es la misma arquitectura, con dos diferencias. La obligación de informar precios es más fuerte que el listado de bioequivalentes chileno, y la ley argentina no exige bioequivalencia para el cambio.

### Perú

**Receta:** la Ley General de Salud (Ley 26.842, de julio de 1997) ya exigía en su texto original "consignar obligatoriamente su Denominación Común Internacional (DCI), el nombre de marca si lo tuviere" (art. 26). La modificación de 2009 (Ley 29.459) dejó la marca como opcional: "opcionalmente el nombre de marca si lo tuviere".

**Farmacia:** el químico farmacéutico "está facultado para ofrecer al usuario alternativas de medicamentos química y farmacológicamente equivalentes al prescrito en la receta, en igual forma farmacéutica y dosis" (art. 33).

### Colombia

**Receta:** el Decreto 2200 de 2005 exige recetar "utilizando para ello la Denominación Común Internacional (nombre genérico)" (art. 16), y el contenido mínimo de la receta incluye el nombre del medicamento en DCI (art. 17). La norma no menciona la marca.

**Farmacia:** el dispensador no puede "cambiar el principio activo, concentración, forma farmacéutica, vía de administración, frecuencia, cantidad y la dosis prescrita" ni "inducir al paciente o consumidor a la compra de un medicamento que reemplace o sustituya al prescrito" (art. 20).

**Vigencia:** según la compilación oficial del INVIMA, estos artículos están hoy compilados en el Decreto Único Reglamentario 780 de 2016.

### Brasil

**Sistema público:** la Ley de Genéricos (Lei 9.787/1999) exige la Denominación Común Brasileña o, en su falta, la DCI en las compras y en las recetas "no âmbito do Sistema Único de Saúde" (art. 3).

**Dispensación de genéricos:** debe respetar "a decisão expressa de não intercambialidade do profissional prescritor" (art. 2, IV).

**Sector privado:** la ley no obliga a recetar por DCI. El detalle de la sustitución en farmacia está en normas de ANVISA `[POR VERIFICAR]`.

### México

**Receta:** el Reglamento de Insumos para la Salud (art. 31, reformado en 2008) obliga a anotar la denominación genérica cuando se trata de medicamentos genéricos; el médico "si lo desea, podrá indicar la denominación distintiva de su preferencia".

**Farmacia:** si la receta trae la marca, la venta "deberá ajustarse precisamente a esta denominación y sólo podrá sustituirse cuando lo autorice expresamente quien lo prescribe".

**Instituciones públicas:** se usan solo denominaciones genéricas (art. 32).

**Comparación con Chile:** es lo contrario del régimen chileno, porque la marca anotada bloquea el cambio.

### Portugal

**Receta:** la Lei 11/2012 establece que la receta "inclui obrigatoriamente a denominação comum internacional da substância ativa" y "pode ainda incluir uma denominação comercial".

**Cuándo el médico puede impedir el cambio:** solo con justificaciones tasadas:
- margen terapéutico estrecho;
- intolerancia reportada al INFARMED;
- continuidad de un tratamiento de más de 28 días.

**Farmacia:** debe tener al menos tres de los cinco medicamentos más baratos de cada grupo, "devendo dispensar o de menor preço, salvo se for outra a opção do doente".

### España

**Receta:** en el Sistema Nacional de Salud se hace "de forma general, por principio activo" en procesos agudos y en la primera receta de crónicos. En continuidad de tratamiento puede ser por marca si ésta es la de menor precio o está en el sistema de precios de referencia (RDLeg 1/2015, art. 87).

**Farmacia:** si la receta es por principio activo, el farmacéutico dispensa el de precio más bajo (art. 87.4). Si es por marca y su precio supera al menor de la agrupación homogénea, "el farmacéutico sustituirá el medicamento prescrito por el de precio más bajo" (art. 89.5).

**Clasificación:** es el caso de sustitución obligatoria.

### Italia

**Receta:** el médico que trata a un paciente por primera vez, cuando hay varios equivalentes, "è tenuto ad indicare nella ricetta del Servizio sanitario nazionale la sola denominazione del principio attivo" (DL 95/2012, art. 15 c. 11-bis). Puede agregar un producto específico, pero eso obliga al farmacéutico solo si incluye una cláusula de no sustituibilidad motivada.

**Farmacia:** sin esa cláusula, el farmacéutico, tras informar y "salvo diversa richiesta" del cliente, entrega el de menor precio (DL 1/2012, art. 11 c. 12).

### Francia

**Receta:** debe mencionar los principios activos por su DCI y "peut également mentionner le nom de fantaisie" (Code de la santé publique, L5121-1-2). La obligación rige desde el 1 de enero de 2015, según De Bruyne et al. (2019).

**Farmacia:** el farmacéutico puede sustituir dentro del mismo grupo genérico "à condition que le prescripteur n'ait pas exclu cette possibilité par une mention expresse et justifiée" (L5125-23).

## 4. Efectos documentados

| País | Fuente | Qué mide | Resultado | Solidez |
|---|---|---|---|---|
| Italia | Dhingra et al. (2026) | Receta de genéricos | +1,6 a +3,2 pp sobre una base de 45% | Causal (event study) |
| Francia | De Bruyne et al. (2019) | Cumplimiento de la DCI | 29,5% de los medicamentos recetados solo en DCI, a fines de 2015 | Transversal, muestra pequeña |
| Letonia | Gavrilova et al. (2022) | Forma de la receta | Recetas por DCI: 2,1% → 92,3% | Antes y después |
| Argentina | Nota de *La Nación* (03-08-2004) sobre una encuesta de AIM para el Colegio de Farmacéuticos y Bioquímicos de la Ciudad de Buenos Aires (100 farmacias, marzo 2004) | Forma de la receta y cambio en farmacia | Nombre genérico en 89% de las indicaciones; recetas solo por marca, 11%; el paciente toma la iniciativa del reemplazo en 74% de los casos | Baja: prensa sobre una encuesta encargada por un gremio |
| Brasil | Bertoldi et al. (2019) | Participación en el mercado privado, 1998-2010 | Los genéricos pasan a dominar en tres clases terapéuticas; los originales pierden la mayor parte de su participación | Descriptivo |
| Portugal | Vander Stichele et al. (2026); Nunes et al. (2020) | Uso de genéricos | Baja penetración pese a la DCI obligatoria; aumento moderado en los 2000 | Descriptivo |
| Suecia | Granlund (2010) | Precios | −10% promedio, más en marcas | Panel antes y después |
| Reino Unido | Wouters et al. (2017) | Genéricos en recetas | 83% (2013) | Descriptivo |

No se encontraron evaluaciones verificadas para Perú, Colombia, México ni España.

## 5. Lectura para Chile

1. **El comparador más cercano es Argentina.** Tiene la misma combinación A2 + B1 que el escenario base, pero su evidencia de efectos es débil: una encuesta de 2004 difundida por prensa. Un resumen de congreso de 2013 sobre sus precios no se pudo abrir.
2. **La obligación no garantiza el cumplimiento.** En Francia, un año después de hacerse obligatoria, menos de un tercio de los medicamentos se recetaba solo en DCI. Esto coincide con la advertencia de la FNE (2020) sobre la dificultad de fiscalizar.
   - El proyecto chileno une la DCI con la receta electrónica, que permitiría fiscalizar.
   - Pero, según la lectura de la Tarea 2, la DCI regiría al año de publicada la ley, mientras que la receta electrónica tiene plazos de 3 a 5 años.
3. **El efecto depende sobre todo de lo que pasa en la farmacia.**
   - En Portugal e Italia la farmacia entrega por defecto el más barato (B3).
   - En España, Letonia y Suecia el cambio es obligatorio (B4).
   - El escenario base chileno mantiene B1, el régimen más débil de la tabla después de B0.
   - Por eso los países B3 y B4 sirven para los escenarios alternativos y no para el base.
4. **Hay variación de adopción en el tiempo que podría servir para estimar.** Los países adoptaron la DCI obligatoria en años distintos:

   | País | Año de adopción |
   |---|---|
   | Argentina | 2002 |
   | Colombia | 2005 |
   | Perú | 1997 (marca opcional desde 2009) |
   | España | 2011 |
   | Portugal | 2012 (posible antecedente en el Decreto-Lei 271/2002 `[POR VERIFICAR]`) |
   | Italia | 2012 |
   | Francia | 2015 |
   | Letonia | 2020 |

   Eso permitiría un event study o un control sintético sobre la participación de genéricos, si hay datos comparables por país y año. Queda para las Tareas 5 y 6.

## 6. Pendientes `[POR VERIFICAR]`

**Normas no leídas en su fuente primaria:**

- **Suecia y Reino Unido:** normas primarias no revisadas.
- **Letonia:** la regla de 2020 se tomó del estudio de Gavrilova et al. (2022), no de la norma.
- **Brasil:** reglas de sustitución de ANVISA para el sector privado.
- **España:** texto original del Real Decreto-ley 9/2011 (hoy rige el RDLeg 1/2015).

**Efectos no verificados:**

- **Argentina:** el resumen de *Value in Health* (2013) no se pudo abrir y el texto completo de Tobar (2008) quedó bloqueado (error 403).
- **México:** efectos de la reforma de 2008.
- **Perú y Colombia:** estudios de cumplimiento.
- **Portugal:** datos de INFARMED sobre genéricos después de 2012.
