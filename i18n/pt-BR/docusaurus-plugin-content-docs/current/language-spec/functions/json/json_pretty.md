---
title: JSON_PRETTY
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventário de nuvem
description: "Função JSON_PRETTY no StackQL: formatar um valor JSON em várias linhas com recuo, para leitura."
image: "/img/stackql-featured-image.png"
---
Retorna um valor JSON formatado em várias linhas com recuo, para a leitura de campos aninhados dos providers.

Veja também:  
[[` SELECT `]](/language-spec/select) [[` JSON `]](/language-spec/functions/json/json-fn) [[` JSON_EXTRACT `]](/language-spec/functions/json/json_extract)

* * * 

## Sintaxe {#syntax}

```sql
SELECT JSON_PRETTY(json_value [, indent]) FROM <multipartIdentifier>;
```

## Argumentos {#arguments}

__*json_value*__  
Uma string JSON.

__*indent*__  
Opcional.  A string usada em cada nível de recuo.  Quatro espaços quando omitido.

## Valor(es) retornado(s) {#return-values}
Retorna uma string JSON.  Um argumento que não seja JSON válido gera um erro.

* * *

## Exemplos {#examples}

### Recuar com dois espaços {#indent-with-two-spaces}

O segundo argumento define o recuo:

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

### Ler um campo aninhado de um provider {#read-a-nested-provider-field}

A consulta a seguir formata o objeto `license` de um repositório de uma organização do GitHub:

```sql
SELECT name, JSON_PRETTY(license) AS license
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND license IS NOT NULL
LIMIT 1;
```

Para obter mais informações, consulte [https://www.sqlite.org/json1.html#jpretty](https://www.sqlite.org/json1.html#jpretty)
