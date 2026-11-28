---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función JSON en StackQL: validar un valor JSON y devolverlo en forma canónica minificada, con admisión de entrada JSON5."
image: "/img/stackql-featured-image.png"
---
Comprueba que su argumento es JSON válido y lo devuelve en forma canónica y minificada.  Se admite entrada JSON5, como claves sin comillas, que se convierte a JSON estándar.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## Sintaxis {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*json_value*__  
Una cadena JSON o JSON5.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena JSON.  Un argumento que no es JSON ni JSON5 válido genera un error; use [`JSON_VALID`](/language-spec/functions/json/json_valid) para comprobar antes un valor.

* * *

## Ejemplos {#examples}

### Minificar un valor JSON {#minify-a-json-value}

Se eliminan los espacios en blanco:

```sql
SELECT JSON(' { "a" : [1, 2] } ') AS v;
```

```
|-------------|
|      v      |
|-------------|
| {"a":[1,2]} |
|-------------|
```

### Convertir JSON5 a JSON {#convert-json5-to-json}

La clave sin comillas aparece entre comillas en el resultado:

```sql
SELECT JSON('{a:1}') AS v;
```

```
|---------|
|    v    |
|---------|
| {"a":1} |
|---------|
```

Para obtener más información, consulte [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini)
