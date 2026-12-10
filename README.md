# istio-demo

## リポジトリについて

本リポジトリは、書籍『Istio 実践入門』で使用するサンプルプロダクトのインフラストラクチャ領域を管理しています。

サンプルプロダクトの構成や各マイクロサービスの役割、章ごとに使用する OSS については、『Istio 実践入門』のまえがきにある「サンプルプロダクトの紹介」をご覧ください。

## 章の構成

- [まえがき](./chapter-00/README.md)
- [2章](./chapter-02/README.md)
- [5章](./chapter-05/README.md)
- [6章](./chapter-06/README.md)
- [7章](./chapter-07/README.md)
- [8章](./chapter-08/README.md)
- [9章](./chapter-09/README.md)
- [10章](./chapter-10/README.md)
- [11章](./chapter-11/README.md)
- [付録](./chapter-extra/README.md)

## 始める

### 前提

1. 以下をインストールします。

- [mise](https://mise.jdx.dev/getting-started.html)
- [Docker Desktop](https://docs.docker.com/desktop/)

2. mise を使用して、そのほかに必要なツールをインストールします。

```bash:ターミナル
$ mise trust -a

$ mise install

$ mise exec -- helm plugin install https://github.com/databus23/helm-diff --version v3.15.7 --verify=false
```

### Kubernetes クラスターのセットアップ

1. Docker Desktop の[リソース](https://docs.docker.com/desktop/settings-and-maintenance/settings/#resources) で、以下を設定します。

- パフォーマンスを最適化するために、最新の Docker Desktop を使用します。
- ハードウェアリソースの割り当てで、CPU を `6` コア以上、メモリを `10`GB 以上（Minikube への割当量以上）にします。

2. Kubernetes クラスターを作り直してもコンテナイメージを取得し直さずに済むように、ホストにイメージのキャッシュを起動します。

```bash:ターミナル
cd registry-cache

docker compose up -d

cd ..
```

3. Minikube を使用して、Kubernetes クラスターを作成します。

```bash:ターミナル
# バージョン
KUBERNETES_VERSION=1.35.1

# コントロールプレーンを含む Node 数
NODE_COUNT=7

# 7 コア
CPU=7
# 10GiB
MEMORY=10240

minikube start \
  --profile istio-demo \
  --nodes ${NODE_COUNT} \
  --container-runtime containerd \
  --driver docker \
  --mount true \
  --mount-string "$(dirname $(pwd))/istio-demo:/data" \
  --kubernetes-version v${KUBERNETES_VERSION} \
  --cpus ${CPU} \
  --memory ${MEMORY}
```

4. kubectl のコンテキストが Minikube であることを確認します。

```bash:ターミナル
kubectl config use-context istio-demo

kubectl config current-context
istio-demo
```

5. Node がイメージのキャッシュからイメージを取得するように、各 Node にキャッシュの設定をコピーします。

```bash:ターミナル
docker cp registry-cache/certs.d/. istio-demo:/etc/containerd/certs.d

docker cp registry-cache/certs.d/. istio-demo-m02:/etc/containerd/certs.d

docker cp registry-cache/certs.d/. istio-demo-m03:/etc/containerd/certs.d

docker cp registry-cache/certs.d/. istio-demo-m04:/etc/containerd/certs.d

docker cp registry-cache/certs.d/. istio-demo-m05:/etc/containerd/certs.d

docker cp registry-cache/certs.d/. istio-demo-m06:/etc/containerd/certs.d

docker cp registry-cache/certs.d/. istio-demo-m07:/etc/containerd/certs.d
```

6. コントロールプレーン Node の CPU の重みを上げます。CPU の取り合いになっても、kube-apiserver や etcd が応答できるようにします。

```
docker update --cpu-shares 4096 istio-demo
```

7. ワーカーNode に Node グループを表すラベルを設定します。

```bash:ターミナル
# istio-demo-m02 (app Node 1)
kubectl label node istio-demo-m02 node.kubernetes.io/nodegroup=app --overwrite \
  && kubectl label node istio-demo-m02 node-role.kubernetes.io/worker=worker --overwrite

# istio-demo-m03 (app Node 2)
kubectl label node istio-demo-m03 node.kubernetes.io/nodegroup=app --overwrite \
  && kubectl label node istio-demo-m03 node-role.kubernetes.io/worker=worker --overwrite

# istio-demo-m04 (ingress Node)
kubectl label node istio-demo-m04 node.kubernetes.io/nodegroup=ingress --overwrite \
  && kubectl label node istio-demo-m04 node-role.kubernetes.io/worker=worker --overwrite

# istio-demo-m05 (egress Node)
kubectl label node istio-demo-m05 node.kubernetes.io/nodegroup=egress --overwrite \
  && kubectl label node istio-demo-m05 node-role.kubernetes.io/worker=worker --overwrite

# istio-demo-m06 (system Node 1)
kubectl label node istio-demo-m06 node.kubernetes.io/nodegroup=system --overwrite \
  && kubectl label node istio-demo-m06 node-role.kubernetes.io/worker=worker --overwrite

# istio-demo-m07 (system Node 2)
kubectl label node istio-demo-m07 node.kubernetes.io/nodegroup=system --overwrite \
  && kubectl label node istio-demo-m07 node-role.kubernetes.io/worker=worker --overwrite
```

8. Node を確認します。

```bash:ターミナル
kubectl get nodes -L node.kubernetes.io/nodegroup

istio-demo       Ready    control-plane   42h   v1.32.0
istio-demo-m02   Ready    worker          42h   v1.32.0
istio-demo-m03   Ready    worker          42h   v1.32.0
istio-demo-m04   Ready    worker          42h   v1.32.0
istio-demo-m05   Ready    worker          42h   v1.32.0
istio-demo-m06   Ready    worker          42h   v1.32.0
istio-demo-m07   Ready    worker          42h   v1.32.0
```

### 全体の掃除

すべての章が終わったら、Kubernetes クラスター、Minikube クラスター外の DB、イメージのキャッシュを削除します。

```bash:ターミナル
pkill -f "kubectl port-forward"

minikube delete --profile istio-demo

docker compose -f databases/docker-compose.yaml down --volumes --remove-orphans

cd registry-cache

docker compose down --volumes

cd ..
```
