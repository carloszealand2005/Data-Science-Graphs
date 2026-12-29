
# Proyecto de grafos 


### Itinerario II - Interoperabilidad y Explotación de Datos en Ecosistemas Heterogéneos

### Por: @carloszealand2005, @leonardo

---

### Overview

El presente proyecto tiene como objetivo trabajar con datos de diferentes fuentes para unificarlos en una sola fuente en formato de grafos. Para trabajar con este tipo de información se utilizan objetos en formato RDF (Resource Description Framework). Nos permiten conectar información que puede ser desplegada posteriormente en una herramienta como GraphDB para su visualización. 

---

### Fuentes de información

Para lograr lo que se propuso como objetivo, vamos a enfocarnos en los accidentes víales/de tránsito que ocurren especificamente en el Reino Unido, con un alcance de la ciudad de Londres en la versión (1.0), junto con las condiciones climáticas de ese día específico. Para mejorar la precisión, cada día tendrá 4 franjas horarias con su respectiva información meteorológica

_Fuentes de datos:_

* UK car crashes: https://www.gov.uk/government/statistical-data-sets/road-safety-open-data

* UK weather: https://open-meteo.com/en/docs/historical-weather-api (Contiene información por cada hora del día)


---
### Setup

Para inicializar el proyecto, se necesita: 

* **[R](https://www.r-project.org/)** — lenguaje y entorno para ejecución de scripts `.R` (de forma opcional se puede usar [RStudio](https://posit.co/download/rstudio-desktop/) como IDE).
* **[Python](https://www.python.org/downloads/)** — necesario para ejecutar el conversor `csv_a_rdf.py`.
* **[GraphDB](https://www.ontotext.com/products/graphdb/)** — para importar y consultar los archivos `.ttl`.

Con el archivo disponible en `Files/londres_accidentes_5years.csv`, ejecutar el script de integración que fue escrito en R de datasets con el comando:

```bash
Rscript Integracion_Datasets_Transito_Clima.R
```
Adicionalmente, se puede abrir el archivo en RStudio y ejecutar todo el script.

Una vez ejecutado, esto generará tres archivos en la carpeta `Files/`:

 * Dataset de accidentes procesados (accidentes_inglaterra_limpio.csv)
 * Dataset de información meteorológica procesada por franjas (clima_londres_franjas_2021_2025.csv)
 * **Dataset integrado de ambas fuentes incluida la ubicación usando la API de PostCodes. (dataset_integrado_londres.csv)**

Este último archivo es el que usaremos para generar los triples. Para ello, ejecutar el script de conversión del archivo .csv a triples en formato .ttl:

```bash
python csv_a_rdf.py
```

Este script leerá `Files/dataset_integrado_londres.csv` y generará el archivo de salida con los triples RDF en **`Files/datos.ttl`**, el cual junto con `Files/ontologia.ttl` estará listo para importarse en GraphDB.


Una vez cargado los dos archivos, ejecutamos [GraphDB](https://graphdb.ontotext.com) y en un repositorio nuevo cargamos ambos archivos en la sección >Import > Upload RDF files.

NOTA: Primero cargar el archivo ontologia.ttl y posteriormente el archivo datos.ttl


![](./images/upload_graphdb.png)


---
### Resultados

Una vez se haya hecho la importación en GraphDB, se cuenta con 124539 accidentes de tránsito, en 7243 registros de observaciones meteorológicas. Debido a que cada observación meteorológica está dividida en franjas de 6 horas en todos los días disponibles, muchos accidentes comparten esta misma franja. 

Consulta de resultados en SPARQL:

```R 
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>

SELECT ?clase (COUNT(DISTINCT ?nodo) AS ?total)
WHERE {
    VALUES ?clase {
        ex:AccidenteTransito
        ex:UbicacionGeo
        ex:FranjaHoraria
        ex:EntornoVial
        ex:ObservacionMeteorologica
    }
    OPTIONAL { ?nodo a ?clase . }
}
GROUP BY ?clase
ORDER BY DESC(?total)
```


| Clase | Cantidad |
| :--- | ---: |
| `ex:AccidenteTransito` | `"124539"^^xsd:integer` |
| `ex:UbicacionGeo` | `"124539"^^xsd:integer` |
| `ex:EntornoVial` | `"124539"^^xsd:integer` |
| `ex:FranjaHoraria` | `"7243"^^xsd:integer` |
| `ex:ObservacionMeteorologica` | `"7243"^^xsd:integer` | 


---

Información recopilada del curso por @carloszealand2005


*https://colossal-parent-f2f.notion.site/RDF-Resource-Description-Framework-400788962cf58082bed2ffddf23703c8?source=copy_link*



