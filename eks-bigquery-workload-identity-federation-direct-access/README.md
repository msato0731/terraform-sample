# Amazon EKS の Pod から Workload Identity 連携で BigQuery に直接アクセスする

Amazon EKS の Kubernetes サービスアカウント（KSA）に、Workload Identity 連携で BigQuery のロールを直接付与する検証コードです。
Google Cloud のサービスアカウントは使いません。

ブログ記事: 公開後にリンクを追記します

| ディレクトリ | 内容 |
| --- | --- |
| [tf](./tf/) | VPC、EKS、Workload Identity プールとプロバイダ、BigQuery のデータセットとテーブル、ロール付与 |
| [k8s](./k8s/) | Namespace、KSA、Pod のマニフェスト |

## 前提条件

作業端末に次のものが必要です。

- terraform（1.17.3 で検証）
- aws CLI
- kubectl
- gcloud（bq を含む）

そのほか、次の準備が必要です。

- AWS の認証情報を、aws CLI と Terraform から使える状態にしておく
- google プロバイダ用に、`gcloud auth application-default login` で Application Default Credentials を取得する
- Google Cloud の API を有効にする

```bash
gcloud services enable iam.googleapis.com cloudresourcemanager.googleapis.com iamcredentials.googleapis.com sts.googleapis.com bigquery.googleapis.com --project=<WIF_PROJECT_ID>
```

BigQuery を別のプロジェクトに置く場合は、`bigquery.googleapis.com` をそのプロジェクトで有効にします。

## 実行方法

tf に移動し、`terraform.tfvars` を作って3つの値を書き換えます。
以降のコマンドは、すべて tf で実行します。

```bash
cd tf
cp terraform.tfvars.example terraform.tfvars
```

endpoint_public_access_cidrs は、EKS の API エンドポイント（public）にアクセスを許可する CIDR です。
作業端末の IP を `/32` で指定します。

EKS クラスタを含むため、apply には約12分かかります。

```bash
terraform init
terraform apply
```

apply 後、kubeconfig を設定してから Kubernetes のリソースを作ります。
ConfigMap には、Terraform が output する認証情報構成ファイルを入れます。
Pod の `audience` は、`k8s/pod-python.yaml` の `<K8S_TOKEN_AUDIENCE>` を、`terraform output -raw k8s_token_audience` の値に書き換えます。

```bash
aws eks update-kubeconfig --name wif-bq-eks --region ap-northeast-1

kubectl apply -f ../k8s/namespace.yaml -f ../k8s/serviceaccount.yaml

terraform output -raw credential_configuration_json > credential-configuration.json
kubectl create configmap wif-credential-configuration --from-file=credential-configuration.json -n bq-reader

kubectl apply -f ../k8s/pod-python.yaml
```

注意事項です。

- Pod の `serviceAccountToken` は作成後に変更できません。`audience` を書き換え忘れて Pod を作った場合は、Pod を削除して作り直してください
- 書き換えたマニフェストには Google Cloud のプロジェクト番号が入ります。リポジトリには入れないでください
- `credential-configuration.json`（tf に作られます）には Google Cloud のプロジェクト番号が入ります。リポジトリには入れないでください

テーブルにデータを入れる方法、Pod での確認コマンドと出力は、ブログ記事を参照してください。

## 削除

Kubernetes のリソースを先に削除してから、`terraform destroy` を実行します。
Namespace を削除すると、Pod、ConfigMap、KSA も消えます。

```bash
kubectl delete namespace bq-reader
terraform destroy
```

destroy 後も、次の2つは残ります。

- EKS モジュールが作った KMS キーは、削除保留中（PendingDeletion）になります
- Workload Identity プールは、30 日間 DELETED 状態で残ります。同じプール ID は再利用できません
