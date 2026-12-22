---
slug: kubernetes-provider-for-stackql-released
title: Kubernetes Provider for StackQL Released
hide_table_of_contents: false
authors:	
  - jeffreyaven
image: "/img/blog/stackql-provider-for-k8s-released.png"
description: The StackQL provider for Kubernetes has been released, you can use this to query node, namespaces, pods, services and more in a k8s cluster.
keywords: [kubernetes, k8s, cloud native, stackql, stackql provider registry, multicloud, asset management, cloud security]
tags: [kubernetes, k8s, cloud native, stackql, stackql provider registry, multicloud, asset management, cloud security]
---

Excited to announce the release of the __Kubernetes provider for StackQL__.  

> StackQL allows you to query and interact with your cloud and SaaS assets using a simple SQL framework

The `k8s` provider can be used to query and interact with [__events__](https://k8s-provider.stackql.io/services/core/events/), [__namespaces__](https://k8s-provider.stackql.io/services/core/namespaces/), [__nodes__](https://k8s-provider.stackql.io/services/core/nodes/), [__persistent volumes__](https://k8s-provider.stackql.io/services/core/persistent_volumes/), [__pvcs__](https://k8s-provider.stackql.io/services/core/persistent_volume_claims/), [__pods__](https://k8s-provider.stackql.io/services/core/pods/), [__services__](https://k8s-provider.stackql.io/services/core/services/), [__service accounts__](https://k8s-provider.stackql.io/services/core/service_accounts/) and more.  

<!-- truncate -->

Complete provider documentation for all of the Kubernetes resources, properties and methods is available [here](https://k8s-provider.stackql.io/).

Here are the steps to get started with the Kubernetes provider:  

## Setup

The API server endpoint is supplied with two parameters in the `WHERE` clause of each query, `protocol` (`http` or `https`, default `https`) and `cluster_addr` (the host and port of the API server). Both can be defaulted from the `KUBE_PROTOCOL` and `KUBE_HOST` environment variables instead.

### Using a proxy

This is the recommended approach: [`kubectl proxy`](https://kubernetes.io/docs/tasks/extend-kubernetes/http-proxy-access-api/) authenticates to the cluster with your `.kube/config` (including the EKS, GKE and AKS credential plugins), and StackQL connects to the proxy with no credentials of its own.

1. Start the proxy:  

```bash
kubectl proxy --port=8001
```

2. In another terminal, open an interactive shell (the provider's default authentication is `null_auth`, so no `--auth` argument is needed):  

```bash
stackql shell
```

3. Pull the latest `k8s` provider for StackQL:

```
REGISTRY PULL k8s;
```

4. Query away, adding the following expressions to the `WHERE` clauses in your `k8s` queries:
-  `protocol = 'http'`
-  `cluster_addr = 'localhost:8001'` **(or whatever port your proxy is listening on)**

Each row has the top-level fields of the Kubernetes object (`metadata`, `spec`, `status`), with nested values addressed using `json_extract`:

```sql
SELECT json_extract(metadata, '$.name') AS name,
       json_extract(metadata, '$.namespace') AS namespace,
       json_extract(metadata, '$.uid') AS uid,
       json_extract(metadata, '$.creationTimestamp') AS created
FROM k8s.core.pods
WHERE protocol = 'http'
AND cluster_addr = 'localhost:8001'
AND namespace = 'default'
ORDER BY name ASC LIMIT 3;
```

`k8s.core.pods` lists the pods in one namespace; `k8s.core.pods_all_namespaces` lists them across the cluster.

### Direct cluster access

1. Create an access token for a service account in your cluster:  

```bash
export KUBE_TOKEN=$(kubectl create token my-service-account)
```

2. Write the cluster's certificate authority bundle to a file (for MacOS or Linux):  

```bash
kubectl config view --raw --minify -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' | base64 --decode > k8s_cert_bundle.pem
```

:::note

Alternatively, you could add the `--tls.allowInsecure=true` argument to the `stackql` command, it is not recommended however. 

:::

3. Supply the token as the provider authentication for StackQL:  

```bash
AUTH='{ "k8s": { "type": "bearer", "credentialsenvvar": "KUBE_TOKEN" } }'
stackql shell --auth="${AUTH}" --tls.CABundle k8s_cert_bundle.pem
```

4. Pull the latest `k8s` provider for StackQL:

```
REGISTRY PULL k8s;
```

5. Run some queries, providing the `cluster_addr` as a `WHERE` clause parameter. `cluster_addr` must currently be a hostname without dots, so map the API server's address to an alias in your hosts file (`k8s-api` below) rather than using an IP address or a fully qualified domain name:  

```sql
SELECT json_extract(metadata, '$.name') AS name,
       json_extract(metadata, '$.namespace') AS namespace,
       json_extract(metadata, '$.uid') AS uid,
       json_extract(metadata, '$.creationTimestamp') AS created
FROM k8s.core.service_accounts
WHERE cluster_addr = 'k8s-api:443'
AND namespace = 'kube-system'
ORDER BY name ASC;
```


Welcome your feedback by getting in touch or raising issues at [__stackql/stackql-provider-registry__](https://github.com/stackql/stackql-provider-registry), give us some ⭐️ love while you are there!  