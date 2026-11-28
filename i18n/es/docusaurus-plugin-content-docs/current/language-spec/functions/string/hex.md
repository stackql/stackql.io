---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventario de nube
description: "Función HEX en StackQL: la representación hexadecimal en mayúsculas de los bytes de un valor."
image: "/img/stackql-featured-image.png"
---
Devuelve los bytes de un valor como una cadena hexadecimal en mayúsculas.  Un número se convierte primero a su forma de texto, por lo que `HEX(255)` codifica los caracteres `255`, no el entero.

Consulte también:  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## Sintaxis {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
Una cadena, un número o un BLOB.

## Valor(es) devuelto(s) {#return-values}
Devuelve una cadena.  `HEX(NULL)` devuelve una cadena vacía.

* * *

## Ejemplos {#examples}

### Codificar valores en hexadecimal {#encode-values-as-hexadecimal}

La siguiente consulta codifica una cadena y un número:

```sql
SELECT HEX('stackql') AS h, HEX(255) AS n;
```

```
|----------------|--------|
|       h        |   n    |
|----------------|--------|
| 737461636B716C | 323535 |
|----------------|--------|
```

Para obtener más información, consulte [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)
