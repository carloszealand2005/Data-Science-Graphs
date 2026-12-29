### Explicación de la integración de datos.
En el [archivo de la integración de los datos](Integracion_Datasets_Transito_Clima.R) escrito en R se hará la unificación de ambas fuentes de datos

---
Para los accidentes de tránsito de usa [Files/londres_accidentes_5years.csv](Files/londres_accidentes_5years.csv), en el que principalmente se escogen los siguientes atributos:

| Variable | Descripción |
| :--- | :--- |
| `collision_index` | Identificador único del accidente |
| `collision_year` | Año en que ocurrió el accidente |
| `date` | Fecha del accidente |
| `time` | Hora del accidente |
| `latitude` | Latitud geográfica del punto del siniestro |
| `longitude` | Longitud geográfica del punto del siniestro |
| `collision_severity` | Gravedad del accidente (Mortal, Grave, Leve) |
| `number_of_vehicles` | Cantidad de vehículos involucrados |
| `number_of_casualties` | Cantidad de víctimas registradas |
| `speed_limit` | Límite de velocidad de la vía (mph) |
| `road_type` | Tipo de vía o carretera |
| `light_conditions` | Condiciones de iluminación al momento del choque |
| `weather_conditions` | Condiciones climáticas reportadas en el lugar |
| `road_surface_conditions` | Estado de la superficie de la calzada (seca, mojada, etc.) |
| `urban_or_rural_area` | Clasificación de la zona (urbana o rural) |


---


Se descartan los accidentes de trásntio que NO tienen la longitud, altitud, hora o fecha, ya que es la forma principal con la que se puede relacionar con la información meteorológica

```R

  # Limpieza: descartar nulos en geolocalización, fecha o registro de hora
  # Funciona como un filter, si una condición no se cumple, se descarta.
  accidentes_limpios <- subset(
    accidentes,
    !is.na(latitude) & !is.na(longitude) & !is.na(date) & !is.na(time) & time != ""
  )
  
```

Incluido también se hicieron pequeñas modificaciones, por ejemplo, en la gravedad del accidente se transformaron los datos en rangos del 1 al 3 en formato de texto, así como la zona rural y urbana.  


```R
# Enriquecimiento semántico y partición temporal en franjas horarias
  accidentes_limpios <- accidentes_limpios %>%
    mutate(
      severidad_desc = case_when(
        collision_severity == 1 ~ "Mortal",
        collision_severity == 2 ~ "Grave",
        collision_severity == 3 ~ "Leve",
        TRUE ~ "Desconocido"
      ),
      zona_desc = case_when(
        urban_or_rural_area == 1 ~ "Urbana",
        urban_or_rural_area == 2 ~ "Rural",
        TRUE ~ "Sin asignar"
      ),

```


Para asegurar una mayor consistencia de datos, los días se dividen en 4 franjas horarias, para evitar el siguiente escenario: 



> Si lluvió por la mañana a las 03:00H y el accidente ocurre a las 21:00H, el accidente constará en un dato de día lluvioso cuándo no fue así. 
>
> — Leonardo Mendieta

```R
      # Hora entera de 0 a 23
      # Consigue los dos primeros caracteres de la hora EJ: 23:56 -> 23
      # Y transforma ese 23 a entero.
      hora_entera = as.integer(substr(time, 1, 2)),
      
      # Partición en 4 franjas del día (6 horas cada una)
      franja_horaria = case_when(
        hora_entera >= 0 & hora_entera < 6  ~ "Madrugada",
        hora_entera >= 6 & hora_entera < 12 ~ "Mañana",
        hora_entera >= 12 & hora_entera < 18 ~ "Tarde",
        hora_entera >= 18 & hora_entera <= 23 ~ "Noche",
        TRUE ~ "No determinada"
      ),
```

---
<br>
Para la información meteorológica, se harán llamadas a la API desde R, en la que se recuperarán las siguientes variables:

<br>

| Variable | Descripción |
| :--- | :--- |
| `temperature_2m` | Temperatura del aire a 2 metros de altura (°C) |
| `precipitation` | Precipitación total horaria: lluvia, chubascos y nieve (mm) |
| `rain` | Lluvia líquida horaria registrada (mm) |
| `wind_speed_10m` | Velocidad del viento a 10 metros de altura (km/h) |

La petición devolverá los resultados que cumplan las siguientes condiciones para que coincidan con la información extraida de los accidentes de tránsito. Tener en cuenta que la latitud y longitud mostrada corresponden a la zona de la ciudad de Londres. 

```R
extraer_clima_horario_open_meteo <- function(
  latitud = 51.5074,
  longitud = -0.1278,
  fecha_inicio = "2021-01-01",
  fecha_fin = "2025-12-31",
) { # Realizar petición }
```

El resultado de esta petición devuelve 1 fila por cada hora del día, todos los 5 años del rango especificado (2021-2025), lo que corresponde a 43824 filas en total. 


Posteriormente para comprimir esta información, se sacará el promedio de cada una de las variables por cada franja horaria. Empezando por crear las variables de la franja horaria en la función 3: 

```R
 clima_horario <- clima_horario %>%
    mutate(
      franja_horaria = case_when(
        hora >= 0 & hora < 6  ~ "Madrugada",
        hora >= 6 & hora < 12 ~ "Mañana",
        hora >= 12 & hora < 18 ~ "Tarde",
        hora >= 18 & hora <= 23 ~ "Noche",
        TRUE ~ "No determinada"
      ),
      codigo_franja = case_when(
        franja_horaria == "Madrugada" ~ "MAD",
        franja_horaria == "Mañana"    ~ "MAN",
        franja_horaria == "Tarde"     ~ "TAR",
        franja_horaria == "Noche"     ~ "NOC",
        TRUE ~ "ND"
      )
    )
```

Una vez creada la información de las franjas horarias, cada franja tendrá sus registros correspondientes de la siguiente manera: 
* La temperatura será el promedio de las 6 horas de su franja
* Se sacará la temperatura máxima y mínima de esa franja
* Se sumará la precipitación en mm de las 6 horas
* Se sumará la cantidad de lluvia en las 6 horas
* Se obtendrá el viento máximo de esas 6 horas.

```R
 # Agregación estadística por intervalo de 6 horas
  clima_franjas <- clima_horario %>%
    group_by(date, franja_horaria, codigo_franja) %>%
    summarise(
      temp_promedio_c = round(mean(temperature_2m, na.rm = TRUE), 2),
      temp_max_c = round(max(temperature_2m, na.rm = TRUE), 2),
      temp_min_c = round(min(temperature_2m, na.rm = TRUE), 2),
      precipitacion_mm = round(sum(precipitation, na.rm = TRUE), 2),
      lluvia_mm = round(sum(rain, na.rm = TRUE), 2),
      viento_max_kmh = round(max(wind_speed_10m, na.rm = TRUE), 2),
      .groups = "drop"
    )
```

A lo anterior se le agregarán atributos para su posterior trabajo en los grafos.
En cuánto al ID, corresponderá con el prefijo CLIMA_LON, seguido de la fecha y el ID del código de la franja definido previamente. Por ejemplo, la madrugada del 3 de enero del 2023 tendrá: **CLIMA_LON_20230103_MAD**

Adicionalmente se agregará si la franja es lluviosa y si la cantidad de lluvia es considerable. 
```R
 mutate(
      # Identificador unívoco para el Grafo de Conocimiento (Entidad ClimaFranja)
      clima_franja_id = paste0("CLIMA_LON_", format(date, "%Y%m%d"), "_", codigo_franja),
      ciudad = "Londres",
      # Indicadores analíticos en la franja
      es_franja_lluviosa = ifelse(precipitacion_mm >= 0.5, TRUE, FALSE),
      lluvia_fuerte_franja = ifelse(precipitacion_mm >= 5.0, TRUE, FALSE)
    ) %>%
    select(-codigo_franja)
```

Ejemplo de registro del dataset transformado:

| `date` | `franja_horaria` | `temp_promedio_c` | `temp_max_c` | `temp_min_c` | `precipitacion_mm` | `lluvia_mm` | `viento_max_kmh` | `clima_franja_id` | `ciudad` | `es_franja_lluviosa` | `lluvia_fuerte_franja` |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- | :--- | :---: | :---: |
| `2021-01-01` | Madrugada | -1.33 | -0.2 | -2.4 | 0 | 0 | 6.9 | `CLIMA_LON_20210101_MAD` | Londres | `FALSE` | `FALSE` |
| `2021-01-01` | Noche | 3.85 | 4.1 | 3.4 | 0.4 | 0.4 | 10.2 | `CLIMA_LON_20210101_NOC` | Londres | `FALSE` | `FALSE` |



---

Para la integración de ambas fuentes de datos ya procesadas, se unirán usando el dato común la fecha y la franja horaria. 


Correspondiente a la función 4: 
```R
# Llave compuesta: date (Fecha) y franja_horaria (Madrugada, Mañana, Tarde, Noche)
  dataset_integrado <- base_accidentes %>%
    left_join(clima_franjas_df, by = c("date", "franja_horaria"))
```
La función 4 adicionalmente admite la condición para extraer todos los accidentes de tránsito del país para la unión de información, o solamente filtrar por los que sean de Londres

```R
  base_accidentes <- if (solo_londres) {
    accidentes_df %>% filter(en_londres == TRUE)
  } else {
    accidentes_df
  }
  
```

La función 5 tiene como objetivo agregar nuevos campos basados en la altitud y longitud, usando una API gratuita que nos permite obtener el distrito, barrio y ciudad_region del accidente.

API: **https://api.postcodes.io/postcodes**

El autor de la función 5 es @AntiGravity, no entiendo el flujo, pero como entrada necesita el dataframe consolidado y devuelve el nuevo dataset con las tres columnas mostradas a continuación: 

| `latitude` | `longitude` | `distrito` | `barrio` | `ciudad_region` |
| :---: | :---: | :--- | :--- | :--- |
| `51.51911` | `-0.09728` | City of London | Farringdon Within | London |
| `51.57187` | `0.13674` | Barking and Dagenham | Chadwell Heath | London |


<br>
Finalmente en la función 6 se hace la exportación de los archivos dónde se especifica la carpeta de salida. 

Se exportará:
 * Dataset de accidentes procesados (accidentes_inglaterra_limpio.csv)
 * Dataset de información meteorológica procesada por franjas (clima_londres_franjas_2021_2025.csv)
 * Dataset integrado de ambas fuentes incluida la ubicación usando la API de PostCodes. (dataset_integrado_londres.csv)

La ruta en este repositorio es en Files/ (una vez ejecutado el archivo .R)

Todo el flujo explicado se llamará en la función **ejecutar_pipeline_completo()**


Ejemplo de 2 filas del dataset unificado

| Variable | Valor fila 1 | Valor fila 2 |
| :--- | :--- | :--- |
| `collision_index` | 2024481507940 | 2025010590101 |
| `collision_year` | 2024 | 2025 |
| `date` | 2024-04-17 | 2025-08-02 |
| `time` | 12:45 | 23:53 |
| `latitude` | 51.51911 | 51.57187 |
| `longitude` | -0.09728 | 0.13674 |
| `collision_severity` | 3 | 3 |
| `number_of_vehicles` | 2 | 2 |
| `number_of_casualties` | 1 | 1 |
| `speed_limit` | 20 | 30 |
| `road_type` | 3 | 6 |
| `light_conditions` | 1 | 4 |
| `weather_conditions` | 1 | 1 |
| `road_surface_conditions` | 1 | 1 |
| `urban_or_rural_area` | 1 | 1 |
| `severidad_desc` | Leve | Leve |
| `zona_desc` | Urbana | Urbana |
| `hora_entera` | 12 | 23 |
| `franja_horaria` | Tarde | Noche |
| `en_londres` | TRUE | TRUE |
| `temp_promedio_c` | 10.67 | 17.43 |
| `temp_max_c` | 11.3 | 19.8 |
| `temp_min_c` | 10.1 | 15.1 |
| `precipitacion_mm` | 0.1 | 0 |
| `lluvia_mm` | 0.1 | 0 |
| `viento_max_kmh` | 21.9 | 10 |
| `clima_franja_id` | CLIMA_LON_20240417_TAR | CLIMA_LON_20250802_NOC |
| `ciudad` | Londres | Londres |
| `es_franja_lluviosa` | FALSE | FALSE |
| `lluvia_fuerte_franja` | FALSE | FALSE |
| `distrito` | City of London | Barking and Dagenham |
| `barrio` | Farringdon Within | Chadwell Heath |
| `ciudad_region` | London | London |

----


FLUJO RESUMIDO:

* Seleccionar solo una parte de las variables del dataset de tránsito, limpiar este dataset de tránsito haciendo transformaciones de datos como de números a texto leible y se agrega la franja horaria como columna adicional basada en la hora del accidente
* Hacer llamada a la API meteorológica que provee información por cada hora del día por cada día del año. Seleccionar solo las 4 columnas especificadas y con los filtros de la fecha y la ubicación de Londres. 
* Sacar la franja horaria de este nuevo dataset meteorológico, y agruparlos en orden: FECHA -> FRANJA HORARIA -> CODIGO DE FRANJA HORARIA.
* En esa agrupación de 6 filas cada una sacar el promedio de temperatura y demás atributos explicados
* Unir ambos datasets por la fecha y la franja horaria como llave compuesta por ambos. Se usa un LEFT JOIN y se traerá todos los accidentes y se une con el registro del clima en franjas horarias correspondiente
* Con este dataset unificado hacer llamadas para agregar las tres columnas nuevas de barrio distrito y ciudad_region usando la API explicada. Estas tres columnas serán basadas en la longitud y altitud.
* Exportar el dataset unificado. 