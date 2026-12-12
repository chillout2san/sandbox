output "cloudfront_domain_name" {
  description = "CloudFront distribution のドメイン名"
  value       = aws_cloudfront_distribution.main.domain_name
}

output "assets_bucket_name" {
  description = "/assets を置く S3 バケット名"
  value       = aws_s3_bucket.assets.bucket
}
