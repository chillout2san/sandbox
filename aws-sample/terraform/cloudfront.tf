# CloudFront マネージドキャッシュポリシー "CachingOptimized" の ID。
# data "aws_cloudfront_cache_policy" で名前から引くこともできるが、
# それだと plan 時に API を叩くので、ドキュメント記載の固定 ID を使う。
# https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/using-managed-cache-policies.html
locals {
  cache_policy_caching_optimized = "658327ea-f89d-4fab-a63d-7e88639e58f6"

  s3_origin_id = "s3-assets"
}

# Origin Access Control: CloudFront が S3 へのリクエストに SigV4 署名を付ける仕組み。
# 旧方式の OAI (Origin Access Identity) の後継。
resource "aws_cloudfront_origin_access_control" "assets" {
  name                              = "${var.project}-assets"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "main" {
  enabled         = true
  comment         = var.project
  is_ipv6_enabled = true
  # 北米・欧州・アジア（日本含む）のエッジを使う。PriceClass_100 だと日本のエッジが入らない
  price_class = "PriceClass_200"

  # --- origins ---------------------------------------------------------------
  origin {
    origin_id                = local.s3_origin_id
    domain_name              = aws_s3_bucket.assets.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.assets.id
  }

  # TODO: ALB を作ったら VPC origin (aws_cloudfront_vpc_origin) を追加し、
  #       /app/*, /api/* の ordered_cache_behavior をそちらに向ける。

  # --- behaviors -------------------------------------------------------------
  # /assets/* → S3
  ordered_cache_behavior {
    path_pattern           = "/assets/*"
    target_origin_id       = local.s3_origin_id
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = local.cache_policy_caching_optimized
  }

  # どの path_pattern にも当たらなかったときの behavior（必須）。
  # ALB ができるまでは S3 に向けておき、ALB 追加時に ALB 側へ付け替える。
  default_cache_behavior {
    target_origin_id       = local.s3_origin_id
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    cache_policy_id        = local.cache_policy_caching_optimized
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # 独自ドメイン (Route 53 + ACM) を入れるまでは *.cloudfront.net の証明書を使う
  viewer_certificate {
    cloudfront_default_certificate = true
  }

  # TODO: AWS WAF を作ったら web_acl_id を設定する（WAF は us-east-1 に作る必要がある）
}
