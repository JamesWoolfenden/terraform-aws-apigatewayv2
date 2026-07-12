resource "aws_apigatewayv2_integration" "pike" {
  count            = var.integration_type == null ? 0 : 1
  api_id           = aws_apigatewayv2_api.pike.id
  integration_type = var.integration_type
  integration_uri  = var.integration_uri

  lifecycle {
    precondition {
      condition     = var.integration_uri != null
      error_message = "integration_uri must be set when integration_type is set."
    }
  }
}
