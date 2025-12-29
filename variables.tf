variable "region" {
  type    = string
  default = "ap-northeast-1"
}

# 既にS3に置いたスクリプトの「キー（パス）」を渡す
# 例: jobs/stock_price_importer.py
variable "script_key_importer" {
  type = string
}

variable "script_key_getter" {
  type = string
}

variable "job_name_importer" {
  type    = string
  default = "stock_price_importer"
}

variable "job_name_getter" {
  type    = string
  default = "stock_price_getter"
}

variable "bucket_name" {
  type        = string
  description = "Glue等で使うS3バケット名（グローバル一意）"
  validation {
    condition     = can(regex("^[a-z0-9.-]{3,63}$", var.bucket_name))
    error_message = "S3バケット名は小文字英数字・ドット・ハイフン・ドットで3〜63文字。"
  }
}
