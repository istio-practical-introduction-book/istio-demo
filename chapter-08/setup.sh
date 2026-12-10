#!/bin/bash

set -e

echo "8章のセットアップを開始します"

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
kubectl apply --server-side -f chapter-08/shared/namespace.yaml

# Istiod コントロールプレーンの作成
echo "Istiod コントロールプレーンを作成します"
helmfile -f chapter-08/istio/istio-base/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-08/istio/istio-istiod/helmfile.yaml apply --skip-diff-on-install

# Istio IngressGateway の作成
echo "Istio Ingress Gateway を作成します"
helmfile -f chapter-08/istio/istio-ingress/helmfile.yaml apply --skip-diff-on-install

# Istio EgressGateway の作成
echo "Istio Egress Gateway を作成します"
helmfile -f chapter-08/istio/istio-egress/helmfile.yaml apply --skip-diff-on-install

# Istio リソースの作成
echo "Istio リソースを作成します"
helmfile -f chapter-08/bookinfo-app/mysql-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-08/bookinfo-app/details-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-08/bookinfo-app/googleapis-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-08/bookinfo-app/productpage-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-08/bookinfo-app/ratings-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-08/bookinfo-app/reviews-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-08/bookinfo-app/shared-istio/helmfile.yaml apply --skip-diff-on-install

# Bookinfo アプリケーションの作成
echo "Bookinfo アプリケーションを作成します"
helmfile -f bookinfo-app/details-app/helmfile.yaml apply --skip-diff-on-install
helmfile -f bookinfo-app/productpage-app/helmfile.yaml apply --skip-diff-on-install
helmfile -f bookinfo-app/ratings-app/helmfile.yaml apply --skip-diff-on-install
helmfile -f bookinfo-app/reviews-app/helmfile.yaml apply --skip-diff-on-install

# Keycloak の作成
echo "Keycloak を作成します"
helmfile -f chapter-08/keycloak/helmfile.yaml apply --skip-diff-on-install

# Prometheus の作成
echo "Prometheus を作成します"
helmfile -f chapter-08/prometheus/helmfile.yaml apply --skip-diff-on-install

# metrics-server の作成
echo "metrics-server を作成します"
helmfile -f chapter-08/metrics-server/helmfile.yaml apply --skip-diff-on-install

# Grafana の作成
echo "Grafana を作成します"
helmfile -f chapter-08/grafana/grafana/helmfile.yaml apply --skip-diff-on-install

# Kiali の作成
echo "Kiali を作成します"
helmfile -f chapter-08/kiali/helmfile.yaml apply --skip-diff-on-install

# RustFS の作成
echo "RustFS を作成します"
helmfile -f chapter-08/rustfs/helmfile.yaml apply --skip-diff-on-install

# Grafana Loki の作成
echo "Grafana Loki を作成します"
helmfile -f chapter-08/grafana/grafana-loki/helmfile.yaml apply --skip-diff-on-install

# Grafana Alloy の作成
echo "Grafana Alloy を作成します"
helmfile -f chapter-08/grafana/grafana-alloy/helmfile.yaml apply --skip-diff-on-install

# Grafana Tempo の作成
echo "Grafana Tempo を作成します"
helmfile -f chapter-08/grafana/grafana-tempo/helmfile.yaml apply --skip-diff-on-install

# OpenTelemetry Collector の作成
echo "OpenTelemetry Collector を作成します"
helmfile -f chapter-08/opentelemetry-collector/helmfile.yaml apply --skip-diff-on-install

# Pod の起動の待機
echo "Pod の起動を待機します"
kubectl wait --for=condition=Ready pod -A -l '!job-name' --timeout=10m

echo "8章のセットアップが完了しました！"
exit 0
