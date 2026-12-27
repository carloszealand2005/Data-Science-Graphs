suppressPackageStartupMessages({
  library(dplyr)
  library(httr)
  library(jsonlite)
})

df <- read.csv("Files/dataset_integrado_londres.csv", stringsAsFactors = FALSE)
coords <- df %>% select(latitude, longitude) %>% distinct()
cat("Total filas:", nrow(df), "| Coordenadas únicas:", nrow(coords), "\n")

coords$distrito <- NA_character_
coords$barrio <- NA_character_
coords$ciudad_region <- NA_character_

n_total <- nrow(coords)
tamano_lote <- 100
indices <- seq(1, n_total, by = tamano_lote)

for (inicio in indices) {
  fin <- min(inicio + tamano_lote - 1, n_total)
  geolocations <- lapply(inicio:fin, function(i) {
    list(longitude = coords$longitude[i], latitude = coords$latitude[i], radius = 500, limit = 1)
  })
  
  res <- POST("https://api.postcodes.io/postcodes", body = list(geolocations = geolocations), encode = "json")
  if (status_code(res) == 200) {
    parsed <- fromJSON(content(res, as = "text", encoding = "UTF-8"), simplifyVector = FALSE)
    for (j in seq_along(parsed$result)) {
      idx <- inicio + j - 1
      r <- parsed$result[[j]]$result
      if (!is.null(r) && length(r) > 0) {
        info <- r[[1]]
        coords$distrito[idx] <- ifelse(is.null(info$admin_district), NA_character_, info$admin_district)
        coords$barrio[idx] <- ifelse(is.null(info$admin_ward), NA_character_, info$admin_ward)
        coords$ciudad_region[idx] <- ifelse(is.null(info$region), NA_character_, info$region)
      }
    }
  }
  if (inicio %% 10000 == 1) cat("Procesadas:", fin, "de", n_total, "\n")
}

df_enriquecido <- df %>%
  select(-any_of(c("distrito", "barrio", "ciudad_region"))) %>%
  left_join(coords, by = c("latitude", "longitude"))

write.csv(df_enriquecido, "Files/dataset_integrado_londres.csv", row.names = FALSE)
cat("¡Completado! Sin distrito:", sum(is.na(df_enriquecido$distrito)), "de", nrow(df_enriquecido), "\n")
