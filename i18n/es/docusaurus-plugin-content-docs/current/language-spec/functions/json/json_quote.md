---
title: JSON_QUOTE
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función JSON_QUOTE en StackQL: convertir un valor SQL en su representación JSON, entrecomillando y escapando las cadenas."
image: "/img/stackql-featured-image.png"
---
Convierte un valor SQL en su representación JSON: una cadena se encierra entre comillas dobles con los caracteres especiales escapados, un número se devuelve como número JSON y `NULL` como el `null` de JSON.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` QUOTE `]](/language-spec/functions/string/quote) [[` JSON_OBJECT `]](/language-spec/functions/json/json_object)

* * * 

## Sintaxis {#syntax}

```sql
SELECT JSON_QUOTE(value) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
Una cadena, un número o `NULL`.

## Valor(es) devuelto(s) {#return-values}
Devuelve un valor JSON como cadena.

* * *

## Ejemplos {#examples}

### Entrecomillar valores como JSON {#quote-values-as-json}

Las comillas dobles incluidas en la cadena se escapan:

```sql
SELECT JSON_QUOTE('say "hi"') AS a, JSON_QUOTE(3.5) AS b, JSON_QUOTE(NULL) AS c;
```

```
|--------------|-----|------|
|      a       |  b  |  c   |
|--------------|-----|------|
| "say \"hi\"" | 3.5 | null |
|--------------|-----|------|
```

Para obtener más información, consulte [https://www.sqlite.org/json1.html#jquote](https://www.sqlite.org/json1.html#jquote)
