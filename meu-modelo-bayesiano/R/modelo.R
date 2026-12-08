library(brms)
library(cmdstanr)
library(tidyverse)
library(tidyr)
library(vroom)
library(readxl)

cmdstanr::cmdstan_version()

# dados <- vroom("meu-modelo-bayesiano/data/dados.csv",delim=';',locale=locale(encoding='Latin1'))
dados < - read_excel("meu-modelo-bayesiano/data/dados_xlsx.xlsx")

dados <- dados %>%
  mutate(
    S = as.numeric(gsub(",", ".", S)),
    S_sd = as.numeric(gsub(",", ".", S_sd)),
    INSE = as.numeric(gsub(",", ".", INSE))
  )

head(dados)

modelo <- brm(
  S ~ D * (etapa + disc + INSE) + Rural + E2025 + (1 | cre/escola),
  data = drop_na(dados), family = gaussian(), chains = 4, cores = 2, 
  backend='cmdstanr', seed=2003
)

saveRDS(modelo, "meu-modelo-bayesiano/results/modelo.rds")

capture.output(
  summary(modelo),
  file = "meu-modelo-bayesiano/results/resumo.txt"
)

png("meu-modelo-bayesiano/results/diagnosticos.png",
    width = 1200, height = 900)

plot(modelo)

dev.off()
