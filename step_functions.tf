resource "aws_sfn_state_machine" "glue_chain" {
  name     = "analysis-platform-glue-chain"
  role_arn = aws_iam_role.sfn_role.arn

  # ASL定義をTerraformからjsonencodeで埋め込み
  definition = jsonencode({
    Comment = "Run stock_price_getter then stock_price_importer sequentially with DATE"
    StartAt = "SplitTimeString"
    States  = {
      SplitTimeString = {
        Type       = "Pass"
        Next       = "SplitDate"
        Parameters = {
          # $.Time は実行時入力（例: "2025-11-03T10:00:00Z"）
          "SplittedString.$" = "States.StringSplit($.Time, 'T')"
        }
      }
      SplitDate = {
        Type       = "Pass"
        Next       = "FormatDate"
        Parameters = {
          # 先頭要素の取り出しは ArrayGetItem が堅牢
          "DateParts.$" = "States.StringSplit(States.ArrayGetItem($.SplittedString, 0), '-')"
        }
      }
      FormatDate = {
        Type       = "Pass"
        Next       = "stock_price_importer"
        Parameters = {
          "Date.$" = "States.Format('{}{}{}', States.ArrayGetItem($.DateParts, 0), States.ArrayGetItem($.DateParts, 1), States.ArrayGetItem($.DateParts, 2))"
        }
      }
      stock_price_importer = {
        Type     = "Task"
        Resource = "arn:aws:states:::glue:startJobRun.sync"
        Parameters = {
          JobName  = var.job_name_importer
          Arguments = {
            "--DATE.$" = "$.Date"
          }
        }
        ResultPath = "$.stockPriceImporterResult"
        End        = true
        Retry = [
          {
            ErrorEquals     = ["Glue.AWSGlueException", "Glue.ThrottlingException", "States.TaskFailed"]
            IntervalSeconds = 5
            MaxAttempts     = 3
            BackoffRate     = 2.0
          }
        ]
      }
    }
  })
}
