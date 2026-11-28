---
title: PRINTF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función PRINTF en StackQL: dar formato a valores en una cadena con una cadena de formato al estilo de printf de C."
image: "/img/stackql-featured-image.png"
---
Da formato a sus argumentos en una cadena según una cadena de formato al estilo de `printf` de C.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` CONCAT `]](/language-spec/functions/string/concat)

* * * 

## Sintaxis {#syntax}

```sql
SELECT PRINTF(format [, value ...]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*format*__  
Una cadena de formato.  Las conversiones incluyen `%d` (entero), `%f` (punto flotante, por ejemplo `%.2f`), `%s` (cadena), `%x` (hexadecimal), `%q` (cadena entrecomillada para SQL) y `%%` (un signo de porcentaje literal), con opciones de formato, ancho y precisión opcionales, como `%-30s` o `%08d`.

__*value*__  
Los valores que se sustituyen en las conversiones, en orden.

> StackQL solo acepta `PRINTF`; el analizador sintáctico de StackQL no acepta el alias `FORMAT` que SQLite también proporciona.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena.

* * *

## Ejemplos {#examples}

### Dar formato a números {#format-numbers}

La siguiente consulta redondea a dos decimales con un signo de porcentaje literal, rellena un entero con ceros y muestra un número en hexadecimal:

```sql
SELECT PRINTF('%.2f%%', 12.3456) AS pct, PRINTF('%08d', 42) AS padded, PRINTF('%x', 255) AS hex;
```

```
|-----|----------|--------|
| hex |  padded  |  pct   |
|-----|----------|--------|
| ff  | 00000042 | 12.35% |
|-----|----------|--------|
```

### Alinear columnas en un informe de texto {#align-columns-in-a-text-report}

La siguiente consulta rellena los nombres de los repositorios hasta un ancho fijo y alinea a la derecha su número de estrellas:

```sql
SELECT PRINTF('%-35s %5d stars', name, stargazers_count) AS line
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Para obtener más información, consulte [https://www.sqlite.org/printf.html](https://www.sqlite.org/printf.html)
