#!/bin/bash

set -e

echo "Starting setup for Preface..."

# ほかのクラスターを操作しないように、kubectl のコンテキストが Minikube であることを確認する
if [ "$(kubectl config current-context)" != "istio-demo" ]; then
  echo "kubectl context is not istio-demo. Exiting..."
  exit 1
fi

# MySQL コンテナの作成
echo "Deploying MySQL container..."
docker compose -f databases/docker-compose.yaml up -d

# Namespace の作成
echo "Deploying Namespace..."
kubectl apply --server-side -f chapter-00/shared/namespace.yaml

# Bookinfo アプリケーションの作成
echo "Deploying Bookinfo application..."
helmfile -f bookinfo-app/details/helmfile.yaml apply --skip-diff-on-install
helmfile -f bookinfo-app/productpage/helmfile.yaml apply --skip-diff-on-install --set env.loggedIn=true
helmfile -f bookinfo-app/ratings/helmfile.yaml apply --skip-diff-on-install
helmfile -f bookinfo-app/reviews/helmfile.yaml apply --skip-diff-on-install

# Gateway API のカスタムリソース定義の作成
echo "Deploying Gateway API CRDs..."
CRD_VERSION=1.5.1
kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v${CRD_VERSION}/standard-install.yaml

# Nginx Gateway Controller の作成
echo "Deploying Nginx Gateway Controller..."
kubectl apply --server-side -f https://raw.githubusercontent.com/nginx/nginx-gateway-fabric/v2.6.3/deploy/crds.yaml
helmfile -f chapter-00/nginx/helmfile.yaml apply --skip-diff-on-install

# HTTPRoute の作成
echo "Deploying HTTPRoute..."
helmfile -f chapter-00/bookinfo-app/productpage-nginx/helmfile.yaml apply --skip-diff-on-install

# Pod の起動の待機
echo "Waiting for Pods to be ready..."
kubectl wait --for=condition=Ready pod --all -A --timeout=10m

echo "Setup Preface completed successfully!"
exit 0