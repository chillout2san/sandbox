# aws-sample

`architecture.svg` の構成を Terraform で書いていく題材。マネージドサービス毎に少しずつ足していく。

![architecture](./architecture.svg)

## 進捗

| サービス | 状態 | ファイル |
| --- | --- | --- |
| CloudFront | S3 origin (`/assets`) のみ | `terraform/cloudfront.tf` |
| S3 | CloudFront (OAC) 経由の読み取りのみ | `terraform/s3.tf` |
| ALB (VPC origin) | 未着手 | |
| AWS WAF | 未着手 | |
| Route 53 | 未着手 | |
| VPC / ECS / Aurora / DynamoDB | 未着手 | |

## 構成

`terraform/` を 1 つの root module とし、サービス毎にファイルを分ける。

- `versions.tf` / `providers.tf` / `variables.tf` / `outputs.tf`: 共通
- `cloudfront.tf`: distribution と OAC。`/assets/*` を S3 に向ける。ALB ができるまでは default behavior も S3
- `s3.tf`: assets バケット。public access は全部ブロックし、バケットポリシーでこの distribution からの `s3:GetObject` だけ許可する

## 確認方法

今のところ apply はせず、validate と plan までで確認している。

```bash
cd terraform
terraform init
terraform validate
```

AWS の認証情報が無い状態で plan だけ見たい場合は、認証チェックを飛ばす override ファイルを一時的に置く（`*_override.tf` は既存の provider 設定にマージされる）。

```bash
cat > dummy_override.tf <<'HCL'
provider "aws" {
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}
HCL
AWS_ACCESS_KEY_ID=dummy AWS_SECRET_ACCESS_KEY=dummy terraform plan
rm dummy_override.tf
```

data source で API を叩くもの（`data "aws_cloudfront_cache_policy"` など）を使うとこの方法では plan が通らないので、マネージドキャッシュポリシーは固定 ID で指定している。
