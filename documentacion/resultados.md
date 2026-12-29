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

Para responder a esta consulta necesitamos 