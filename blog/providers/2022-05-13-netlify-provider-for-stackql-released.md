---
slug: netlify-provider-for-stackql-released
title: Netlify Provider for StackQL Released
authors:	
  - jeffreyaven
image: "/img/blog/stackql-provider-for-netlify-released.png"
description: The StackQL provider for Netlify has been released, you can use this to query sites, builds and more in Netlify.
keywords: [netlify, stackql, stackql provider registry, multicloud, asset management, cloud security]
tags: [netlify, stackql, stackql provider registry, multicloud, asset management, cloud security]
---

Excited to announce the release of the __Netlify provider for StackQL__.  

> StackQL allows you to query and interact with your cloud and SaaS assets using a simple SQL framework

The netlify provider can be used to query, provision, de-provision or update __sites__, __builds__, __deploys__, __functions__, __identities__, __domain_names__ and more.  

<!-- truncate -->

Here are the steps to get started with the Netlify provider:  

### Setup

1. Create a personal access token for Netlify (if you don't have one already), go to 
[https://app.netlify.com/user/applications/personal](https://app.netlify.com/user/applications/personal).

2. Export the token as `NETLIFY_API_TOKEN`. The provider reads it from this variable by default, so no `--auth` argument is needed:  

```bash
export NETLIFY_API_TOKEN=your_personal_access_token
stackql shell
```

### Install the `netlify` provider

3. Pull the Netlify provider (you only need to do this the first time you use the provider or when you are updating), the following command can be run from the StackQL interactive shell (`stackql shell`) or using `stackql exec`:  

```
registry pull netlify;
```

### Show available services in `netlify`

4. (Optional) Show the available services in the Netlify provider:  

```
stackql >> show services in netlify;

|----------------------------|---------------|-------------------|
|             id             |     name      |       title       |
|----------------------------|---------------|-------------------|
| accounts:v26.12.00507      | accounts      | accounts API      |
|----------------------------|---------------|-------------------|
| builds:v26.12.00507        | builds        | builds API        |
|----------------------------|---------------|-------------------|
| deploys:v26.12.00507       | deploys       | deploys API       |
|----------------------------|---------------|-------------------|
| ...                        | ...           | ...               |
|----------------------------|---------------|-------------------|
```

### Explore resources in `netlify`

5. (Optional) Explore resources in a service in the Netlify provider:  

```
stackql >> show resources in netlify.deploys;

|--------------|------------------------------|
|     name     |              id              |
|--------------|------------------------------|
| deploy_files | netlify.deploys.deploy_files |
|--------------|------------------------------|
| deploy_keys  | netlify.deploys.deploy_keys  |
|--------------|------------------------------|
| deploys      | netlify.deploys.deploys      |
|--------------|------------------------------|
```

6. (Optional) List the available fields (or properties) of a resource:  

```
stackql >> describe netlify.deploys.deploys;

|----------------------------|--------|
|            name            |  type  |
|----------------------------|--------|
| id                         | string |
|----------------------------|--------|
| name                       | string |
|----------------------------|--------|
| admin_url                  | string |
|----------------------------|--------|
| branch                     | string |
|----------------------------|--------|
| commit_ref                 | string |
|----------------------------|--------|
| ...                        | ...    |
|----------------------------|--------|
```

7. (Optional) Show the available methods in a resource (the stuff you can do with a resource), with the SQL verb each one is mapped to:  

```
stackql >> show methods in netlify.deploys.deploys;

|---------------------------|--------------------|---------|
|        MethodName         |   RequiredParams   | SQLVerb |
|---------------------------|--------------------|---------|
| get                       | deploy_id, site_id | SELECT  |
|---------------------------|--------------------|---------|
| list                      | site_id            | SELECT  |
|---------------------------|--------------------|---------|
| create                    | site_id            | INSERT  |
|---------------------------|--------------------|---------|
| delete                    | deploy_id, site_id | DELETE  |
|---------------------------|--------------------|---------|
| update                    | deploy_id, site_id | REPLACE |
|---------------------------|--------------------|---------|
| cancel                    | deploy_id          | EXEC    |
|---------------------------|--------------------|---------|
| lock                      | deploy_id          | EXEC    |
|---------------------------|--------------------|---------|
| rollback                  | site_id            | EXEC    |
|---------------------------|--------------------|---------|
| ...                       | ...                | ...     |
|---------------------------|--------------------|---------|
```


::: tip
Methods mapped to `SELECT` are used by `SELECT` statements; StackQL picks the method from the parameters you supply in the `WHERE` clause, for example:  

```sql
SELECT id, name FROM netlify.deploys.deploys
WHERE site_id = 'ad26d902-9cb1-43be-90d9-284e8c7ac687';
```

this query uses the `list` method, while adding `AND deploy_id = '...'` uses `get`
:::

### Run some queries!

8. Run some queries...  

```
stackql >> SELECT created_at, name, state, branch FROM netlify.deploys.deploys
>> WHERE site_id = 'ad26d902-9cb1-43be-90d9-284e8c7ac687'
>> ORDER BY created_at DESC LIMIT 2;

|--------------------------|------------|-------|-------------------------|
|        created_at        |    name    | state |         branch          |
|--------------------------|------------|-------|-------------------------|
| 2022-05-04T22:46:43.015Z | stackql-io | ready | main                    |
|--------------------------|------------|-------|-------------------------|
| 2022-05-04T22:39:34.958Z | stackql-io | ready | feature/content-updates |
|--------------------------|------------|-------|-------------------------|
```

You can also use StackQL to provision resources in Netlify: methods mapped to `INSERT` are used by `INSERT` statements, methods mapped to `DELETE` by `DELETE` statements, and methods mapped to `REPLACE` (Netlify's `PUT` updates) by `REPLACE` statements. Actions such as `cancel`, `lock` and `rollback` are run with `EXEC`, for example `EXEC netlify.deploys.deploys.lock @deploy_id = '...';`.  

more providers coming soon, if there is anything you are interested in specifically, get in contact and let us know.  

Welcome your feedback by getting in touch or raising issues at [__stackql/stackql-provider-registry__](https://github.com/stackql/stackql-provider-registry), give us some ⭐️ love while you are there!
