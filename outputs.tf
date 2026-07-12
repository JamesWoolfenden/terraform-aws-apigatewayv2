output "cert" {
  value       = var.domain_name == null ? null : aws_acm_certificate.cert[0].arn
  description = "ARN of the ACM certificate for domain_name, or null when domain_name is not set"
}

output "domain_name" {
  value       = var.domain_name == null ? null : aws_apigatewayv2_domain_name.pike[0].domain_name_configuration[0].target_domain_name
  description = "Regional target domain name to point DNS at (via alias/CNAME), or null when domain_name is not set"
}

output "api" {
  value       = aws_apigatewayv2_api.pike.id
  description = "The API Gateway V2 API"
}

output "execution_arn" {
  value       = aws_apigatewayv2_api.pike.execution_arn
  description = "Execution ARN of the API, used to authorize integrations (e.g. aws_lambda_permission source_arn)"
}

output "route" {
  value       = aws_apigatewayv2_route.pike.id
  description = "The API Gateway V2 route"
}

output "stage" {
  value       = aws_apigatewayv2_stage.pike.id
  description = "The API Gateway V2 stage"
}

output "log_group" {
  value       = aws_cloudwatch_log_group.pike.id
  description = "The CloudWatch log group"
}
