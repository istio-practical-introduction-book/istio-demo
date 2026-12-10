#!/bin/bash

set -e

echo "11章のセットアップを開始します"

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
kubectl apply -f chapter-11/shared/namespace.yaml

# Istiod コントロールプレーンの作成
echo "Istiod コントロールプレーンを作成します"
helmfile -f chapter-11/istio/istio-base/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-11/istio/istio-istiod/helmfile.yaml apply --skip-diff-on-install

# Istio CNI の作成
echo "Istio CNI を作成します"
helmfile -f chapter-11/istio/istio-cni/helmfile.yaml apply --skip-diff-on-install

# Istio Ztunnel の作成
echo "Istio ztunnel を作成します"
helmfile -f chapter-11/istio/istio-ztunnel/helmfile.yaml apply --skip-diff-on-install

# Gateway API のカスタムリソース定義と Istio Waypoint の作成
echo "Gateway API の CRD と Istio Waypoint を作成します"
CRD_VERSION=1.5.1
kubectl apply --server-side -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v${CRD_VERSION}/standard-install.yaml
helmfile -f chapter-11/istio/istio-waypoint-proxy/helmfile.yaml apply --skip-diff-on-install

# Istio IngressGateway の作成
echo "Istio Ingress Gateway を作成します"
helmfile -f chapter-11/istio/istio-ingress/helmfile.yaml apply --skip-diff-on-install

# Istio EgressGateway の作成
echo "Istio Egress Gateway を作成します"
helmfile -f chapter-11/istio/istio-egress/helmfile.yaml apply --skip-diff-on-install

# Istio リソースの作成
echo "Istio リソースを作成します"
helmfile -f chapter-11/bookinfo-app/mysql-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-11/bookinfo-app/details-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-11/bookinfo-app/googleapis-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-11/bookinfo-app/productpage-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-11/bookinfo-app/ratings-istio/helmfile.yaml apply --skip-diff-on-install
helmfile -f chapter-11/bookinfo-app/reviews-istio/helmfile.yaml apply --skip-diff-on-install

# Bookinfo アプリケーションの作成
echo "Bookinfo アプリケーションを作成します"
helmfile -f bookinfo-app/details-app/helmfile.yaml apply --skip-diff-on-install --set trafficManagement.enabled=true
helmfile -f bookinfo-app/productpage-app/helmfile.yaml apply --skip-diff-on-install --set env.loggedIn=true
helmfile -f bookinfo-app/ratings-app/helmfile.yaml apply --skip-diff-on-install
helmfile -f bookinfo-app/reviews-app/helmfile.yaml apply --skip-diff-on-install --set trafficManagement.enabled=true

# Prometheus の作成
echo "Prometheus を作成します"
helmfile -f chapter-11/prometheus/helmfile.yaml apply --skip-diff-on-install

# metrics-server の作成
echo "metrics-server を作成します"
helmfile -f chapter-11/metrics-server/helmfile.yaml apply --skip-diff-on-install

# Grafana の作成
echo "Grafana を作成します"
helmfile -f chapter-11/grafana/grafana/helmfile.yaml apply --skip-diff-on-install

# Kiali の作成
echo "Kiali を作成します"
helmfile -f chapter-11/kiali/helmfile.yaml apply --skip-diff-on-install

# Pod の起動の待機
echo "Pod の起動を待機します"
kubectl wait --for=condition=Ready pod -A -l '!job-name' --timeout=10m

echo "11章のセットアップが完了しました！"
exit 0
