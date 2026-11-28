---
title: GLOB
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - інвентаризація хмарних ресурсів
description: "Функція GLOB у StackQL: зіставлення рядка із шаблоном із символами узагальнення в стилі Unix з урахуванням регістру."
image: "/img/stackql-featured-image.png"
---
Перевіряє, чи відповідає рядок шаблону із символами узагальнення для імен файлів Unix.  Зіставлення виконується з урахуванням регістру: `*` відповідає будь-якій послідовності символів, `?` - одному символу, а `[...]` - одному символу з набору.

Див. також:  
[[` SELECT `]](/language-spec/select) [[` REGEXP_LIKE `]](/language-spec/functions/re/regexp_like) [[` INSTR `]](/language-spec/functions/string/instr)

* * * 

## Синтаксис {#syntax}

```sql
SELECT GLOB(pattern, string) FROM <multipartIdentifier>;
```

## Аргументи {#arguments}

__*pattern*__  
Шаблон із символами узагальнення.

__*string*__  
Рядок, який перевіряється на відповідність шаблону.

> Синтаксичний аналізатор StackQL не приймає операторну форму `string GLOB pattern`; використовуйте форму функції.

## Значення, що повертається {#return-values}
Повертає істинне значення, якщо *string* відповідає шаблону *pattern*, інакше - хибне значення: `1` або `0` у запиті без відношення провайдера, `true` або `false` під час обчислення для рядків провайдера.  Використовуйте функцію як умову, а не порівнюйте результат із числом.

* * *

## Приклади {#examples}

### Зіставлення з урахуванням регістру {#case-sensitive-matching}

Другий шаблон не дає збігу, оскільки `GLOB` враховує регістр:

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

### Фільтрування рядків за шаблоном імені {#filter-rows-by-a-name-pattern}

Наведений нижче запит повертає репозиторії в організації GitHub, імена яких починаються з `docusaurus-plugin-`:

```sql
SELECT name
FROM github.repos.repos
WHERE org = 'stackql-labs'
AND GLOB('docusaurus-plugin-*', name);
```

Докладніше див. [https://www.sqlite.org/lang_corefunc.html#glob](https://www.sqlite.org/lang_corefunc.html#glob)
