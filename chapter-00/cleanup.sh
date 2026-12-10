#!/bin/bash

set -e

echo "まえがき 〜サンプルプロダクトを Istio なしで使ってみよう〜 のクリーンアップを開始します"

echo "Minikube を削除します"
minikube delete --profile istio-demo

echo "ポートフォワーディングを停止します"
pkill -f "kubectl port-forward" || true

echo "Minikube クラスター外の DB を削除します"
docker compose -f databases/docker-compose.yaml down --volumes --remove-orphans

echo "まえがき 〜サンプルプロダクトを Istio なしで使ってみよう〜 のクリーンアップが完了しました！"
exit 0
