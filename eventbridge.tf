resource "aws_cloudwatch_event_rule" "weekday_21jst" {
  name                = "analysis-platform-glue-chain-21JST-weekdays"
  description         = "Run SFn glue_chain at 21:00 JST (Mon-Fri)"
  # 12:00 UTC = 21:00 JST
  schedule_expression = "cron(0 10 ? * MON-FRI *)"
}

resource "aws_cloudwatch_event_target" "weekday_21jst_to_sfn" {
  rule      = aws_cloudwatch_event_rule.weekday_21jst.name
  target_id = "StartGlueChain"
  arn       = aws_sfn_state_machine.glue_chain.arn
  role_arn  = aws_iam_role.events_to_sfn.arn

  input_transformer {
    input_paths = {
      time = "$.time"
    }
    input_template = "{\"Time\": <time>}"
  }
}
