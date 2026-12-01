# ==============================================================================
# Exporta o grao oficial dos Minigames Data Zoom Amazonia para JSON estatico
# ==============================================================================
#
# Le exclusivamente as 6 bases oficiais consolidadas do datazoom_viz:
#   1. data/pibmunic.rds                 (IBGE PIB dos Municipios, 2002-2023)
#   2. data/population.rds               (IBGE Populacao Censo/Estimativas, 2001-2026)
#   3. data/mapbiomas_cobertura_base.rds (MapBiomas Colecao 10, 1985-2024)
#   4. data/comex_exp_munic_base.rds     (MDIC Comex Stat, 1997-2025 completo)
#   5. data/saude_nascimentos_base.rds   (DATASUS SINASC, 1996-2024)
#   6. data/saude_mortalidade_base.rds   (DATASUS SIM, 1996-2024)
#
# Filtro estrito de Amazonia Legal: 772 municipios oficiais (amazonia_legal == 1)
# e seus 9 estados.
#
# Como rodar (a partir da raiz do repositorio amazonia-site):
#   Rscript scripts/export_minigames_web.R
# ==============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(jsonlite)
})

viz_dir <- Sys.getenv("DATAZOOM_VIZ_DIR", unset = "../datazoom_viz")
out_path <- Sys.getenv("OUT_JSON_PATH", unset = "assets/data/minigames_data.json")

data_dir <- file.path(viz_dir, "data")
if (!dir.exists(data_dir)) {
  stop("Diretorio de dados .rds nao encontrado em: ", normalizePath(data_dir, mustWork = FALSE))
}

state_names_map <- c(
  AC = "Acre",
  AM = "Amazonas",
  AP = "Amap\u00e1",
  MA = "Maranh\u00e3o",
  MT = "Mato Grosso",
  PA = "Par\u00e1",
  RO = "Rond\u00f4nia",
  RR = "Roraima",
  TO = "Tocantins"
)

# ------------------------------------------------------------------------------
# 1. PIB Municipal (data/pibmunic.rds) - load_pibmunic()
# ------------------------------------------------------------------------------
cat("1/6 Processando IBGE PIB dos Municipios (pibmunic.rds)...\n")
pib_raw <- readRDS(file.path(data_dir, "pibmunic.rds"))
pib_year <- max(as.integer(pib_raw$ano[pib_raw$nivel == "municipio"]), na.rm = TRUE)

pib_final <- pib_raw %>%
  filter(nivel == "municipio", amazonia_legal == 1, as.integer(ano) == pib_year) %>%
  transmute(
    cod_ibge = as.character(cod_ibge),
    name = as.character(nome),
    uf = as.character(uf),
    state_name = unname(state_names_map[as.character(uf)]),
    gdp_mil = round(coalesce(as.numeric(pib), 0))
  ) %>%
  distinct(cod_ibge, .keep_all = TRUE)

stopifnot("Amazonia Legal deve ter exatamente 772 municipios em pibmunic.rds" = nrow(pib_final) == 772)

# ------------------------------------------------------------------------------
# 2. Populacao (data/population.rds) - load_population()
# ------------------------------------------------------------------------------
cat("2/6 Processando IBGE Populacao (population.rds)...\n")
pop_raw <- readRDS(file.path(data_dir, "population.rds")) %>%
  filter(nivel == "municipio", amazonia_legal == 1)

pop_years_avail <- sort(unique(as.integer(pop_raw$ano)))
pop_year <- max(pop_years_avail, na.rm = TRUE)
pop_year_pib <- if (pib_year %in% pop_years_avail) pib_year else max(pop_years_avail[pop_years_avail < pib_year])

get_pop_year <- function(yr, col_name) {
  pop_raw %>%
    filter(as.integer(ano) == yr) %>%
    transmute(
      cod_ibge = as.character(cod_ibge),
      !!col_name := round(coalesce(as.numeric(populacao), 0))
    ) %>%
    distinct(cod_ibge, .keep_all = TRUE)
}

pop_latest  <- get_pop_year(pop_year, "pop")
pop_for_pib <- get_pop_year(pop_year_pib, "pop_pib")

# ------------------------------------------------------------------------------
# 3. MapBiomas Cobertura do Solo (data/mapbiomas_cobertura_base.rds) - Colecao 10
# ------------------------------------------------------------------------------
cat("3/6 Processando MapBiomas Cobertura Colecao 10 (mapbiomas_cobertura_base.rds)...\n")
mb_raw <- readRDS(file.path(data_dir, "mapbiomas_cobertura_base.rds")) %>%
  filter(amazonia_legal == TRUE)
mb_year <- max(as.integer(mb_raw$ano), na.rm = TRUE)

mb_year_df <- mb_raw %>%
  filter(as.integer(ano) == mb_year)

mb_area <- mb_year_df %>%
  group_by(cod_ibge = as.character(cod_municipio)) %>%
  summarise(
    name_mb = first(as.character(municipio)),
    area_km2 = round(first(as.numeric(area_municipio_km2)), 1),
    .groups = "drop"
  )

mb_forest <- mb_year_df %>%
  filter(nivel == 1, classe_en == "Forest") %>%
  group_by(cod_ibge = as.character(cod_municipio)) %>%
  summarise(forest_km2 = round(sum(as.numeric(area_ha), na.rm = TRUE) / 100, 1), .groups = "drop")

mb_pasture <- mb_year_df %>%
  filter(nivel == 2, classe_en == "Pasture") %>%
  group_by(cod_ibge = as.character(cod_municipio)) %>%
  summarise(pasture_km2 = round(sum(as.numeric(area_ha), na.rm = TRUE) / 100, 1), .groups = "drop")

mb_agri <- mb_year_df %>%
  filter(nivel == 2, classe_en == "Agriculture") %>%
  group_by(cod_ibge = as.character(cod_municipio)) %>%
  summarise(agri_km2 = round(sum(as.numeric(area_ha), na.rm = TRUE) / 100, 1), .groups = "drop")

mb_final <- mb_area %>%
  left_join(mb_forest, by = "cod_ibge") %>%
  left_join(mb_pasture, by = "cod_ibge") %>%
  left_join(mb_agri, by = "cod_ibge") %>%
  mutate(
    forest_km2 = coalesce(forest_km2, 0),
    pasture_km2 = coalesce(pasture_km2, 0),
    agri_km2 = coalesce(agri_km2, 0),
    forest_pct = round(pmin(100, pmax(0, 100 * forest_km2 / pmax(1, area_km2))), 1)
  )

# ------------------------------------------------------------------------------
# 4. Comex Stat Exportacoes Municipais (data/comex_exp_munic_base.rds)
# ------------------------------------------------------------------------------
cat("4/6 Processando MDIC Comex Stat (comex_exp_munic_base.rds)...\n")
comex_raw <- readRDS(file.path(data_dir, "comex_exp_munic_base.rds"))
comex_year <- max(as.integer(comex_raw$ano[!comex_raw$ano_parcial]), na.rm = TRUE)

comex_final <- comex_raw %>%
  filter(as.integer(ano) == comex_year, !ano_parcial) %>%
  group_by(cod_ibge = as.character(cod_municipio)) %>%
  summarise(exports_usd = round(sum(as.numeric(valor_fob), na.rm = TRUE)), .groups = "drop")

pop_year_comex <- if (comex_year %in% pop_years_avail) comex_year else pop_year
pop_for_comex  <- get_pop_year(pop_year_comex, "pop_comex")

# ------------------------------------------------------------------------------
# 5. Saude - Nascimentos (data/saude_nascimentos_base.rds - DATASUS SINASC)
# ------------------------------------------------------------------------------
cat("5/6 Processando DATASUS SINASC (saude_nascimentos_base.rds)...\n")
nasc_raw <- readRDS(file.path(data_dir, "saude_nascimentos_base.rds")) %>%
  filter(amazonia_legal == TRUE)
nasc_year <- max(as.integer(nasc_raw$ano), na.rm = TRUE)

nasc_final <- nasc_raw %>%
  filter(as.integer(ano) == nasc_year) %>%
  group_by(cod_ibge = as.character(cod_municipio)) %>%
  summarise(
    births = sum(as.numeric(nascidos_vivos), na.rm = TRUE),
    cesareos_sum = sum(as.numeric(cesareos), na.rm = TRUE),
    parto_valid = sum(as.numeric(nascidos_vivos) - coalesce(as.numeric(parto_ignorado), 0), na.rm = TRUE),
    prenatal_sum = sum(as.numeric(prenatal_7mais), na.rm = TRUE),
    prenatal_valid = sum(as.numeric(nascidos_vivos) - coalesce(as.numeric(prenatal_ignorado), 0), na.rm = TRUE),
    .groups = "drop"
  )

# ------------------------------------------------------------------------------
# 6. Saude - Mortalidade (data/saude_mortalidade_base.rds - DATASUS SIM)
#    Filtra obitos nao fetais (!fetal) conforme padrao epidemiologico.
# ------------------------------------------------------------------------------
cat("6/6 Processando DATASUS SIM (saude_mortalidade_base.rds)...\n")
mort_raw <- readRDS(file.path(data_dir, "saude_mortalidade_base.rds")) %>%
  filter(amazonia_legal == TRUE, !fetal)
mort_year <- max(as.integer(mort_raw$ano), na.rm = TRUE)

mort_final <- mort_raw %>%
  filter(as.integer(ano) == mort_year) %>%
  group_by(cod_ibge = as.character(cod_municipio)) %>%
  summarise(
    deaths = sum(as.numeric(obitos), na.rm = TRUE),
    infant_deaths = sum(as.numeric(obitos)[faixa_etaria == "<1"], na.rm = TRUE),
    .groups = "drop"
  )

saude_year <- min(nasc_year, mort_year)
pop_year_saude <- if (saude_year %in% pop_years_avail) saude_year else pop_year
pop_for_saude  <- get_pop_year(pop_year_saude, "pop_saude")

# ------------------------------------------------------------------------------
# Consolidacao da Tabela de Municipios (772 linhas)
# ------------------------------------------------------------------------------
muni_joined <- pib_final %>%
  left_join(pop_latest, by = "cod_ibge") %>%
  left_join(pop_for_pib, by = "cod_ibge") %>%
  left_join(pop_for_comex, by = "cod_ibge") %>%
  left_join(pop_for_saude, by = "cod_ibge") %>%
  left_join(mb_final, by = "cod_ibge") %>%
  left_join(comex_final, by = "cod_ibge") %>%
  left_join(nasc_final, by = "cod_ibge") %>%
  left_join(mort_final, by = "cod_ibge") %>%
  mutate(
    name = coalesce(name_mb, sub(" - .*$", "", name)),
    exports_usd = coalesce(exports_usd, 0),
    gd_ppc = round((gdp_mil * 1000) / pmax(1, pop_pib)),
    exports_pc = round(exports_usd / pmax(1, pop_comex), 1),
    births = round(coalesce(births, 0)),
    cesareos_sum = coalesce(cesareos_sum, 0),
    parto_valid = coalesce(parto_valid, 0),
    prenatal_sum = coalesce(prenatal_sum, 0),
    prenatal_valid = coalesce(prenatal_valid, 0),
    deaths = round(coalesce(deaths, 0)),
    infant_deaths = round(coalesce(infant_deaths, 0)),
    cesarean_pct = round(ifelse(parto_valid > 0, 100 * cesareos_sum / parto_valid, 0), 1),
    prenatal_7mais_pct = round(ifelse(prenatal_valid > 0, 100 * prenatal_sum / prenatal_valid, 0), 1),
    birth_rate_1k = round(1000 * births / pmax(1, pop_saude), 1),
    mortality_rate_1k = round(1000 * deaths / pmax(1, pop_saude), 1),
    infant_mort_rate = round(ifelse(births > 0, 1000 * infant_deaths / births, 0), 1)
  )

muni_table <- muni_joined %>%
  select(
    id = cod_ibge,
    name,
    uf,
    pop,
    area_km2,
    gdp_mil,
    gd_ppc,
    exports_usd,
    exports_pc,
    forest_km2,
    forest_pct,
    pasture_km2,
    agri_km2,
    births,
    birth_rate_1k,
    cesarean_pct,
    prenatal_7mais_pct,
    deaths,
    mortality_rate_1k,
    infant_mort_rate
  ) %>%
  arrange(uf, name)

# ------------------------------------------------------------------------------
# Consolidacao da Tabela dos 9 Estados (agregacao oficial da Amazonia Legal)
# ------------------------------------------------------------------------------
state_table <- muni_joined %>%
  group_by(uf, name = state_name) %>%
  summarise(
    n_munis = n(),
    pop_sum = sum(pop, na.rm = TRUE),
    pop_pib_sum = sum(pop_pib, na.rm = TRUE),
    pop_comex_sum = sum(pop_comex, na.rm = TRUE),
    pop_saude_sum = sum(pop_saude, na.rm = TRUE),
    area_sum = round(sum(area_km2, na.rm = TRUE), 1),
    gdp_mil_sum = sum(gdp_mil, na.rm = TRUE),
    exports_usd_sum = sum(exports_usd, na.rm = TRUE),
    forest_km2_sum = round(sum(forest_km2, na.rm = TRUE), 1),
    pasture_km2_sum = round(sum(pasture_km2, na.rm = TRUE), 1),
    agri_km2_sum = round(sum(agri_km2, na.rm = TRUE), 1),
    births_sum = sum(births, na.rm = TRUE),
    cesareos_tot = sum(cesareos_sum, na.rm = TRUE),
    parto_valid_tot = sum(parto_valid, na.rm = TRUE),
    prenatal_tot = sum(prenatal_sum, na.rm = TRUE),
    prenatal_valid_tot = sum(prenatal_valid, na.rm = TRUE),
    deaths_sum = sum(deaths, na.rm = TRUE),
    infant_deaths_sum = sum(infant_deaths, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  transmute(
    uf,
    name,
    n_munis,
    pop = pop_sum,
    area_km2 = area_sum,
    gdp_mil = gdp_mil_sum,
    gd_ppc = round((gdp_mil_sum * 1000) / pmax(1, pop_pib_sum)),
    exports_usd = exports_usd_sum,
    exports_pc = round(exports_usd_sum / pmax(1, pop_comex_sum), 1),
    forest_km2 = forest_km2_sum,
    forest_pct = round(100 * forest_km2_sum / pmax(1, area_sum), 1),
    pasture_km2 = pasture_km2_sum,
    agri_km2 = agri_km2_sum,
    births = births_sum,
    birth_rate_1k = round(1000 * births_sum / pmax(1, pop_saude_sum), 1),
    cesarean_pct = round(100 * cesareos_tot / pmax(1, parto_valid_tot), 1),
    prenatal_7mais_pct = round(100 * prenatal_tot / pmax(1, prenatal_valid_tot), 1),
    deaths = deaths_sum,
    mortality_rate_1k = round(1000 * deaths_sum / pmax(1, pop_saude_sum), 1),
    infant_mort_rate = round(1000 * infant_deaths_sum / pmax(1, births_sum), 1)
  ) %>%
  arrange(name)

# ------------------------------------------------------------------------------
# Validacoes de Sanidade ("os dados precisam fazer sentido")
# ------------------------------------------------------------------------------
stopifnot(
  "Devem existir exatamente 772 municipios na Amazonia Legal" = nrow(muni_table) == 772,
  "Devem existir exatamente 9 estados na Amazonia Legal" = nrow(state_table) == 9,
  "Nenhum NA permitido na tabela de municipios" = sum(is.na(muni_table)) == 0,
  "Nenhum NA permitido na tabela de estados" = sum(is.na(state_table)) == 0,
  "Percentual de floresta deve estar entre 0 e 100" = all(muni_table$forest_pct >= 0 & muni_table$forest_pct <= 100),
  "Percentual de cesareas deve estar entre 0 e 100" = all(muni_table$cesarean_pct >= 0 & muni_table$cesarean_pct <= 100),
  "Percentual de pre-natal 7+ deve estar entre 0 e 100" = all(muni_table$prenatal_7mais_pct >= 0 & muni_table$prenatal_7mais_pct <= 100),
  "Populacao positiva em todos os municipios" = all(muni_table$pop > 0),
  "PIB positivo em todos os municipios" = all(muni_table$gdp_mil > 0)
)

# ------------------------------------------------------------------------------
# Metadados e Dicionario de Indicadores (6 bases oficiais)
# ------------------------------------------------------------------------------
payload <- list(
  meta = list(
    generated_at = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    package = "datazoom.amazonia",
    scope = "Amaz\u00f4nia Legal (772 munic\u00edpios oficiais - amazonia_legal == 1)",
    n_states = nrow(state_table),
    n_municipalities = nrow(muni_table),
    years = list(
      mapbiomas = mb_year,
      comex = comex_year,
      pib = pib_year,
      population = pop_year,
      population_pib_denom = pop_year_pib,
      population_comex_denom = pop_year_comex,
      saude_nascimentos = nasc_year,
      saude_mortalidade = mort_year,
      population_saude_denom = pop_year_saude
    )
  ),
  dictionary = list(
    pop = list(label = "Popula\u00e7\u00e3o Residente", unit = "hab.", year = pop_year, source = "IBGE / Estimativas & Censo (load_population)", fn = "load_population"),
    area_km2 = list(label = "\u00c1rea Territorial", unit = "km\u00b2", year = mb_year, source = "MapBiomas Cole\u00e7\u00e3o 10 (load_mapbiomas)", fn = "load_mapbiomas"),
    gdp_mil = list(label = "PIB Municipal Total", unit = "Mil R$", year = pib_year, source = "IBGE / PIB dos Munic\u00edpios (load_pibmunic)", fn = "load_pibmunic"),
    gd_ppc = list(label = "PIB per capita", unit = "R$", year = pib_year, source = sprintf("IBGE / PIB (%d) e Popula\u00e7\u00e3o Censo (%d)", pib_year, pop_year_pib), fn = "load_pibmunic"),
    exports_usd = list(label = "Exporta\u00e7\u00f5es Totais (FOB)", unit = "US$ FOB", year = comex_year, source = "MDIC / Comex Stat (load_br_trade)", fn = "load_br_trade"),
    exports_pc = list(label = "Exporta\u00e7\u00f5es per capita (FOB)", unit = "US$ FOB / hab", year = comex_year, source = sprintf("MDIC / Comex Stat (%d) e IBGE Popula\u00e7\u00e3o (%d)", comex_year, pop_year_comex), fn = "load_br_trade"),
    forest_km2 = list(label = "Cobertura Florestal Natural", unit = "km\u00b2", year = mb_year, source = "MapBiomas Cole\u00e7\u00e3o 10 (load_mapbiomas)", fn = "load_mapbiomas"),
    forest_pct = list(label = "Propor\u00e7\u00e3o de Cobertura Florestal", unit = "% da \u00e1rea", year = mb_year, source = "MapBiomas Cole\u00e7\u00e3o 10 (load_mapbiomas)", fn = "load_mapbiomas"),
    pasture_km2 = list(label = "\u00c1rea de Pastagem", unit = "km\u00b2", year = mb_year, source = "MapBiomas Cole\u00e7\u00e3o 10 (load_mapbiomas)", fn = "load_mapbiomas"),
    agri_km2 = list(label = "\u00c1rea Agr\u00edcola", unit = "km\u00b2", year = mb_year, source = "MapBiomas Cole\u00e7\u00e3o 10 (load_mapbiomas)", fn = "load_mapbiomas"),
    births = list(label = "Nascidos Vivos", unit = "nascimentos", year = nasc_year, source = "DATASUS / SINASC (load_datasus)", fn = "load_datasus"),
    birth_rate_1k = list(label = "Taxa de Natalidade", unit = "por 1.000 hab.", year = nasc_year, source = sprintf("DATASUS / SINASC (%d) e IBGE Popula\u00e7\u00e3o (%d)", nasc_year, pop_year_saude), fn = "load_datasus"),
    cesarean_pct = list(label = "Propor\u00e7\u00e3o de Partos Ces\u00e1reos", unit = "% dos partos", year = nasc_year, source = "DATASUS / SINASC (load_datasus)", fn = "load_datasus"),
    prenatal_7mais_pct = list(label = "Pr\u00e9-natal Adequado (7+ consultas)", unit = "% dos nascimentos", year = nasc_year, source = "DATASUS / SINASC (load_datasus)", fn = "load_datasus"),
    deaths = list(label = "\u00d3bitos Totais (n\u00e3o fetais)", unit = "\u00f3bitos", year = mort_year, source = "DATASUS / SIM (load_datasus)", fn = "load_datasus"),
    mortality_rate_1k = list(label = "Taxa de Mortalidade Geral", unit = "por 1.000 hab.", year = mort_year, source = sprintf("DATASUS / SIM (%d) e IBGE Popula\u00e7\u00e3o (%d)", mort_year, pop_year_saude), fn = "load_datasus"),
    infant_mort_rate = list(label = "Taxa de Mortalidade Infantil", unit = "por 1.000 nascidos vivos", year = mort_year, source = "DATASUS / SIM e SINASC (load_datasus)", fn = "load_datasus")
  ),
  states = state_table,
  municipalities = muni_table
)

dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)
json_txt <- toJSON(
  payload,
  dataframe = "rows",
  auto_unbox = TRUE,
  digits = 1,
  na = "null",
  pretty = FALSE
)
writeLines(json_txt, out_path, useBytes = TRUE)

size_kb <- round(file.info(out_path)$size / 1024, 1)
cat(sprintf(
  "Sucesso! Exportado %s (%s KB) com %d estados e %d municipios (PIB %d, Pop %d, MapBiomas %d, Comex %d, SINASC %d, SIM %d).\n",
  out_path, size_kb, nrow(state_table), nrow(muni_table), pib_year, pop_year, mb_year, comex_year, nasc_year, mort_year
))
