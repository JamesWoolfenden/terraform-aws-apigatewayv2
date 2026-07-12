resource "aws_apigatewayv2_domain_name" "pike" {
  count       = var.domain_name == null ? 0 : 1
  domain_name = var.domain_name

  domain_name_configuration {
    certificate_arn = aws_acm_certificate.cert[0].arn
    endpoint_type   = "REGIONAL"
    security_policy = "TLS_1_2"
  }
}

resource "aws_apigatewayv2_api_mapping" "pike" {
  count       = var.domain_name == null ? 0 : 1
  api_id      = aws_apigatewayv2_api.pike.id
  domain_name = aws_apigatewayv2_domain_name.pike[0].id
  stage       = aws_apigatewayv2_stage.pike.id
}

resource "aws_route53_record" "pike" {
  count   = var.domain_name == null || var.hosted_zone_id == null ? 0 : 1
  zone_id = var.hosted_zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_apigatewayv2_domain_name.pike[0].domain_name_configuration[0].target_domain_name
    zone_id                = aws_apigatewayv2_domain_name.pike[0].domain_name_configuration[0].hosted_zone_id
    evaluate_target_health = false
  }
}
