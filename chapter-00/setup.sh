#!/bin/bash

set -e

echo "まえがき 〜サンプルプロダクトを Istio なしで使ってみよう〜 のセットアップを開始します"

# ほかのクラスターを操作しないように、kubectl のコンテキストが Minikube であることを確認する
if [ "$(kubectl config current-context)" != "istio-demo" ]; then
  echo "kubectl のコンテキストが istio-demo ではないため、終了します"
  exit 1
fi

# MySQL コンテナの作成
echo "MySQL コンテナを作成します"
docker compose -f databases/docker-compose.yaml up -d

# Namespace の作成
echo "Namespace を作成します"
kubectl apply --server-side -f chapter-00/shared/namespace.yaml

# Bookinfo アプリケーションの作成
echo "Bookinfo アプリケーションを作成します"
helmfile -f bookinfo-app/details-app/helmfile.yaml apply --skip-diff-on-install
helmfile -f bookinfo-app/productpage-app/helmfile.yaml apply --skip-diff-on-install --set env.loggedIn=true
helmfile -f bookinfo-app/ratings-app/helmfile.yaml apply --skip-diff-on-install
helmfile -f bookinfo-app/reviews-app/helmfile.yaml apply --skip-diff-on-install

# Gateway API のカスタムリソース定義の作成
echo "Gateway API の CRD を作成します"
CRD_VERSION=1.5.1
kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v${CRD_VERSION}/standard-install.yaml

# Nginx Gateway Controller の作成
echo "Nginx Gateway Controller を作成します"
kubectl apply --server-side -f https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v2.6.3/deploy/crds.yaml
helmfile -f chapter-00/nginx/helmfile.yaml apply --skip-diff-on-install

# HTTPRoute の作成
echo "HTTPRoute を作成します"
helmfile -f chapter-00/bookinfo-app/productpage-nginx/helmfile.yaml apply --skip-diff-on-install

# Pod の起動の待機
echo "Pod の起動を待機します"
kubectl wait --for=condition=Ready pod -A -l '!job-name' --timeout=10m

echo "まえがき 〜サンプルプロダクトを Istio なしで使ってみよう〜 のセットアップが完了しました！"
exit 0
