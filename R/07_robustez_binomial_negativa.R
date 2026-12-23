# =============================================================================
# 07_robustez_binomial_negativa.R
# -----------------------------------------------------------------------------
# QUÉ HACE
#   Estima las cinco especificaciones de 06_ (principal y R1–R4) con un modelo
#   binomial negativo (fixest::fenegbin) y las compara con Poisson (fepois).
#
# POR QUÉ
#   Las urgencias diarias están sobredispersas (varianza mayor que la media).
#   El binomial negativo modela esa sobredispersión de forma explícita. El
#   Poisson sigue siendo el modelo declarado: con errores agrupados por
#   hospital y fecha es un estimador de pseudo-máxima verosimilitud cuyo
#   coeficiente es consistente aunque haya sobredispersión, y sus errores
#   estándar ya son válidos. Esta prueba verifica que el signo y la magnitud
#   no dependan de esa elección.
#
# ESPECIFICACIONES (las mismas cinco de 06_)
#   Principal : hospitales con >= 70% de días con registro, sin mar-2020 a dic-2021.
#               y ~ PM2.5 MA5/10 + temperatura + humedad | hospital + año×mes + día de semana
#   R1        : panel balanceado (>= 40% de días en cada año), sin COVID.
#   R2        : principal incluyendo mar-2020 a dic-2021.
#   R3        : principal solo 2015–2023.
#   R4        : principal con EF de mes + año en lugar de año × mes.
#   En todas, errores agrupados por hospital y fecha.
#
# SALIDAS
#   output/tablas/robustez_binomial_negativa.csv
#   output/figuras/07_poisson_vs_binomial_negativa.png
# =============================================================================

suppressPackageStartupMessages({
  library(data.table)
  library(fixest)
  library(ggplot2)
})
source(here::here("R", "config.R"))

panel <- fread(file.path(DIR_INT, "panel_hospital_dia_2012_2024.csv"))
panel[, fecha := as.Date(fecha)]
panel <- panel[!is.na(pm25_ma5_10) & !is.na(temp) & !is.na(humedad)]

grupos <- list(
  list(y = "n_total",   etiqueta = "Total",             filtro = quote(TRUE)),
  list(y = "n_ninos",   etiqueta = "Niños < 5 años",    filtro = quote(g_ninos == TRUE)),
  list(y = "n_mayores", etiqueta = "Adultos > 65 años", filtro = quote(g_mayores == TRUE))
)
specs <- list(
  "Principal"              = quote(m_principal == TRUE  & covid == FALSE),
  "R1: Panel balanceado"   = quote(m_balanceado == TRUE & covid == FALSE),
  "R2: Incluye COVID"      = quote(m_principal == TRUE),
  "R3: Solo 2015–2023"     = quote(m_principal == TRUE  & covid == FALSE & anio %in% 2015:2023),
  "R4: EF mes + año"       = quote(m_principal == TRUE  & covid == FALSE)
)
FE_PRINCIPAL <- "CLUES_std + anio_mes + dia_semana"
FE_ANTERIOR  <- "CLUES_std + mes + anio + dia_semana"
VCOV <- ~CLUES_std + fecha

filas <- list()
for (s in names(specs)) {
  fe <- if (startsWith(s, "R4")) FE_ANTERIOR else FE_PRINCIPAL
  for (g in grupos) {
    d  <- panel[eval(specs[[s]])][eval(g$filtro)]
    f  <- as.formula(paste(g$y, "~ pm25_ma5_10 + temp + humedad |", fe))
    mp <- fepois(f, data = d, vcov = VCOV)
    mn <- fenegbin(f, data = d, vcov = VCOV)
    y  <- d[obs(mp)][[g$y]]
    for (m in list(list(mod = mp, nombre = "Poisson"),
                   list(mod = mn, nombre = "Binomial negativa"))) {
      ct <- coeftable(m$mod)["pm25_ma5_10", ]
      filas[[length(filas) + 1]] <- data.table(
        especificacion = s, grupo = g$etiqueta, modelo = m$nombre,
        beta = ct[[1]], ee = ct[[2]], p = ct[[4]], obs = nobs(m$mod),
        hospitales = uniqueN(d[obs(m$mod), CLUES_std]),
        theta = if (m$nombre == "Binomial negativa") unname(m$mod$theta) else NA_real_,
        razon_var_media = var(y) / mean(y))
    }
  }
}
res <- rbindlist(filas)
res[, `:=`(pct = 100 * (exp(beta) - 1),
           pct_li = 100 * (exp(beta - 1.96 * ee) - 1),
           pct_ls = 100 * (exp(beta + 1.96 * ee) - 1))]
res[, p_holm := p.adjust(p, "holm"), by = .(especificacion, modelo)]
fwrite(res, file.path(DIR_TAB, "robustez_binomial_negativa.csv"))

cat("\n=== POISSON vs. BINOMIAL NEGATIVA: % por +10 µg/m³ (MA5) ===\n")
print(res[, .(especificacion, grupo, modelo, `%` = round(pct, 2),
              IC95 = sprintf("[%.2f, %.2f]", pct_li, pct_ls),
              p = round(p, 3), p_Holm = round(p_holm, 3), hospitales,
              theta = round(theta, 2), `var/media` = round(razon_var_media, 1))])
cat("\ntheta = parámetro de dispersión de la binomial negativa (Var = μ + μ²/θ);",
    "\nmientras más chico, mayor la sobredispersión.\n")

# -----------------------------------------------------------------------------
# Gráfica
# -----------------------------------------------------------------------------
res[, `:=`(grupo = factor(grupo, levels = sapply(grupos, `[[`, "etiqueta")),
           especificacion = factor(especificacion, levels = rev(names(specs))),
           modelo = factor(modelo, levels = c("Binomial negativa", "Poisson")))]
pd <- position_dodge(width = 0.6)
g <- ggplot(res, aes(pct, especificacion, colour = modelo)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_errorbarh(aes(xmin = pct_li, xmax = pct_ls), height = 0.25, linewidth = 0.7, position = pd) +
  geom_point(size = 2.6, position = pd) +
  geom_text(aes(x = pct_ls, label = sprintf("%.2f%%", pct)), hjust = -0.15, size = 2.8,
            position = pd, show.legend = FALSE) +
  facet_wrap(~grupo, nrow = 1, scales = "free_x") +
  scale_x_continuous(expand = expansion(mult = c(0.05, 0.22))) +
  scale_colour_manual(values = c("Poisson" = "#1f4e79", "Binomial negativa" = "#c0792a"),
                      breaks = c("Poisson", "Binomial negativa"), name = NULL) +
  labs(title = "Robustez: Poisson frente a binomial negativa en las cinco especificaciones",
       subtitle = "Cambio % en urgencias diarias por +10 µg/m³ de PM2.5 (promedio de 5 días), IC 95%.\nEF de hospital, año × mes (R4: mes + año) y día de la semana; clima; errores agrupados por hospital y fecha.",
       x = "% de cambio en urgencias diarias", y = NULL,
       caption = "Principal: hospitales con >= 70% de días con registro, 2012–2024 sin mar-2020 a dic-2021. Fuente: DGIS/SINAIS, SIMAT. Elaboración propia.") +
  theme_minimal(base_size = 11) +
  theme(strip.text = element_text(face = "bold"), plot.title = element_text(face = "bold"),
        legend.position = "top")
ggsave(file.path(DIR_FIG, "07_poisson_vs_binomial_negativa.png"), g, width = 12, height = 6.5, dpi = 150)

cat("\nListo.\n")
