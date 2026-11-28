---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - инвентаризация облачных ресурсов
description: "Функция GLOB в StackQL: сопоставление строки с шаблоном с подстановочными знаками в стиле Unix с учетом регистра."
image: "/img/stackql-featured-image.png"
---
Проверяет, соответствует ли строка шаблону с подстановочными знаками имен файлов Unix.  Сопоставление выполняется с учетом регистра: `*` соответствует любой последовательности символов, `?` - одному символу, а `[...]` - одному символу из набора.

См. также:  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## Синтаксис {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## Аргументы {#arguments}

__*pattern*__  
Шаблон с подстановочными знаками.

__*string*__  
Строка, проверяемая на соответствие шаблону.

> Операторную форму `string GLOB pattern` синтаксический анализатор StackQL не принимает; используйте форму функции.

## Возвращаемое значение {#return-values}
Возвращает истинное значение, если *string* соответствует *pattern*, и ложное значение в противном случае: `1` или `0` в запросе без отношения провайдера, `true` или `false` при вычислении по строкам провайдера.  Используйте функцию как условие, а не сравнивайте результат с числом.

* * *

## Примеры {#examples}

### Сопоставление с учетом регистра {#case-sensitive-matching}

Второй шаблон не совпадает, так как `GLOB` учитывает регистр:

```sql
SELECT GLOB('*.io', 'stackql.io') AS a, GLOB('*.IO', 'stackql.io') AS b;
```

```
|---|---|
| a | b |
|---|---|
| 1 | 0 |
|---|---|
```

### Фильтрация строк по шаблону имени {#filter-rows-by-a-name-pattern}

Следующий запрос возвращает репозитории организации GitHub, имена которых начинаются с `docusaurus-plugin-`:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

Подробнее см. [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)
