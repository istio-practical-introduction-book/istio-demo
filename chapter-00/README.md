# 1章

## セットアップ

1. MySQL コンテナを作成する。

```bash:ターミナル
docker compose -f databases/docker-compose.yaml up -d
```

2. Namespace を作成する。

```bash:ターミナル
kubectl apply --server-side -f chapter-00/shared/namespace.yaml
```

3. Bookinfo アプリケーションを作成する。

```bash:ターミナル
helmfile -f bookinfo-app/details/helmfile.yaml apply

helmfile -f bookinfo-app/productpage/helmfile.yaml apply --set env.loggedIn=true

helmfile -f bookinfo-app/ratings/helmfile.yaml apply

helmfile -f bookinfo-app/reviews/helmfile.yaml apply
```

4. Gateway API のカスタムリソース定義を作成する。

```bash:ターミナル
CRD_VERSION=1.5.1

kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v${CRD_VERSION}/standard-install.yaml
```

5. Nginx Gateway Controller を作成する。

```bash:ターミナル
kubectl apply --server-side -f https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v2.6.3/deploy/crds.yaml

helmfile -f chapter-00/nginx/helmfile.yaml apply
```

6. HTTPRoute を作成する。

```bash:ターミナル
helmfile -f chapter-00/bookinfo-app/productpage-nginx/helmfile.yaml apply
```

7. Prometheus を作成する。

```bash:ターミナル
helmfile -f chapter-00/prometheus/helmfile.yaml apply
```

8. Prometheus のダッシュボードに接続する。ブラウザから、Prometheus (`http://localhost:20001`) に接続する。

```bash:ターミナル
kubectl port-forward svc/prometheus-server -n prometheus 9090:9090
```

9. `http://localhost:9080/productpage?u=normal` から、Bookinfo アプリケーションに接続する。

```bash:ターミナル
kubectl port-forward svc/nginx-gateway-nginx -n nginx-gateway 9080:9080
```

## 掃除

1. Minikube を削除する。

```bash:ターミナル
minikube delete --profile istio-demo
```

2. `kubectl port-forward` コマンドのプロセスを明示的に終了する。

```bash:ターミナル
pkill kubectl -9
```

3. ほかの章を実践する前に、[Kubernetesクラスターのセットアップ手順](../README.md) をあらためて実施する。
