resource "aws_glue_job" "stock_price_importer" {
  name     = var.job_name_importer
  role_arn = aws_iam_role.glue_role.arn

  # Sparkジョブ（G.1Xを使う）
  command {
    name            = "glueetl"
    script_location = "s3://${var.bucket_name}/${var.script_key_importer}"
    python_version  = "3"
  }

  glue_version      = "5.0"
  worker_type       = "G.1X"
  number_of_workers = 2

  default_arguments = {
    "--job-language"                      = "python"
    "--enable-metrics"                    = "true"
    "--enable-continuous-cloudwatch-log"  = "true"
    "--TempDir"                           = "s3://${var.bucket_name}/tmp/"
    "--additional-python-modules"        = "yfinance==0.2.66"
  }

  execution_property { max_concurrent_runs = 1 }
  timeout = 15
}
