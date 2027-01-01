# /assets の配信元になる S3 バケット。
# 直接は公開せず、CloudFront (OAC) 経由でだけ読めるようにする。
resource "aws_s3_bucket" "assets" {
  # バケット名は全世界で一意なので、prefix + ランダムな suffix にする
  bucket_prefix = "${var.project}-assets-"
}

resource "aws_s3_bucket_public_access_block" "assets" {
  bucket = aws_s3_bucket.assets.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# CloudFront のサービスプリンシパルに GetObject を許可する。
# Condition の AWS:SourceArn で「この distribution からのリクエストだけ」に絞る。
data "aws_iam_policy_document" "assets" {
  statement {
    sid       = "AllowCloudFrontOAC"
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.assets.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.main.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "assets" {
  bucket = aws_s3_bucket.assets.id
  policy = data.aws_iam_policy_document.assets.json

  # public access block を先に入れておかないと、ポリシー適用と競合することがある
  depends_on = [aws_s3_bucket_public_access_block.assets]
}
