#!/bin/bash

set -e

echo "ポートフォワーディングを停止します"
pkill -f "kubectl port-forward" || true

echo "Minikube を削除します"
minikube delete --profile istio-demo

echo "Minikube クラスター外の DB を削除します"
docker compose -f databases/docker-compose.yaml down --volumes --remove-orphans

echo "イメージのキャッシュを削除します"
cd registry-cache
docker compose down --volumes
cd ..

echo "全体のクリーンアップが完了しました！"
exit 0
