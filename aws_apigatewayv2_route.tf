resource "aws_apigatewayv2_route" "pike" {
  api_id             = aws_apigatewayv2_api.pike.id
  route_key          = "$default"
  authorization_type = var.authorization_type
  authorizer_id      = var.authorizer_id
  target             = var.integration_type == null ? null : "integrations/${aws_apigatewayv2_integration.pike[0].id}"
}
