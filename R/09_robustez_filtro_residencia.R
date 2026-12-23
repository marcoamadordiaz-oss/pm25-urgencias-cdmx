# =============================================================================
# 09_robustez_filtro_residencia.R
# -----------------------------------------------------------------------------
# QUÉ HACE
#   Re-estima las cinco especificaciones de 06_ (principal y R1–R4) contando
#   solo a los pacientes que viven en la alcaldía del hospital, y separa de dónde viene cualquier
#   cambio con una comparación en tres pasos:
#     A. Muestra principal: todos los hospitales y todos los pacientes.
#     B. Composición: solo los hospitales que siguen cumpliendo el criterio
#        de selección con residentes, pero con todos sus pacientes.
#     C. Residencia: esos mismos hospitales, contando solo a residentes.
#   Si B ya se parece a C, el cambio se debe a QUÉ hospitales quedan. Si B se
#   parece a A y solo C cambia, se debe a medir mejor la exposición.
#
# POR QUÉ
#   La exposición se asigna por la ubicación del hospital. Un paciente que vive
#   en otra alcaldía respiró el aire de su colonia, no el del hospital; los
#   hospitales de referencia reciben muchos pacientes de lejos. Contar solo a
#   residentes de la misma alcaldía reduce ese error de medición, a costa de
#   perder observaciones.
#
# DECISIONES
#   - Residente: ENTRESIDENCIA = 9 (CDMX) y MUNRESIDENCIA = alcaldía del hospital
#     (catálogo CLUES). Se construye en 02_ a partir de los registros
#     individuales; aquí solo se usan los conteos agregados.
#   - La base 2013 trae MUNRESIDENCIA mal capturado (todos con el mismo código),
#     así que del 26-dic-2012 al 25-dic-2013 no hay dato de residencia. Esos
#     días se excluyen en A, B y C para que las tres columnas usen los mismos días.
#   - Hospitales en B y C: los de la muestra principal que, contando solo
#     residentes, tienen al menos un residente en >= 70% de los días de su
#     periodo activo; por grupo, además >= 5% de días con un residente del grupo.
#     Es la misma regla de 05_, aplicada a los conteos de residentes. Es una
#     característica del hospital: se calcula una vez sobre la muestra principal
#     (los hospitales de R1 son un subconjunto de ella) y se cruza con la
#     muestra de cada especificación.
#   - Especificaciones: Principal; R1 panel balanceado; R2 incluye mar-2020 a
#     dic-2021; R3 solo 2015–2023; R4 EF de mes + año en lugar de año × mes.
#
# SALIDAS
#   output/tablas/robustez_filtro_residencia.csv
#   output/diagnosticos/diag_hospitales_residencia.csv
#   output/figuras/09_filtro_residencia_tres_pasos.png
# =============================================================================

suppressPackageStartupMessages({
  library(data.table)
  library(fixest)
  library(ggplot2)
})
source(here::here("R", "config.R"))

UMBRAL_DIAS  <- 70
UMBRAL_GRUPO <- 5
FE_PRINCIPAL <- "CLUES_std + anio_mes + dia_semana"
FE_ANTERIOR  <- "CLUES_std + mes + anio + dia_semana"
VCOV <- ~CLUES_std + fecha

panel <- fread(file.path(DIR_INT, "panel_hospital_dia_2012_2024.csv"))
panel[, fecha := as.Date(fecha)]
panel <- panel[!is.na(pm25_ma5_10) & !is.na(temp) & !is.na(humedad) & !is.na(n_total_res)]
base  <- panel[m_principal == TRUE & covid == FALSE]
cat("Hospital-días con dato de residencia:", format(nrow(base), big.mark = ","), "\n")

# -----------------------------------------------------------------------------
# 1. Hospitales que cumplen el criterio con residentes
# -----------------------------------------------------------------------------
sel <- base[, .(dias = .N,
                pct_dias_res = 100 * mean(n_total_res > 0),
                pct_ninos_res = 100 * mean(n_ninos_res > 0),
                pct_mayores_res = 100 * mean(n_mayores_res > 0),
                pct_pacientes_residentes = 100 * sum(n_total_res) / sum(n_total),
                g_ninos = g_ninos[1], g_mayores = g_mayores[1]), by = CLUES_std]
sel[, `:=`(h_total = pct_dias_res >= UMBRAL_DIAS)]
sel[, `:=`(h_ninos = h_total & g_ninos & pct_ninos_res >= UMBRAL_GRUPO,
           h_mayores = h_total & g_mayores & pct_mayores_res >= UMBRAL_GRUPO)]
coord <- fread(file.path(DIR_CAT, "clues_cdmx.csv"), colClasses = "character", encoding = "UTF-8")
sel <- unique(coord[, .(CLUES_std = CLUES, nombre = `NOMBRE DE LA UNIDAD`)], by = "CLUES_std")[sel, on = "CLUES_std"]
setorder(sel, pct_pacientes_residentes)
fwrite(sel, file.path(DIR_DIAG, "diag_hospitales_residencia.csv"))

cat("\n=== HOSPITALES CON EL FILTRO DE RESIDENCIA ===\n")
cat("Total:", sel[h_total == TRUE, .N], "de", nrow(sel),
    "| niños:", sel[h_ninos == TRUE, .N], "de", sel[g_ninos == TRUE, .N],
    "| mayores:", sel[h_mayores == TRUE, .N], "de", sel[g_mayores == TRUE, .N], "\n")
cat("Hospitales que salen (menor % de pacientes residentes primero):\n")
print(sel[h_total == FALSE, .(CLUES_std, nombre = substr(nombre, 1, 45),
                              `% pacientes residentes` = round(pct_pacientes_residentes, 1),
                              `% días con residentes` = round(pct_dias_res, 1))])

# -----------------------------------------------------------------------------
# 2. Comparación en tres pasos
# -----------------------------------------------------------------------------
grupos <- list(
  list(y = "n_total",   y_res = "n_total_res",   etiqueta = "Total",
       g = quote(TRUE),              h = "h_total"),
  list(y = "n_ninos",   y_res = "n_ninos_res",   etiqueta = "Niños < 5 años",
       g = quote(g_ninos == TRUE),   h = "h_ninos"),
  list(y = "n_mayores", y_res = "n_mayores_res", etiqueta = "Adultos > 65 años",
       g = quote(g_mayores == TRUE), h = "h_mayores")
)
pasos <- c(A = "A. Muestra principal", B = "B. Mismos hospitales que C, todos los pacientes",
           C = "C. Solo residentes de la alcaldía")

specs <- list(
  "Principal"              = quote(m_principal == TRUE  & covid == FALSE),
  "R1: Panel balanceado"   = quote(m_balanceado == TRUE & covid == FALSE),
  "R2: Incluye COVID"      = quote(m_principal == TRUE),
  "R3: Solo 2015–2023"     = quote(m_principal == TRUE  & covid == FALSE & anio %in% 2015:2023),
  "R4: EF mes + año"       = quote(m_principal == TRUE  & covid == FALSE)
)

estimar <- function(d, y, fe) {
  m  <- fepois(as.formula(paste(y, "~ pm25_ma5_10 + temp + humedad |", fe)), data = d, vcov = VCOV)
  ct <- coeftable(m)["pm25_ma5_10", ]
  data.table(beta = ct[[1]], ee = ct[[2]], p = ct[[4]], obs = nobs(m),
             hospitales = uniqueN(d[obs(m), CLUES_std]), urgencias = sum(d[obs(m)][[y]]))
}

filas <- list()
for (s in names(specs)) {
  fe <- if (startsWith(s, "R4")) FE_ANTERIOR else FE_PRINCIPAL
  for (g in grupos) {
    hosp_c <- sel[get(g$h) == TRUE, CLUES_std]
    dA <- panel[eval(specs[[s]])][eval(g$g)]
    dB <- dA[CLUES_std %in% hosp_c]
    for (k in c("A", "B", "C")) {
      d <- if (k == "A") dA else dB
      y <- if (k == "C") g$y_res else g$y
      filas[[length(filas) + 1]] <- cbind(especificacion = s, grupo = g$etiqueta,
                                          paso = pasos[[k]], estimar(d, y, fe))
    }
  }
}
res <- rbindlist(filas)
res[, `:=`(pct = 100 * (exp(beta) - 1),
           pct_li = 100 * (exp(beta - 1.96 * ee) - 1),
           pct_ls = 100 * (exp(beta + 1.96 * ee) - 1))]
res[, p_holm := p.adjust(p, "holm"), by = .(especificacion, paso)]
fwrite(res, file.path(DIR_TAB, "robustez_filtro_residencia.csv"))

cat("\n=== FILTRO DE RESIDENCIA: % por +10 µg/m³ (MA5) ===\n")
print(res[, .(especificacion, grupo, paso = substr(paso, 1, 2), `%` = round(pct, 2),
              IC95 = sprintf("[%.2f, %.2f]", pct_li, pct_ls), p = round(p, 3),
              p_Holm = round(p_holm, 3), hospitales, urgencias = format(urgencias, big.mark = ","))])

# -----------------------------------------------------------------------------
# 3. Gráfica
# -----------------------------------------------------------------------------
res[, `:=`(grupo = factor(grupo, levels = sapply(grupos, `[[`, "etiqueta")),
           especificacion = factor(especificacion, levels = rev(names(specs))),
           paso = factor(paso, levels = rev(pasos)))]
pd <- position_dodge(width = 0.7)
g <- ggplot(res, aes(pct, especificacion, colour = paso)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_errorbarh(aes(xmin = pct_li, xmax = pct_ls), height = 0.25, linewidth = 0.7, position = pd) +
  geom_point(size = 2.4, position = pd) +
  geom_text(aes(x = pct_ls, label = sprintf("%.2f%% (%d)", pct, hospitales)), hjust = -0.1,
            size = 2.6, position = pd, show.legend = FALSE) +
  facet_wrap(~grupo, nrow = 1, scales = "free_x") +
  scale_x_continuous(expand = expansion(mult = c(0.05, 0.3))) +
  scale_colour_manual(values = setNames(c("#1f4e79", "#7f9c3a", "#c0792a"), pasos),
                      breaks = pasos, name = NULL) +
  guides(colour = guide_legend(nrow = 1)) +
  labs(title = "Robustez: atribuir la exposición solo a residentes de la alcaldía del hospital",
       subtitle = "Cambio % en urgencias diarias por +10 µg/m³ de PM2.5 (promedio de 5 días), IC 95%; entre paréntesis, número de hospitales.\nB usa los hospitales de C con todos sus pacientes: separa el efecto de la composición de hospitales del de la residencia.",
       x = "% de cambio en urgencias diarias", y = NULL,
       caption = "Poisson con EF de hospital, año × mes (R4: mes + año) y día de la semana; errores agrupados por hospital y fecha.\nSe excluye 26-dic-2012 a 25-dic-2013 (sin dato de residencia). Fuente: DGIS/SINAIS, SIMAT. Elaboración propia.") +
  theme_minimal(base_size = 11) +
  theme(strip.text = element_text(face = "bold"), plot.title = element_text(face = "bold"),
        legend.position = "top")
ggsave(file.path(DIR_FIG, "09_filtro_residencia_tres_pasos.png"), g, width = 13, height = 8, dpi = 150)

cat("\nListo.\n")
