---
title: UNIXEPOCH
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función UNIXEPOCH en StackQL: convertir un valor de tiempo, con modificadores opcionales, en segundos desde 1970-01-01 00:00:00 UTC."
image: "/img/stackql-featured-image.png"
---
Devuelve un valor de tiempo como el número de segundos transcurridos desde 1970-01-01 00:00:00 UTC (una marca de tiempo Unix), después de aplicar los modificadores que haya.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` DATETIME `]](/language-spec/functions/datetime/datetime-fn) [[` TIMEDIFF `]](/language-spec/functions/datetime/timediff)

* * * 

## Sintaxis {#syntax}

```sql
SELECT UNIXEPOCH(time_value [, modifier ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*time_value*__  
Un valor de tiempo en cualquier formato que admitan las funciones de fecha y hora, como `2024-01-01 00:00:00`, una marca de tiempo ISO 8601 como `2024-01-01T00:00:00Z`, o `now`.

__*modifier*__  
[Modificadores de fecha](/language-spec/functions/datetime/date_modifiers) opcionales, como `+1 day` o `-365 days`.  El modificador `subsec` conserva las fracciones de segundo.

## Valor(es) devuelto(s) {#return-values}
Devuelve un entero, o un número de punto flotante con `subsec`.  El resultado es `NULL` para un valor de tiempo no válido.

* * *

## Ejemplos {#examples}

### Convertir valores de tiempo {#convert-time-values}

Los dos primeros valores son el mismo instante en dos formatos; el tercero suma un día:

```sql
SELECT UNIXEPOCH('2024-01-01 00:00:00') AS a,
UNIXEPOCH('2024-01-01T00:00:00Z') AS b,
UNIXEPOCH('2024-01-01', '+1 day') AS c;
```

```
|------------|------------|------------|
|     a      |     b      |     c      |
|------------|------------|------------|
| 1704067200 | 1704067200 | 1704153600 |
|------------|------------|------------|
```

### Filtrar filas por antigüedad {#filter-rows-by-age}

La siguiente consulta devuelve los repositorios de una organización de GitHub que recibieron un push en el último año:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND UNIXEPOCH(pushed_at) > UNIXEPOCH('now', '-365 days');
```

Para obtener más información, consulte [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
