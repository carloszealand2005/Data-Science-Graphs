## Resultados de este proyecto
Los dos archivos (ontologia.ttl y datos.ttl) fueron insertados en un repositorio en GraphDB. 



---
## Respuestas a las preguntas de competencia 

El objetivo principal de este proyecto fue responder a las preguntas que se plantearon inicialmente. Una vez la información está insertada en los grafos, aquí se plantearán las preguntas con el código de la consulta correspondiente. El código está escrito en SPARQL.


### 1. ¿Cuál fue la temperatura promedio en Londres en 2021-2025? (Clima)

Para responder esta pregunta, se necesitan obtener todos los nodos de observación meteorológica y obtener la temperatura registrada de cada uno. Después sacar el promedio de ese valor de temperatura

```SPARQL
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

SELECT (ROUND(AVG(?temp) * 100) / 100 AS ?temperatura_promedio_celsius)
WHERE {
    ?obs a ex:ObservacionMeteorologica .
    ?obs ex:temperaturaMedia ?temp .
}
```

Resultado:
> "11.76"^^xsd:decimal


### 2. ¿Cuál fue el nivel de lluvia promedio en Londres en 2021-2025? (Clima)

Al igual que con la temperatura, seleccionamos toda la precipitación de los nodos de observación meteorológica y sacamos el promedio. 
```SPARQL
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

SELECT (ROUND(AVG(?precipitacion) * 100) / 100 AS ?lluvia_promedio_mm)
WHERE {
    ?obs a ex:ObservacionMeteorologica .
    ?obs ex:precipitacionTotal ?precipitacion .
}
```

Resultado:
> "0.51"^^xsd:decimal


### 3. ¿Cuál fue el número total de accidentes de tránsito en Londres en 2021-2025? (Tránsito)

Seleccionamos todos los nodos que sean de accidentes y hacemos un conteo

```SPARQL 
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

SELECT (COUNT(?accidente) as ?totalAccidentes)
WHERE {
    ?accidente a ex:AccidenteTransito .
}
```
Resultado:
> "124539"^^xsd:integer


### 4. ¿Cuál fue el número de accidentes de tránsito en Londres por cada mes en 2025?

Para esta consulta seleccionamos los nodos de accidente de tránsito dentro del WHERE, posteriormente seleccionamos la fecha de cada uno.

Usamos filter para filtrar los nodos en los que la fecha solamente sea 2025, y creamos una variable temporal llamada ?mes usando BIND. 

Agrupamos los nodos por ?mes y a los resultados también se los ordenará por ?mes, y la operación de unión se encuentra en el SELECT, donde todos los nodos que compartan el mismo mes harán la operación de conteo **COUNT(?accidente)**, es decir, el total de accidentes. 


```SPARQL
PREFIX schema: <http://schema.org/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

SELECT ?mes (COUNT(?accidente) AS ?totalAccidentes)
WHERE {
    ?accidente a ex:AccidenteTransito .
    ?accidente schema:startDate ?fecha .
    FILTER(YEAR(?fecha) = 2025)
    BIND(MONTH(?fecha) AS ?mes)
}
GROUP BY ?mes
ORDER BY ?mes
```

Resultado

| Mes | Total Accidentes |
| :--- | ---: |
| 1 | 1817 |
| 2 | 1615 |
| 3 | 1949 |
| 4 | 1974 |
| 5 | 2068 |
| 6 | 2139 |
| 7 | 2108 |
| 8 | 1903 |
| 9 | 2011 |
| 10 | 1998 |
| 11 | 2020 |
| 12 | 1847 |


### 5. ¿Cuál fue la temperatura promedio en Londres por cada mes en 2025? 

Obtenemos todos los nodos de las observaciones meteorológicas, y también guardamos las fechas y la temperatura de cada observación. 

Filtramos por el año 2025, y guardamos la variable mes de manera temporal, para luego agrupar por esta variable los nodos usando GROUP BY. 

Finalmente como función de agregación, sacamos el promedio de la temperatura de los nodos que tengan el mismo mes, y usamos ROUND con * 100 / 100 para obtener dos decimales. 

```SPARQL
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

SELECT ?mes (ROUND(AVG(?temperatura) * 100) / 100 AS ?temperaturaPromedio)
WHERE {
    ?observacion a ex:ObservacionMeteorologica .
    ?observacion sosa:resultTime ?fecha .
    ?observacion ex:temperaturaMedia  ?temperatura .
 
    FILTER(YEAR(?fecha) = 2025)
    BIND(MONTH(?fecha) AS ?mes)

}
GROUP BY ?mes
ORDER BY ?mes
```

Resultado

| Mes | Temperatura Promedio (°C) |
| :--- | ---: |
| 1 | 4.11 |
| 2 | 5.5 |
| 3 | 8.27 |
| 4 | 12.37 |
| 5 | 15.18 |
| 6 | 19.42 |
| 7 | 20.39 |
| 8 | 19.16 |
| 9 | 15.14 |
| 10 | 12.43 |
| 11 | 9.43 |
| 12 | 7.79 |


### 6. ¿Cuál mes tuvo la mayor cantidad de lluvia en Londres en 2025?  

Para esta consulta obtenemos todas las observaciones meteorológicas, la fecha de cada una y la precipitación en mm de la lluvia. Filtramos solo el 2025 y agrupamos por mes.

Posteriormente la operación de agregación es sumar la precipitación en mm de cada uno de los registros de cada mes. Al final se los ordena de mayor a menos y se limita a solamente un resultado, para así obtener el que tiene mayor lluvia en el 2025. 

```SPARQL
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>
# ¿Cuál mes tuvo la mayor cantidad de lluvia en el 2025? 
SELECT ?mes (SUM(?precipitacion) AS ?lluviaTotal)
WHERE {
    ?observacion a ex:ObservacionMeteorologica .
    ?observacion sosa:resultTime ?fecha .
    ?observacion ex:precipitacionTotal ?precipitacion .
 
    FILTER(YEAR(?fecha) = 2025)
    BIND(MONTH(?fecha) AS ?mes)

}
GROUP BY ?mes
ORDER BY DESC(?lluviaTotal)
LIMIT 1

```

Resultado
> MES: 1  lluviaTotal: "83.8"^^xsd:decimal


### 7. ¿Cuál franja horaria tuvo la mayor cantidad de accidentes de tránsito? 

Para esta consulta seleccionamos los nodos de los accidentes y la franja horaria a la que pertenece cada uno con el predicado time:inside. Obtenemos el nombre de la franja con schema:name. 

Agrupamos todos los accidentes por el nombre de la franja que tienen. 
La operación de agregación es contar los accidentes de cada franja y guardarlo en ?totalAccidentes, dónde finalmente se lo usará para ordenar de mayor a menos por el total en el resultado.

NOTA: Debido a que solo son 4 franjas horarias, la consula no incluye un LIMIT para ver solo la que tiene la mayor cantidad. De esta manera se ven las 4 franjas y es más útil :D 

```SPARQL
PREFIX schema: <http://schema.org/>
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>
PREFIX time: <http://www.w3.org/2006/time#>
# ¿Cuál franja horaria tuvo la mayor cantidad de accidentes de tránsito? 
SELECT ?nombreFranja (COUNT(?accidente) AS ?totalAccidentes)
WHERE {
    ?accidente a ex:AccidenteTransito .
    ?accidente time:inside ?franjaHoraria .
    ?franjaHoraria schema:name ?nombreFranja .
}
GROUP BY ?nombreFranja
ORDER BY DESC(?totalAccidentes)
LIMIT 4
```

Resultado

| Franja Horaria | Total Accidentes |
| :--- | ---: |
| Tarde | 50475 |
| Noche | 35079 |
| Mañana | 30529 |
| Madrugada | 8456 |

---



### 8. ¿Cuál fue la temperatura promedio del mes en el que hubo más accidentes de tránsito en el 2025?

Cómo se vió en la consulta 4 dónde se ve el número de accidentes de tránsito por mes del 2025, el mes de Junio (6) es el que tiene más eventos. Usando esa información, consultamos la temperatura promedio de aquel mes. 

Obtenemos todas las observaciones meteorológicas, con su fecha y la temperatura. Filtramos por los que tengan fecha 2025 y el mes de Junio. Seleccionamos el promedio de la temperatura de esos registros. 

```SPARQL
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# Temperatura promedio del mes que tuvo más accidentes en el 2025 

SELECT (ROUND(AVG(?temperatura) * 100) / 100 AS ?temperaturaPromedio)
WHERE {
    ?observacion a ex:ObservacionMeteorologica .
    ?observacion sosa:resultTime ?fecha .
    ?observacion ex:temperaturaMedia  ?temperatura .
    FILTER(YEAR(?fecha) = 2025)
    FILTER(MONTH(?fecha) = 6)
}

```

Resultado
> 19.42 GRADOS CELSIUS.


### 9. ¿Cuál fue el nivel de lluvia promedio del mes en el que hubo más accidentes de tránsito?

Para responder a esta consulta necesitamos dividir el problema en dos partes. Primero necesitamos saber el mes en el que hubo más accidentes de tránsito. Esto lo interpretamos como el mes de todos los 5 años sumando todos los accidentes. 

Se empieza seleccionando todos los accidentes, con todas sus fechas. Sacamos el mes de cada nodo en una variable temporal llamada ?mesAccidente con la ayuda de la sentencia BIND. 

Ahora, agrupamos a todos los elementos por la variable ?mesAccidente, y aplicamos la operación de agregación COUNT, que cuenta cuántos nodos hay agrupados por cada mes. Finalmente los ordenamos de mayor a menos y limitamos a 1 para ver el mes con más accidentes


```SPARQL
PREFIX schema: <http://schema.org/>
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# Total accidentes por meses

SELECT ?mesAccidente (COUNT(?accidente) as ?totalAccidentes)
WHERE {
   ?accidente a ex:AccidenteTransito .
   ?accidente schema:startDate ?fechaAccidente . 
   BIND(MONTH(?fechaAccidente) AS ?mesAccidente) .
}
GROUP BY ?mesAccidente
ORDER BY DESC(?totalAccidentes)
LIMIT 1;
```

El resultado es: 
> "6"^^xsd:integer   ->     "11769"^^xsd:integer

Sabiendo que Junio es el mes con mayor número de accidentes, procedemos a sacar el nivel de lluvia promedio de Junio. 


```SPARQL
PREFIX schema: <http://schema.org/>
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# Total precipitación en todos los Junio

SELECT ?mes (AVG(?precipitacion) as ?totalPrecipitacion)
WHERE {
    ?observacion a ex:ObservacionMeteorologica .
    ?observacion ex:precipitacionTotal ?precipitacion . 
    ?observacion sosa:resultTime ?fecha . 
    
    BIND(MONTH(?fecha) AS ?mes)
    FILTER(?mes = 6)
}
GROUP BY ?mes

```

RESULTADO:

> "6"^^xsd:integer   -->   "0.44"^^xsd:decimal




### 10. ¿Cuál fue el nivel de lluvia promedio del mes en el que hubo menos accidentes de tránsito? 

Podemos usar la misma lógica de la pregunta anterior y simplemente ahora ordenar de menos a mayor, limitando el resultado solo al que tenga el menor número de accidentes

```SPARQL
PREFIX schema: <http://schema.org/>
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# Total accidentes por meses

SELECT ?mesAccidente (COUNT(?accidente) as ?totalAccidentes)
WHERE {
   ?accidente a ex:AccidenteTransito .
   ?accidente schema:startDate ?fechaAccidente . 
   BIND(MONTH(?fechaAccidente) AS ?mesAccidente) .
}
GROUP BY ?mesAccidente
ORDER BY ASC(?totalAccidentes)
LIMIT 1
```

Resultado: 
> "2"^^xsd:integer  -->  "8423"^^xsd:integer

Usamos la consulta de la pregunta anterior, cambiando el filtro del mes de junio por el mes de febrero

```SPARQL
PREFIX schema: <http://schema.org/>
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# Total precipitación en todos los Febrero

SELECT ?mes (AVG(?precipitacion) as ?totalPrecipitacion)
WHERE {
    ?observacion a ex:ObservacionMeteorologica .
    ?observacion ex:precipitacionTotal ?precipitacion . 
    ?observacion sosa:resultTime ?fecha . 
    
    BIND(MONTH(?fecha) AS ?mes)
    FILTER(?mes = 2)
}
GROUP BY ?mes
```

Resultado: 
> "2"^^xsd:integer  ->  "0.48"^^xsd:decimal


Se observa que el nivel de precipitación es de hecho 4mm mayor en el mes de Febrero que en junio

### 11. ¿Cuál fue la temperatura promedio durante los días en que ocurrieron accidentes de tránsito graves en Londres durante 2025?


Seleccionamos los accidentes, los que sean severidad grave y con su fecha. Filtramos por el 2025 y conseguimos la temperatura de cada uno de estos. 

Seleccionamos el promedio de la temperatura de estos nodos, aplicando el redondeo de dos decimales. 


```SPARQL
PREFIX schema: <http://schema.org/>
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# Temperatura promedio durante los accidentes graves en el 2025
SELECT (ROUND(AVG(?temperatura) * 100) / 100 AS ?temperaturaPromedio)
WHERE {
    ?accidente a ex:AccidenteTransito .
    ?accidente ex:nivelSeveridad "Grave" .
    ?accidente schema:startDate ?fecha .
    FILTER(YEAR(?fecha) = 2025)
    
    ?accidente sosa:associatedWith ?observacion .
    ?observacion ex:temperaturaMedia ?temperatura .
}
```

Resultado: 
> "13.74"^^xsd:decimal


### 12. ¿Cuántos accidentes de tránsito ocurrieron en Londres durante los días en los que la precipitación superó los 10 mm en 2025?

Para responder a esta pregunta, seleccionamos las observaciones meteorológicas cuya precipitación total sea mayor a 10 mm y que correspondan al año 2025. A partir de la fecha de esas observaciones, buscamos todos los accidentes de tránsito cuya `schema:startDate` coincida con esa misma fecha. Finalmente, contamos la cantidad de accidentes totales.

```SPARQL
PREFIX schema: <http://schema.org/>
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# Accidentes en días con precipitación > 10 mm en 2025
SELECT (COUNT(?accidente) AS ?totalAccidentes)
WHERE {
    ?observacion a ex:ObservacionMeteorologica .
    ?observacion ex:precipitacionTotal ?precipitacion .
    FILTER(?precipitacion > 10)
    ?observacion sosa:resultTime ?fechaObs .
    FILTER(YEAR(?fechaObs) = 2025)
    
    ?accidente a ex:AccidenteTransito .
    ?accidente schema:startDate ?fechaAcc .
    FILTER(?fechaAcc = ?fechaObs)
}
```

Resultado: 
> "342"^^xsd:integer

---


### Preguntas adicionales 
Adicionalente a las preguntas de competencia, hemos declarado 5 preguntas adicionales y ahora de que tenemos el grafo completado, podemos hacer preguntas que nos permiten explorar más la relación que existe entre ambas fuentes de datos. 

---

#### 1. ¿Cuál fue el promedio de accidentes cuando la franja horaria fue lluviosa (`es_franja_lluviosa = TRUE`)?

Para responder a esta pregunta, primero identificamos todas las observaciones meteorológicas marcadas como lluvia (`es_franja_lluviosa = TRUE`) y agrupamos los accidentes por cada una de esas franjas horarias. Luego, calculamos el promedio de accidentes por cada franja lluviosa.

```SPARQL
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX time: <http://www.w3.org/2006/time#>
PREFIX schema: <http://schema.org/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

SELECT (ROUND(AVG(?accidentesPorFranja) * 100) / 100 AS ?promedioAccidentesLluvioso)
WHERE {
    {
        SELECT ?franjaHoraria (COUNT(?accidente) AS ?accidentesPorFranja)
        WHERE {
            ?accidente a ex:AccidenteTransito .
            ?accidente time:inside ?franjaHoraria .
            ?observacion a ex:ObservacionMeteorologica .
            ?observacion ex:esFranjaLluviosa true .
            ?observacion time:inside ?franjaHoraria .
        }
        GROUP BY ?franjaHoraria
    }
}
```

Resultado: 

>  "18.53"^^xsd:decimal
---

#### 2. ¿Cuál fue el promedio de accidentes cuando la franja horaria NO fue lluviosa (`es_franja_lluviosa = FALSE`)?

Primero necesitamos saber cuántos accidentes en total tiene cada franja horaria del clima que está como FALSE en es_franja_lluviosa

Para esto seleccionamos todas las observaciones meteorológicas y solo las que tengan ese atributo de si hubo lluvia en FALSE. 

Posteriormente seleccionamos los accidentes de tránsito y los filtramos solo por los que estén asociados a esa franja que ya conseguimos anteriormente.

Agrupamos todos los resultados por la observación meteorológica que tengan en común, y hacemos un conteo de cuantos accidentes hay en esas franjas. 


```SPARQL
SELECT ?observacionMeteorologica (COUNT(?accidente) as ?totalAccidentes)  WHERE {
            ?observacionMeteorologica a ex:ObservacionMeteorologica .
            ?observacionMeteorologica ex:esFranjaLluviosa false .
    
            ?accidente a ex:AccidenteTransito .
            ?accidente sosa:associatedWith ?observacionMeteorologica 
        }

		GROUP BY ?observacionMeteorologica
```

Resultado (una parte)

| Observación Meteorológica | Total Accidentes |
| :--- | ---: |
| `ex:Clima_LON_20210101_MAD` | 10 |
| `ex:Clima_LON_20210101_MAN` | 3 |
| `ex:Clima_LON_20210101_TAR` | 10 |
| `ex:Clima_LON_20210101_NOC` | 7 |



Todo ese resultado, que tiene su franja y su total de accidentes, lo ponemos en una consulta más grande, donde simplemente sacaremos el promedio de ?totalAccidentes 

```SPARQL
SELECT (AVG(?totalAccidentes) as ?promedioAccidentes) WHERE

{  #CONSULTA INTERNA ... }

```


Código completo:

```SPARQL
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX time: <http://www.w3.org/2006/time#>
PREFIX schema: <http://schema.org/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# ¿Cuál fue el promedio de accidentes cuando la franja horaria NO fue lluviosa (`es_franja_lluviosa = FALSE`)?

SELECT (AVG(?totalAccidentes) as ?promedioAccidentes) WHERE{
    
SELECT ?observacionMeteorologica (COUNT(?accidente) as ?totalAccidentes)  WHERE {
            ?observacionMeteorologica a ex:ObservacionMeteorologica .
            ?observacionMeteorologica ex:esFranjaLluviosa false .
    
            ?accidente a ex:AccidenteTransito .
            ?accidente sosa:associatedWith ?observacionMeteorologica 
        }
		GROUP BY ?observacionMeteorologica
    
}
        

```
Resultado: 
> "16.88"^^xsd:decimal
---

#### 3. ¿En qué tipo de vía (`road_type`) ocurrieron más accidentes de tránsito graves?

Conseguimos todos los accidentes y solo los que tengan como nivel de severidad GRAVE, con su condición vial y la carretera a la que pertenencen. 

Agrupamos a los accidentes por el tipo de carretera, y la operación de agregación es sumar todos los accidentes que pertenezcan a esa carretera.

```SPARQL    
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX time: <http://www.w3.org/2006/time#>
PREFIX schema: <http://schema.org/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# ¿En qué tipo de vía (`road_type`) ocurrieron más accidentes de tránsito graves?
    
SELECT ?tipoCarretera (COUNT(?accidente) as ?totalAccidentes) WHERE {           
            ?accidente a ex:AccidenteTransito .
            ?accidente ex:nivelSeveridad "Grave" . 
            ?accidente ex:entornoRegistrado ?entornoVial .
        
            ?entornoVial ex:tipoCalzada ?tipoCarretera
        }

   GROUP BY ?tipoCarretera
   ORDER BY DESC(?totalAccidentes)
```

Resultado:

| Tipo de Vía (`road_type`) | Total Accidentes Graves |
| :--- | ---: |
| 6 | 13729 |
| 3 | 3780 |
| 2 | 1224 |
| 1 | 910 |
| 9 | 629 |
| 7 | 428 |




---

#### 4. ¿Cuál es la temperatura máxima registrada en una observación meteorológica asociada a un accidente grave?

Obtenemos los accidentes que sean graves, y conseguimos la observación meteorológica de cada uno junto con la temperatura. Obtenemos el valor máximo de todas las temperaturas que hemos obtenido 


```SPARQL
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX time: <http://www.w3.org/2006/time#>
PREFIX schema: <http://schema.org/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# ¿Cuál es la temperatura máxima registrada en una observación meteorológica asociada a un accidente grave?
SELECT (MAX(?temperaturaObservacion) as ?temperaturaObservacionMaxima) WHERE {           
            ?accidente a ex:AccidenteTransito .
            ?accidente ex:nivelSeveridad "Grave" . 
            ?accidente sosa:associatedWith ?observacion .
            ?observacion ex:temperaturaMedia ?temperaturaObservacion
        }

```

Resultado: 

> "36.65"^^xsd:decimal

---

#### 5. ¿Cuántos accidentes ocurrieron en cada distrito de Londres durante el año 2025? Ordenar de mayor a menor.

Para esta consulta obtenemos los accidentes con su fecha. Filtramos por solo el año 2025. Luego obtenemos la ubicacion de cada accidente con su distrito. 

Agrupamos los resultados por distrito, y en la operación de agregación hacemos un COUNT de accidentes. Finalmente los ordenamos de mayor a menor. 


```SPARQL
PREFIX sosa: <http://www.w3.org/ns/sosa/>
PREFIX time: <http://www.w3.org/2006/time#>
PREFIX schema: <http://schema.org/>
PREFIX ex: <http://datos.utpl.edu.ec/ontologia/accidentes#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>

# ¿Cuántos accidentes ocurrieron en cada distrito de Londres durante el año 2025? Ordenar de mayor a menor.
SELECT ?distrito (COUNT(?accidente) as ?totalAccidentes) WHERE {           
            ?accidente a ex:AccidenteTransito .
            ?accidente schema:startDate ?fechaAccidente
            FILTER(YEAR(?fechaAccidente) = 2025)
    
            ?accidente schema:location ?ubicacion .
            ?ubicacion ex:distrito ?distrito .
        }
GROUP BY ?distrito
ORDER BY DESC(?totalAccidentes)
```

Resultado (primeros 10 de 56 distritos):

| Distrito | Total Accidentes |
| :--- | ---: |
| Westminster | 1150 |
| Southwark | 947 |
| Tower Hamlets | 938 |
| Croydon | 932 |
| Lambeth | 912 |
| Enfield | 839 |
| Wandsworth | 778 |
| Barnet | 763 |
| Newham | 761 |
| Ealing | 747 |

---



Estas fueron las preguntas de compotencia y las adicionales que hemos escogido. 

PENDIENTE: Sacar conclusiones 
