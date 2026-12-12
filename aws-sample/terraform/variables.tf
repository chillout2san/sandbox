variable "project" {
  description = "リソース名やタグに使うプロジェクト名"
  type        = string
  default     = "aws-sample"
}

variable "region" {
  description = "メインのリージョン"
  type        = string
  default     = "ap-northeast-1"
}
