---
title: JSON
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 클라우드 인벤토리
description: "StackQL의 JSON 함수: JSON 값의 유효성을 검사하고 정규화된 축소 형식으로 반환하며, JSON5 입력도 허용합니다."
image: "/img/stackql-featured-image.png"
---
인수가 유효한 JSON인지 확인하고 정규화된 축소 형식으로 반환합니다. 따옴표 없는 키 같은 JSON5 입력도 허용되며 표준 JSON으로 변환됩니다.

참고 항목:  
[[` SELECT `]](/language-spec/select) [[` JSON_VALID `]](/language-spec/functions/json/json_valid) [[` JSON_PRETTY `]](/language-spec/functions/json/json_pretty)

* * * 

## 구문 {#syntax}

```sql
SELECT JSON(json_value) FROM <multipartIdentifier>;
```

## 인수 {#arguments}

__*json_value*__  
JSON 또는 JSON5 문자열입니다.

## 반환 값 {#return-values}
JSON 문자열을 반환합니다. 유효한 JSON 또는 JSON5가 아닌 인수는 오류를 발생시킵니다. 먼저 [`JSON_VALID`](/language-spec/functions/json/json_valid) 함수로 값을 검사하세요.

* * *

## 예제 {#examples}

### JSON 값 축소 {#minify-a-json-value}

공백 문자가 제거됩니다:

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

### JSON5를 JSON으로 변환 {#convert-json5-to-json}

따옴표 없는 키는 결과에서 따옴표로 묶입니다:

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

자세한 내용은 [https://www.sqlite.org/json1.html#jmini](https://www.sqlite.org/json1.html#jmini) 문서를 참조하세요.
