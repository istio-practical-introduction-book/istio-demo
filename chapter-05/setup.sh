#!/bin/bash

set -e

echo "Starting setup for Chapter 5..."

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
kubectl apply --server-side -f chapter-05/shared/namespace.yaml

# Istiod コントロールプレーンの作成
echo "Deploying Istiod control plane..."
helmfile -f chapter-05/istio/istio-base/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-05/istio/istio-istiod/helmfile.yaml apply --skip-diff-on-install

# Istio IngressGateway の作成
echo "Deploying Istio IngressGateway..."
helmfile -f chapter-05/istio/istio-ingress/helmfile.yaml apply --skip-diff-on-install

# Istio EgressGateway の作成
echo "Deploying Istio EgressGateway..."
helmfile -f chapter-05/istio/istio-egress/helmfile.yaml apply --skip-diff-on-install

# Istio リソースの作成
echo "Deploying Istio resources..."
helmfile -f chapter-05/bookinfo-app/mysql-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-05/bookinfo-app/details-istio/helmfile.only-v3.yaml apply --skip-diff-on-install
helmfile -f chapter-05/bookinfo-app/googleapis-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-05/bookinfo-app/productpage-istio/helmfile.only-v2.yaml apply --skip-diff-on-install
helmfile -f chapter-05/bookinfo-app/ratings-istio/helmfile.only-v3.yaml apply --skip-diff-on-install
helmfile -f chapter-05/bookinfo-app/reviews-istio/helmfile.only-v4.yaml apply --skip-diff-on-install

# Bookinfo アプリケーションの作成
echo "Deploying Bookinfo application..."
helmfile -f bookinfo-app/details/helmfile.yaml apply --skip-diff-on-install --set trafficManagement.enabled=true
helmfile -f bookinfo-app/productpage/helmfile.yaml apply --skip-diff-on-install --set env.loggedIn=true
helmfile -f bookinfo-app/ratings/helmfile.yaml apply --skip-diff-on-install
helmfile -f bookinfo-app/reviews/helmfile.yaml apply --skip-diff-on-install --set trafficManagement.enabled=true

# Prometheus の作成
echo "Deploying Prometheus..."
helmfile -f chapter-05/prometheus/helmfile.yaml apply --skip-diff-on-install

# metrics-server の作成
echo "Deploying metrics-server..."
helmfile -f chapter-05/metrics-server/helmfile.yaml apply --skip-diff-on-install

# Grafana の作成
echo "Deploying Grafana..."
helmfile -f chapter-05/grafana/grafana/helmfile.yaml apply --skip-diff-on-install

# Kiali の作成
echo "Deploying Kiali..."
helmfile -f chapter-05/kiali/helmfile.yaml apply --skip-diff-on-install

# Pod の起動の待機
echo "Waiting for Pods to be ready..."
kubectl wait --for=condition=Ready pod --all -A --timeout=10m

echo "Setup Chapter 5 completed successfully!"
exit 0
