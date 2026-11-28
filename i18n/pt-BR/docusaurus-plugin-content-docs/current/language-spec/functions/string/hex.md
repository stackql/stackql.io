---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função HEX no StackQL: a representação hexadecimal, em maiúsculas, dos bytes de um valor."
image: "/img/stackql-featured-image.png"
---
Retorna os bytes de um valor como uma string hexadecimal em maiúsculas.  Um número é convertido primeiro em sua forma de texto, então `HEX(255)` codifica os caracteres `255`, e não o inteiro.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## Sintaxe {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*value*__  
Uma string, um número ou um BLOB.

## Valor(es) retornado(s) {#return-values}
Retorna uma string.  `HEX(NULL)` retorna uma string vazia.

* * *

## Exemplos {#examples}

### Codificar valores em hexadecimal {#encode-values-as-hexadecimal}

A consulta a seguir codifica uma string e um número:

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

Para obter mais informações, consulte [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)
