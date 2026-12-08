library(brms)
library(cmdstanr)
library(tidyverse)
library(tidyr)
library(vroom)


cmdstanr::cmdstan_version()

dados <- vroom("meu-modelo-bayesiano/data/dados.csv",delim=';',locale=locale(encoding='Latin1'))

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
