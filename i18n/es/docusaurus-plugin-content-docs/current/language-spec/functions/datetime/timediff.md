---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función TIMEDIFF en StackQL: la diferencia entre dos valores de tiempo como una cadena con signo de años, meses, días y hora."
image: "/img/stackql-featured-image.png"
---
Devuelve la diferencia entre dos valores de tiempo como una cadena con el formato `(+|-)YYYY-MM-DD HH:MM:SS.SSS`, la cantidad de tiempo que se debe sumar al segundo valor para llegar al primero.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## Sintaxis {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*time_value1*__  
El valor de tiempo posterior, en cualquier formato que admitan las funciones de fecha y hora.

__*time_value2*__  
El valor de tiempo anterior.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena, negativa cuando *time_value1* es anterior a *time_value2*.  El resultado es `NULL` para un valor de tiempo no válido.

* * *

## Ejemplos {#examples}

### Diferencias entre valores de tiempo {#differences-between-time-values}

La parte de los meses depende del calendario, por lo que la diferencia invertida no tiene la misma magnitud:

```sql
SELECT TIMEDIFF('2024-03-01', '2024-01-15') AS a,
TIMEDIFF('2024-01-15', '2024-03-01') AS b,
TIMEDIFF('2024-01-01 12:00:00', '2024-01-01 09:30:15') AS c;
```

```
|--------------------------|--------------------------|--------------------------|
|            a             |            b             |            c             |
|--------------------------|--------------------------|--------------------------|
| +0000-01-15 00:00:00.000 | -0000-01-17 00:00:00.000 | +0000-00-00 02:29:45.000 |
|--------------------------|--------------------------|--------------------------|
```

### Antigüedad de un recurso {#age-of-a-resource}

La siguiente consulta muestra cuánto tiempo después de su creación recibió cada repositorio de una organización de GitHub su último push:

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obtener más información, consulte [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
