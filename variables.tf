variable "name" {
  type        = string
  default     = "example-websocket-api"
  description = "Name of the WebSocket API"

  validation {
    condition     = length(var.name) > 0
    error_message = "The 'name' variable must not be empty."
  }
}

variable "authorization_type" {
  type        = string
  default     = "AWS_IAM"
  description = "Authorization type for the $default route. NONE is not permitted: every route must be authenticated via AWS_IAM, a Lambda authorizer (CUSTOM), or a JWT authorizer (JWT)."

  validation {
    condition     = contains(["AWS_IAM", "CUSTOM", "JWT"], var.authorization_type)
    error_message = "authorization_type must be one of: AWS_IAM, CUSTOM, JWT."
  }
}

variable "authorizer_id" {
  type        = string
  default     = null
  description = "ID of an aws_apigatewayv2_authorizer to attach to the route. Required when authorization_type is CUSTOM or JWT; ignored for AWS_IAM."

  validation {
    condition     = var.authorizer_id == null || length(var.authorizer_id) > 0
    error_message = "authorizer_id must not be an empty string; use null to omit it."
  }
}

variable "stage_name" {
  type        = string
  default     = "pike-stage"
  description = "Deployment stage name for the API"

  validation {
    condition     = length(var.stage_name) > 0
    error_message = "The 'stage_name' variable must not be empty."
  }
}

variable "kms_key_id" {
  type        = string
  description = "The ARN of the customer-managed KMS key used to encrypt the CloudWatch log group. Required: this module always enforces CMK encryption and does not support the default AWS-managed key."
  sensitive   = true
  validation {
    condition     = can(regex("^arn:aws:kms:[a-z0-9-]+:[0-9]{12}:key/[A-Fa-f0-9-]+$", var.kms_key_id))
    error_message = "kms_key_id must be a valid KMS key ARN."
  }
}

variable "integration_type" {
  type        = string
  default     = null
  description = "Integration type for the $default route (e.g. AWS_PROXY for Lambda, HTTP_PROXY, MOCK). Leave null to create the route without a target."

  validation {
    condition     = var.integration_type == null || contains(["AWS", "AWS_PROXY", "HTTP", "HTTP_PROXY", "MOCK"], var.integration_type)
    error_message = "integration_type must be one of AWS, AWS_PROXY, HTTP, HTTP_PROXY, MOCK, or null."
  }
}

variable "integration_uri" {
  type        = string
  default     = null
  description = "URI of the backend to integrate with, e.g. a Lambda function's invoke_arn. Required when integration_type is set."

  validation {
    condition     = var.integration_uri == null || length(var.integration_uri) > 0
    error_message = "integration_uri must not be an empty string; use null to omit it."
  }
}

variable "throttling_burst_limit" {
  type        = number
  default     = 200
  description = "Default per-route burst throttle limit applied to the stage."

  validation {
    condition     = var.throttling_burst_limit > 0
    error_message = "throttling_burst_limit must be greater than 0."
  }
}

variable "throttling_rate_limit" {
  type        = number
  default     = 100
  description = "Default per-route steady-state throttle limit (requests/second) applied to the stage."

  validation {
    condition     = var.throttling_rate_limit > 0
    error_message = "throttling_rate_limit must be greater than 0."
  }
}

variable "domain_name" {
  type        = string
  default     = null
  description = "Custom domain name to map to the API (e.g. ws.example.com). An ACM certificate is created for it automatically. Leave null to skip the custom domain and use the default execute-api endpoint."

  validation {
    condition     = var.domain_name == null || length(var.domain_name) > 0
    error_message = "domain_name must not be an empty string; use null to omit it."
  }
}

variable "hosted_zone_id" {
  type        = string
  default     = null
  description = "Route53 public hosted zone ID for domain_name. When set, the ACM certificate's DNS validation record and the domain's alias record are created automatically. When null (and domain_name is set), the certificate and domain name are still created but must be validated and pointed at manually."

  validation {
    condition     = var.hosted_zone_id == null || length(var.hosted_zone_id) > 0
    error_message = "hosted_zone_id must not be an empty string; use null to omit it."
  }
}
