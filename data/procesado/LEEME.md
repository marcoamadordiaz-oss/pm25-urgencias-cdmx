# Datos procesados (agregados)

Permiten correr el panel y el modelo sin descargar las bases originales.

| Archivo | Unidad | Generado por |
|---|---|---|
| `conteos_hospital_dia_2012_2026.csv.gz` | hospital × día: urgencias respiratorias totales, < 5 años, > 65 años y con edad desconocida; las columnas `*_res` cuentan solo a residentes de la alcaldía del hospital (vacías del 26-dic-2012 al 25-dic-2013, sin dato de residencia) | `R/02_urgencias_edad_conteos.R` |
| `meteo_diaria_estacion.csv.gz` | estación REDMET × día: temperatura y humedad relativa (días con ≥ 18 h válidas) | `R/04_meteorologia_diaria.R` |

Son conteos agregados por hospital y día; no contienen registros individuales.
