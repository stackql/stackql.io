---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función JSON_PRETTY en StackQL: dar formato a un valor JSON en varias líneas con sangría para facilitar su lectura."
image: "/img/stackql-featured-image.png"
---
Devuelve un valor JSON con formato en varias líneas y con sangría, para leer los campos anidados de los providers.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## Sintaxis {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*json_value*__  
Una cadena JSON.

__*indent*__  
Opcional.  La cadena que se usa para cada nivel de sangría.  Cuatro espacios si se omite.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena JSON.  Un argumento que no es JSON válido genera un error.

* * *

## Ejemplos {#examples}

### Aplicar una sangría de dos espacios {#indent-with-two-spaces}

El segundo argumento establece la sangría:

```sql
SELECT JSON_PRETTY('{"a":[1,2]}', '  ') AS v;
```

```
{
  "a": [
    1,
    2
  ]
}
```

### Leer un campo anidado de un provider {#read-a-nested-provider-field}

La siguiente consulta da formato al objeto `license` de un repositorio de una organización de GitHub:

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

Para obtener más información, consulte [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)
