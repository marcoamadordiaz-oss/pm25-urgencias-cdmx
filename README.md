# PM2.5 y urgencias respiratorias en hospitales públicos de la Ciudad de México, 2012–2024

**¿Los días con más contaminación por partículas finas (PM2.5) aumentan las visitas a urgencias por enfermedades respiratorias?**

Este repositorio contiene el análisis cuantitativo de la tesis de Maestría en Políticas Públicas (Escuela de Gobierno y Transformación Pública, Tecnológico de Monterrey) de Marco Antonio Amador Díaz. Une 13 años de registros de urgencias de la Secretaría de Salud con las redes de monitoreo atmosférico y meteorológico de la CDMX en un panel hospital-día, y estima la relación con modelos Poisson con efectos fijos.

> *English summary:* Hospital-day panel (2012–2024) linking respiratory emergency visits in Mexico City public hospitals (DGIS) to PM2.5 and weather from the city's monitoring networks (SIMAT). Poisson pseudo-maximum likelihood with hospital, year-by-month and day-of-week fixed effects and two-way clustered standard errors.

---

## Resultados principales

Cambio % en urgencias respiratorias diarias por cada **+10 µg/m³** de PM2.5 (promedio de 5 días):

| Especificación | Total | Niños < 5 años | Adultos > 65 años |
|---|---|---|---|
| **Principal** (31 hospitales, sin COVID) | 1.63 [−0.63, 3.95] | 1.51 [−0.97, 4.06] | 2.73 [−2.64, 8.40] |
| R1: panel balanceado | 1.56 [−0.87, 4.05] | 1.46 [−1.21, 4.20] | 4.50 [−1.18, 10.50] |
| R2: incluye 2020–2021 | 1.57 [−0.70, 3.89] | 1.51 [−0.99, 4.08] | 2.59 [−2.94, 8.43] |
| R3: solo 2015–2023 | 1.35 [−0.82, 3.56] | 1.21 [−1.17, 3.65] | 2.76 [−1.85, 7.59] |
| R4: EF mes + año (menos exigente) | **2.95 [1.08, 4.86]** | 1.83 [−0.08, 3.77] | 4.54 [−0.19, 9.50] |

IC 95% entre corchetes. En negritas, la única estimación significativa después de la corrección de Holm.

![Efecto de PM2.5 sobre urgencias respiratorias](output/figuras/06_efecto_pm25_poisson.png)

**Lectura.** Las asociaciones son positivas en todos los grupos y especificaciones (entre 1% y 3% por cada 10 µg/m³ en la especificación principal), pero con efectos fijos de año × mes ninguna se distingue de cero. Solo con efectos fijos menos exigentes (R4), que dejan entrar variación entre meses del mismo año, el efecto sobre el total es significativo. Esa variación puede reflejar choques estacionales —por ejemplo, temporadas de influenza que coinciden con la época seca de mayor contaminación— y no necesariamente un efecto del PM2.5. Con 31 hospitales y 11 años de datos, la precisión alcanza para descartar efectos mayores a ~4% en el total, pero no para distinguir de cero efectos pequeños, de 1%–2%.

## Pruebas de robustez

Las dos pruebas se corren con las mismas cinco especificaciones de la tabla anterior. Cambio % por +10 µg/m³ (IC 95%); en negritas, p < 0.05 después de Holm.

**Binomial negativa (`07_`).** Las urgencias están sobredispersas (varianza de 2 a 10 veces la media), así que se re-estima con `fenegbin`, que modela esa dispersión de forma explícita.

| Especificación | Total | Niños < 5 años | Adultos > 65 años |
|---|---|---|---|
| Principal | 2.13 [−0.61, 4.95] | 1.54 [−0.64, 3.77] | 3.05 [−2.43, 8.84] |
| R1: Panel balanceado | 2.28 [−0.75, 5.41] | 1.46 [−0.92, 3.89] | 4.96 [−0.87, 11.13] |
| R2: Incluye COVID | 1.79 [−0.99, 4.65] | 1.47 [−0.79, 3.79] | 2.88 [−2.79, 8.89] |
| R3: Solo 2015–2023 | 2.05 [−0.45, 4.62] | 1.39 [−1.10, 3.94] | 2.96 [−1.73, 7.88] |
| R4: EF mes + año | **3.66 [1.25, 6.12]** | 2.11 [0.16, 4.10] | 4.70 [0.02, 9.59] |

En las cinco especificaciones la binomial negativa da la misma dirección y una magnitud parecida o un poco mayor que Poisson, y el patrón es el mismo: solo el total en R4 sobrevive a Holm, igual que con Poisson. La conclusión no depende de suponer Poisson.

**Filtro por residencia (`09_`).** La exposición se asigna por la ubicación del hospital, pero un paciente que vive en otra alcaldía respiró el aire de su colonia. Se cuenta solo a quienes viven en la alcaldía del hospital, en los hospitales que siguen teniendo residentes en al menos 70% de sus días. El paso intermedio B (esos mismos hospitales, todos los pacientes) separa cuánto del cambio se debe a qué hospitales quedan y cuánto a la residencia; está en `output/tablas/robustez_filtro_residencia.csv` y en la figura `09_`.

| Especificación | Paso | Total | Niños < 5 años | Adultos > 65 años |
|---|---|---|---|---|
| Principal | A. Todos los pacientes, muestra completa | 1.12 [−1.02, 3.30] (31 h) | 0.96 [−1.43, 3.40] (25 h) | 2.21 [−3.05, 7.76] (19 h) |
|  | C. Solo residentes | 3.82 [−0.31, 8.12] (15 h) | 5.19 [−0.29, 10.96] (11 h) | 3.08 [−2.41, 8.89] (9 h) |
| R1: Panel balanceado | A. Todos los pacientes, muestra completa | 1.02 [−1.28, 3.39] (25 h) | 0.86 [−1.71, 3.50] (20 h) | 4.19 [−1.09, 9.75] (13 h) |
|  | C. Solo residentes | 3.86 [−0.34, 8.25] (14 h) | 5.08 [−0.47, 10.94] (10 h) | 3.13 [−2.48, 9.06] (8 h) |
| R2: Incluye COVID | A. Todos los pacientes, muestra completa | 1.03 [−1.10, 3.21] (31 h) | 0.94 [−1.48, 3.42] (25 h) | 2.05 [−3.27, 7.65] (19 h) |
|  | C. Solo residentes | 3.53 [−0.67, 7.91] (15 h) | 4.88 [−0.62, 10.69] (11 h) | 2.46 [−3.44, 8.72] (9 h) |
| R3: Solo 2015–2023 | A. Todos los pacientes, muestra completa | 1.35 [−0.82, 3.56] (31 h) | 1.21 [−1.17, 3.65] (25 h) | 2.76 [−1.85, 7.59] (19 h) |
|  | C. Solo residentes | 1.52 [−1.52, 4.65] (15 h) | 2.87 [0.21, 5.60] (11 h) | 2.69 [−2.34, 7.97] (9 h) |
| R4: EF mes + año | A. Todos los pacientes, muestra completa | **2.63 [0.73, 4.56]** (31 h) | 1.13 [−0.78, 3.07] (25 h) | 4.19 [−0.55, 9.15] (19 h) |
|  | C. Solo residentes | **4.40 [0.94, 7.97]** (15 h) | 3.93 [−0.78, 8.87] (11 h) | 3.82 [−0.72, 8.58] (9 h) |

- En cuatro de las cinco especificaciones el efecto sube al contar solo residentes: de ~1% a 3.5–4.4% en el total y de ~1% a 3.9–5.2% en niños. Entre 40% y 50% del aumento ya aparece en el paso B (mismos hospitales, todos los pacientes), así que se debe a qué hospitales quedan; el resto, a medir mejor la exposición.
- En R3 (2015–2023) el aumento en el total casi desaparece (1.52%), aunque en niños se mantiene (2.87%, p = 0.03 sin corregir). El resultado depende en parte de 2012–2014 y 2024, los años con menos estaciones o menos cobertura de temperatura.
- En adultos mayores el filtro no cambia nada.
- Con 15, 11 y 9 hospitales en el paso C, la evidencia es sugerente, no concluyente: solo el total con EF de mes + año sobrevive a Holm.

## Datos

| Fuente | Qué aporta | Periodo |
|---|---|---|
| DGIS, Secretaría de Salud — Subsistema de urgencias | Registros de urgencias con diagnóstico (CIE-10), edad y hospital (CLUES) | 2012–2026 |
| SIMAT — Red Automática de Monitoreo Atmosférico (RAMA) | PM2.5 horario por estación (13 estaciones en 2012; 17–21 desde 2015) | 2012–2024 |
| SIMAT — Red de Meteorología y Radiación Solar (REDMET) | Temperatura y humedad relativa horarias | 2012–2024 |
| DGIS — Catálogo CLUES | Ubicación de los hospitales | jun-2026 |

Se incluyen en `data/procesado/` los conteos agregados por hospital y día (también solo de residentes de la alcaldía del hospital) y la meteorología diaria por estación, suficientes para reproducir el modelo. Las bases originales (~15 GB, con registros individuales) no se suben; `data/raw/LEEME.md` explica cómo obtenerlas.

## Decisiones metodológicas clave

1. **Edad homologada.** La variable `CVEEDAD` indica la unidad de la edad y su catálogo cambia en 2020 (el código 3 significa *años* hasta 2019 y *días* desde 2020). Además, la edad no especificada se registra como 999. Ignorarlo cuenta esos registros como mayores de 65 y omite a los bebés registrados en meses: en 2022–2024, el grupo de > 65 años se sobrestima 45% y el de < 5 años se subestima 23% (`output/diagnosticos/diag_correccion_edad_2022_2024.csv`).
2. **Clave de hospital estable.** Las unidades que pasaron a IMSS-Bienestar cambiaron de CLUES (DFSSA → DFIMB); se unen con el catálogo CLUES (mismo nombre, mismo municipio y a menos de 500 m).
3. **Selección de hospitales.** Entran los hospitales con registros en al menos 70% de los días de su periodo activo; el panel balanceado (≥ 40% de días en cada año) es prueba de robustez.
4. **COVID-19.** Se excluye de marzo de 2020 a diciembre de 2021: las urgencias respiratorias cayeron ~80% por reconversión hospitalaria y por el registro de casos con códigos U07, no por cambios en la calidad del aire.
5. **Exposición.** Promedio de 24 h solo con ≥ 18 horas válidas (criterio de la NOM-025-SSA1); estación más cercana con dato o, si no hay, interpolación inversa a la distancia con las 3 más cercanas.
6. **Efectos fijos de año × mes**, para que el efecto se identifique con la variación día a día dentro de cada mes.

El detalle formal está en [`docs/modelo.md`](docs/modelo.md).

## Estructura

```
├── R/
│   ├── config.R                           rutas y parámetros comunes
│   ├── 00_diagnostico_formatos_urgencias.R  (opcional) revisa formatos de la DGIS
│   ├── 01_urgencias_extraer_armonizar.R   filtra CDMX + J00–J99 y homologa 2012–2026
│   ├── 02_urgencias_edad_conteos.R        edad homologada y conteos hospital-día
│   ├── 03_descargar_aire.R                descarga RAMA y REDMET
│   ├── 04_meteorologia_diaria.R           temperatura y humedad diarias por estación
│   ├── 05_panel_hospital_dia.R            exposición, selección de hospitales, panel
│   ├── 06_modelo_poisson.R                PPML, robustez de muestra y efectos fijos, Holm/BH
│   ├── 07_robustez_binomial_negativa.R    Poisson frente a binomial negativa (5 especificaciones)
│   ├── 09_robustez_filtro_residencia.R    solo residentes de la alcaldía del hospital (5 especificaciones)
│   └── run_all.R
├── data/
│   ├── catalogos/      CLUES y estaciones del SIMAT
│   ├── procesado/      conteos hospital-día y meteorología diaria (agregados)
│   ├── raw/            bases originales (no incluidas)
│   └── intermedio/     archivos regenerables (no incluidos)
├── output/
│   ├── figuras/
│   ├── tablas/
│   └── diagnosticos/
└── docs/modelo.md
```

## Cómo reproducir

Requiere R ≥ 4.2 y los paquetes `data.table`, `fixest`, `ggplot2`, `readr`, `readxl`, `R.utils` (para leer `.csv.gz`) y `here`.

```r
install.packages(c("data.table", "fixest", "ggplot2", "readr", "readxl", "R.utils", "here"))
source("R/run_all.R")   # baja PM2.5, arma el panel, estima y corre la robustez (≈ 10 min)
```

Para reconstruir los datos procesados desde las bases originales, coloca los archivos según `data/raw/LEEME.md` y cambia `desde_crudos <- TRUE` en `R/run_all.R` (≈ 1 hora).

## Limitaciones

- No se controla por otros contaminantes (O₃, NO₂, CO) que se mueven junto con el PM2.5.
- La exposición se asigna por ubicación del hospital, no por domicilio del paciente; el filtro por residencia (`09_`) lo atenúa pero deja alrededor de la mitad de los hospitales.
- La base 2013 de la DGIS trae mal capturado el municipio de residencia, por lo que `09_` excluye del 26-dic-2012 al 25-dic-2013.
- La red de monitoreo era más pequeña en 2012–2014, y la cobertura de temperatura en 2024 es de ~50%; R3 excluye esos años.
- La serie termina en 2024 porque REDMET no había publicado archivos anuales posteriores.

## Cita

Amador Díaz, M. A. (2026). *PM2.5 y urgencias respiratorias en hospitales públicos de la Ciudad de México, 2012–2024* [código y datos]. GitHub.

## Licencia

Código bajo licencia MIT. Los datos provienen de fuentes públicas de la Secretaría de Salud y del Gobierno de la Ciudad de México y se rigen por sus propios términos.
