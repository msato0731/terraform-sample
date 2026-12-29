# GitHub Actions の terraform plan 用に Google Cloud の権限を絞る

GitHub Actions から Workload Identity 連携で認証して `terraform plan` を実行する検証コードです。
Plan 用サービスアカウントには、対象リソースの閲覧ロールと、自システムの state の読み取りだけを付けます。

ブログ記事: [Google Cloud の terraform plan 用の権限を絞ってみた（GitHub Actions + Workload Identity 連携）](https://dev.classmethod.jp/articles/gcp-terraform-plan-least-privilege-github-actions/)

| ディレクトリ | 内容 |
| --- | --- |
| [platform](./platform/) | state バケット、Workload Identity プールとプロバイダ、Plan 用サービスアカウントと権限 |
| [system-a](./system-a/) | plan の対象にする Pub/Sub のトピックとサブスクリプション |
| [system-b](./system-b/) | 他システムの state を読めないことの確認用（state だけを用意） |

ワークフローは [.github/workflows/gcp-plan-least-privilege.yml](../.github/workflows/gcp-plan-least-privilege.yml) です。
自分のリポジトリで試す場合は、リポジトリのルートに次のものを置きます。

- `gcp-plan-least-privilege/`
- `.github/workflows/gcp-plan-least-privilege.yml`
- `.github/workflows/actions.lock`

## 前提条件

作業端末に次のものが必要です。

- terraform（1.17.3 で検証）
- gcloud
- gh

そのほか、次の準備が必要です。

- Google Cloud のプロジェクトを3つ用意する（seed、WIF、system-a）
- google プロバイダと GCS backend 用に、`gcloud auth application-default login` で Application Default Credentials を取得する

## 実行方法

### platform を作成する

platform に移動し、`terraform.tfvars` を作って値を書き換えます。
platform の state は手元に置きます。

```bash
cd platform
cp terraform.tfvars.example terraform.tfvars
```

github_repository には、次のコマンドの出力から先頭の `repo:` を除いた値を指定します。

```bash
gh api repos/<OWNER>/<REPO>/actions/oidc/customization/sub --jq .sub_claim_prefix
```

github_repository_owner_id は、次のコマンドで確認します。

```bash
gh api repos/<OWNER>/<REPO> --jq .owner.id
```

```bash
terraform init
terraform apply
```

### system-a と system-b の state を作成する

system-a と system-b は、手元で init と apply を実行します。
`<STATE_BUCKET>` は、platform の output の `state_bucket_name` です。

```bash
cd ../system-a
cp terraform.tfvars.example terraform.tfvars
# terraform.tfvars の project_id を書き換える
terraform init -backend-config="bucket=<STATE_BUCKET>"
terraform apply

cd ../system-b
terraform init -backend-config="bucket=<STATE_BUCKET>"
terraform apply
```

### GitHub を設定する

リポジトリに Environment `system-a-plan` を作り、次の Secrets を登録します。

| Secret | 値 |
| --- | --- |
| GCP_WORKLOAD_IDENTITY_PROVIDER | platform の output の `workload_identity_provider` |
| GCP_PLAN_SERVICE_ACCOUNT | platform の output の `plan_service_account_email` |
| TFSTATE_BUCKET | platform の output の `state_bucket_name` |
| SYSTEM_A_PROJECT_ID | system-a のプロジェクト ID |

### PR を出して plan する

`system-a/` を変更する PR を出すと、ワークフローで `terraform plan` が実行されます。
例えば、`system-a/main.tf` のトピックにラベルを追加します。

権限の付与直後は反映に数分かかり、ワークフローの `terraform init` が 403 になることがあります。
その場合は、時間をおいてワークフローを再実行してください。

## 削除

system-a と system-b を先に削除します。

```bash
cd ../system-a
terraform destroy

cd ../system-b
terraform destroy
```

state バケットは versioning が有効で、`force_destroy` を付けていません。
中のオブジェクトを旧バージョンも含めて削除してから、platform を削除します。

```bash
gcloud storage rm --all-versions "gs://<STATE_BUCKET>/**"

cd ../platform
terraform destroy
```

Workload Identity プールは、30 日間は論理削除の状態で残ります。同じプール ID は再利用できません。
