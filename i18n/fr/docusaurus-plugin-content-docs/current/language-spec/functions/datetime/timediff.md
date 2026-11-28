---
title: TIMEDIFF
hide_title: false
hide_table_of_contents: false
keywords:
  - stackql
  - infrastructure-as-code
  - configuration-as-data
  - inventaire cloud
description: "Fonction TIMEDIFF dans StackQL : la différence entre deux valeurs temporelles sous forme de chaîne signée d'années, de mois, de jours et d'heure."
image: "/img/stackql-featured-image.png"
---
Renvoie la différence entre deux valeurs temporelles sous forme de chaîne de caractères de la forme `(+|-)YYYY-MM-DD HH:MM:SS.SSS`, soit la durée qu'il faut ajouter à la seconde valeur pour atteindre la première.

Voir aussi :  
[[` SELECT `]](/language-spec/select) [[` JULIANDAY `]](/language-spec/functions/datetime/julianday) [[` UNIXEPOCH `]](/language-spec/functions/datetime/unixepoch)

* * * 

## Syntaxe {#syntax}

```sql
SELECT TIMEDIFF(time_value1, time_value2) FROM <multipartIdentifier>;
```

## Arguments {#arguments}

__*time_value1*__  
La valeur temporelle la plus récente, dans n'importe quel format accepté par les fonctions de date et d'heure.

__*time_value2*__  
La valeur temporelle la plus ancienne.

## Valeur(s) renvoyée(s) {#return-values}
Renvoie une chaîne, négative lorsque *time_value1* est antérieure à *time_value2*.  Le résultat est `NULL` pour une valeur temporelle non valide.

* * *

## Exemples {#examples}

### Différences entre valeurs temporelles {#differences-between-time-values}

La partie mois dépend du calendrier, si bien que la différence inversée n'a pas la même amplitude :

```sql
SELECT TIMEDIFF('2024-03-01', '2024-01-15') AS a,
TIMEDIFF('2024-01-15', '2024-03-01') AS b,
TIMEDIFF('2024-01-01 12:00:00', '2024-01-01 09:30:15') AS c;
```

```
|--------------------------|--------------------------|--------------------------|
|            a             |            b             |            c             |
|--------------------------|--------------------------|--------------------------|
| +0000-01-15 00:00:00.000 | -0000-01-17 00:00:00.000 | +0000-00-00 02:29:45.000 |
|--------------------------|--------------------------|--------------------------|
```

### Âge d'une ressource {#age-of-a-resource}

La requête suivante montre combien de temps après sa création chaque dépôt d'une organisation GitHub a reçu son dernier push :

```sql
SELECT name, TIMEDIFF(pushed_at, created_at) AS active_for
FROM github.repos.repos
WHERE org = 'stackql-labs';
```

Pour plus d'informations, consultez [https://www.sqlite.org/lang_datefunc.html](https://www.sqlite.org/lang_datefunc.html)
