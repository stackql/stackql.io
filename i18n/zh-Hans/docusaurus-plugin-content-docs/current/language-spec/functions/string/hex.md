---
title: HEX
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - 云资源清单
description: "StackQL 中的 HEX 函数：以大写十六进制形式表示值的字节。"
image: "/img/stackql-featured-image.png"
---
以大写十六进制字符串形式返回值的字节。数字会先转换为文本形式，因此 `HEX(255)` 编码的是字符 `255`，而不是整数。

另请参阅：  
[[` SELECT `]](/language-spec/select) [[` PRINTF `]](/language-spec/functions/string/printf) [[ MD5 ]](/language-spec/functions/hash/md5)

* * * 

## 语法 {#syntax}

```sql
SELECT HEX(value) FROM <multipartIdentifier>;
```

## 参数 {#arguments}

__*value*__  
字符串、数字或 BLOB。

## 返回值 {#return-values}
返回一个字符串。`HEX(NULL)` 返回空字符串。

* * *

## 示例 {#examples}

### 将值编码为十六进制 {#encode-values-as-hexadecimal}

以下查询对一个字符串和一个数字进行编码：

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

有关更多信息，请参阅 [https://www.sqlite.org/lang_corefunc.html#hex](https://www.sqlite.org/lang_corefunc.html#hex)。
