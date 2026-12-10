# まえがき 〜サンプルプロダクトを Istio なしで使ってみよう〜

## セットアップ

### 一括でセットアップ

通常は、リポジトリのルートで次のコマンドを実行してください。

```bash:ターミナル
./chapter-00/setup.sh
```

### 個別にセットアップ

1. MySQL コンテナを作成します。

```bash:ターミナル
docker compose -f databases/docker-compose.yaml up -d
```

2. Namespace を作成します。

```bash:ターミナル
kubectl apply --server-side -f chapter-00/shared/namespace.yaml
```

3. Bookinfo アプリケーションを作成します。

```bash:ターミナル
helmfile -f bookinfo-app/details-app/helmfile.yaml apply

helmfile -f bookinfo-app/productpage-app/helmfile.yaml apply --set env.loggedIn=true

helmfile -f bookinfo-app/ratings-app/helmfile.yaml apply

helmfile -f bookinfo-app/reviews-app/helmfile.yaml apply
```

4. Gateway API のカスタムリソース定義を作成します。

```bash:ターミナル
CRD_VERSION=1.5.1

kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v${CRD_VERSION}/standard-install.yaml
```

5. Nginx Gateway Controller を作成します。

```bash:ターミナル
kubectl apply --server-side -f https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v2.6.3/deploy/crds.yaml

helmfile -f chapter-00/nginx/helmfile.yaml apply
```

6. HTTPRoute を作成します。

```bash:ターミナル
helmfile -f chapter-00/bookinfo-app/productpage-nginx/helmfile.yaml apply
```

7. Pod の起動を待ちます。

```bash:ターミナル
kubectl wait --for=condition=Ready pod -A -l '!job-name' --timeout=10m
```

8. `http://localhost:9080/productpage?u=normal` から、Bookinfo アプリケーションに接続します。

```bash:ターミナル
kubectl port-forward svc/nginx-gateway-nginx -n nginx-gateway 9080:9080
```

## 掃除

1. Minikube を削除します。

```bash:ターミナル
minikube delete --profile istio-demo
```

2. `kubectl port-forward` コマンドのプロセスを明示的に終了します。

```bash:ターミナル
pkill -f "kubectl port-forward"
```

3. docker コンテナを削除します。

```bash:ターミナル
docker compose -f databases/docker-compose.yaml down --volumes --remove-orphans
```

4. ほかの章を実践する前に、[Kubernetesクラスターのセットアップ手順](../README.md) をあらためて実施します。
