# terraform-aws-apigatewayv2

[![Build Status](https://github.com/JamesWoolfenden/terraform-aws-apigatewayv2/workflows/Verify/badge.svg?branch=master)](https://github.com/JamesWoolfenden/terraform-aws-apigatewayv2)
[![Latest Release](https://img.shields.io/github/release/JamesWoolfenden/terraform-aws-apigatewayv2.svg)](https://github.com/JamesWoolfenden/terraform-aws-apigatewayv2/releases/latest)
[![GitHub tag (latest SemVer)](https://img.shields.io/github/tag/JamesWoolfenden/terraform-aws-apigatewayv2.svg?label=latest)](https://github.com/JamesWoolfenden/terraform-aws-apigatewayv2/releases/latest)
![Terraform Version](https://img.shields.io/badge/tf-%3E%3D0.14.0-blue.svg)
[![pre-commit](https://img.shields.io/badge/pre--commit-enabled-brightgreen?logo=pre-commit&logoColor=white)](https://github.com/pre-commit/pre-commit)
[![checkov](https://img.shields.io/badge/checkov-verified-brightgreen)](https://www.checkov.io/)

---

Terraform module to create an apigateway, each gateway will have different resources hanging off it so its more of an example than a module. It's 100% Open Source and licensed under the [APACHE2](LICENSE).

## Usage

Include this repository as a module in your existing Terraform code. `kms_key_id` is always required; pass `integration_type`/`integration_uri` to wire the `$default` route to a backend (e.g. a Lambda function's `invoke_arn`):

```hcl
module "apigatewayv2" {
  source           = "jameswoolfenden/apigatewayv2/aws"
  kms_key_id       = aws_kms_key.pike.arn
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.echo.invoke_arn
}
```

See [example/examplea](example/examplea) for a complete, deployable example that wires the module up to a Lambda-backed WebSocket echo integration.

## Detailed Notes

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Requirements

No requirements.

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_acm_certificate.cert](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate) | resource |
| [aws_acm_certificate_validation.cert](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate_validation) | resource |
| [aws_api_gateway_client_certificate.pike](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/api_gateway_client_certificate) | resource |
| [aws_apigatewayv2_api.pike](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_api) | resource |
| [aws_apigatewayv2_api_mapping.pike](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_api_mapping) | resource |
| [aws_apigatewayv2_domain_name.pike](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_domain_name) | resource |
| [aws_apigatewayv2_integration.pike](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_integration) | resource |
| [aws_apigatewayv2_route.pike](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_route) | resource |
| [aws_apigatewayv2_stage.pike](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/apigatewayv2_stage) | resource |
| [aws_cloudwatch_log_group.pike](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_route53_record.cert_validation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.pike](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_authorization_type"></a> [authorization\_type](#input\_authorization\_type) | Authorization type for the $default route. NONE is not permitted: every route must be authenticated via AWS\_IAM, a Lambda authorizer (CUSTOM), or a JWT authorizer (JWT). | `string` | `"AWS_IAM"` | no |
| <a name="input_authorizer_id"></a> [authorizer\_id](#input\_authorizer\_id) | ID of an aws\_apigatewayv2\_authorizer to attach to the route. Required when authorization\_type is CUSTOM or JWT; ignored for AWS\_IAM. | `string` | `null` | no |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | Custom domain name to map to the API (e.g. ws.example.com). An ACM certificate is created for it automatically. Leave null to skip the custom domain and use the default execute-api endpoint. | `string` | `null` | no |
| <a name="input_hosted_zone_id"></a> [hosted\_zone\_id](#input\_hosted\_zone\_id) | Route53 public hosted zone ID for domain\_name. When set, the ACM certificate's DNS validation record and the domain's alias record are created automatically. When null (and domain\_name is set), the certificate and domain name are still created but must be validated and pointed at manually. | `string` | `null` | no |
| <a name="input_integration_type"></a> [integration\_type](#input\_integration\_type) | Integration type for the $default route (e.g. AWS\_PROXY for Lambda, HTTP\_PROXY, MOCK). Leave null to create the route without a target. | `string` | `null` | no |
| <a name="input_integration_uri"></a> [integration\_uri](#input\_integration\_uri) | URI of the backend to integrate with, e.g. a Lambda function's invoke\_arn. Required when integration\_type is set. | `string` | `null` | no |
| <a name="input_kms_key_id"></a> [kms\_key\_id](#input\_kms\_key\_id) | The ARN of the customer-managed KMS key used to encrypt the CloudWatch log group. Required: this module always enforces CMK encryption and does not support the default AWS-managed key. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the WebSocket API | `string` | `"example-websocket-api"` | no |
| <a name="input_stage_name"></a> [stage\_name](#input\_stage\_name) | Deployment stage name for the API | `string` | `"pike-stage"` | no |
| <a name="input_throttling_burst_limit"></a> [throttling\_burst\_limit](#input\_throttling\_burst\_limit) | Default per-route burst throttle limit applied to the stage. | `number` | `200` | no |
| <a name="input_throttling_rate_limit"></a> [throttling\_rate\_limit](#input\_throttling\_rate\_limit) | Default per-route steady-state throttle limit (requests/second) applied to the stage. | `number` | `100` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_api"></a> [api](#output\_api) | The API Gateway V2 API |
| <a name="output_cert"></a> [cert](#output\_cert) | ARN of the ACM certificate for domain\_name, or null when domain\_name is not set |
| <a name="output_domain_name"></a> [domain\_name](#output\_domain\_name) | Regional target domain name to point DNS at (via alias/CNAME), or null when domain\_name is not set |
| <a name="output_execution_arn"></a> [execution\_arn](#output\_execution\_arn) | Execution ARN of the API, used to authorize integrations (e.g. aws\_lambda\_permission source\_arn) |
| <a name="output_log_group"></a> [log\_group](#output\_log\_group) | The CloudWatch log group |
| <a name="output_route"></a> [route](#output\_route) | The API Gateway V2 route |
| <a name="output_stage"></a> [stage](#output\_stage) | The API Gateway V2 stage |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

## Policy

<!-- BEGINNING OF PRE-COMMIT-PIKE DOCS HOOK -->
The Terraform resource required is:

```golang
# apply role — full permissions for terraform apply
resource "aws_iam_policy" "terraform_pike" {
  name_prefix = "terraform_pike"
  path        = "/"
  description = "Pike Autogenerated policy from IAC"

  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "VisualEditor0",
            "Effect": "Allow",
            "Action": [
                "acm:DeleteCertificate",
                "acm:DescribeCertificate",
                "acm:GetCertificate",
                "acm:ListTagsForCertificate",
                "acm:RequestCertificate"
            ],
            "Resource": [
                "*"
            ]
        },
        {
            "Sid": "VisualEditor1",
            "Effect": "Allow",
            "Action": [
                "apigateway:DELETE",
                "apigateway:GET",
                "apigateway:PATCH",
                "apigateway:POST",
                "apigateway:PUT"
            ],
            "Resource": [
                "*"
            ]
        },
        {
            "Sid": "VisualEditor2",
            "Effect": "Allow",
            "Action": [
                "logs:AssociateKmsKey",
                "logs:CreateLogGroup",
                "logs:DeleteLogGroup",
                "logs:DeleteRetentionPolicy",
                "logs:DescribeLogGroups",
                "logs:DisassociateKmsKey",
                "logs:ListTagsForResource",
                "logs:ListTagsLogGroup",
                "logs:PutRetentionPolicy"
            ],
            "Resource": [
                "*"
            ]
        },
        {
            "Sid": "VisualEditor3",
            "Effect": "Allow",
            "Action": [
                "route53:ChangeResourceRecordSets",
                "route53:GetChange",
                "route53:GetHostedZone",
                "route53:ListResourceRecordSets"
            ],
            "Resource": [
                "*"
            ]
        }
    ]
})
}


```
<!-- END OF PRE-COMMIT-PIKE DOCS HOOK -->

## Related Projects

Check out these related projects.

- [terraform-aws-codecommit](https://github.com/jameswoolfenden/terraform-aws-apigatewayv2) - Storing ones code

## Help

**Got a question?**

File a GitHub [issue](https://github.com/jameswoolfenden/terraform-aws-apigatewayv2/issues).

## Contributing

### Bug Reports & Feature Requests

Please use the [issue tracker](https://github.com/jameswoolfenden/terraform-aws-apigatewayv2/issues) to report any bugs or file feature requests.

## Copyrights

Copyright © 2023-26 James Woolfenden

## License

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

See [LICENSE](LICENSE) for full details.

Licensed to the Apache Software Foundation (ASF) under one
or more contributor license agreements. See the NOTICE file
distributed with this work for additional information
regarding copyright ownership. The ASF licenses this file
to you under the Apache License, Version 2.0 (the
"License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at

<https://www.apache.org/licenses/LICENSE-2.0>

Unless required by applicable law or agreed to in writing,
software distributed under the License is distributed on an
"AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
KIND, either express or implied. See the License for the
specific language governing permissions and limitations
under the License.

### Contributors

[![James Woolfenden][jameswoolfenden_avatar]][jameswoolfenden_homepage]<br/>[James Woolfenden][jameswoolfenden_homepage]

[jameswoolfenden_homepage]: https://github.com/jameswoolfenden
[jameswoolfenden_avatar]: https://github.com/jameswoolfenden.png?size=150
