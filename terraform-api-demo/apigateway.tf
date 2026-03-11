resource "aws_api_gateway_rest_api" "demo_api" {
  name = var.api_name
}

resource "aws_api_gateway_resource" "users" {

  rest_api_id = aws_api_gateway_rest_api.demo_api.id
  parent_id   = aws_api_gateway_rest_api.demo_api.root_resource_id
  path_part   = "users"

}

resource "aws_api_gateway_method" "get_users" {

  rest_api_id   = aws_api_gateway_rest_api.demo_api.id
  resource_id   = aws_api_gateway_resource.users.id
  http_method   = "GET"
  authorization = "NONE"

}

resource "aws_api_gateway_gateway_response" "missing_auth" {

  rest_api_id   = aws_api_gateway_rest_api.demo_api.id
  response_type = "MISSING_AUTHENTICATION_TOKEN"
  status_code   = "404"

  response_templates = {
    "application/json" = "{\"error\":\"Invalid endpoint\"}"
  }

}

resource "aws_api_gateway_stage" "dev" {

  deployment_id = aws_api_gateway_deployment.deployment.id
  rest_api_id   = aws_api_gateway_rest_api.demo_api.id
  stage_name    = "dev"

}

resource "aws_api_gateway_deployment" "deployment" {

  depends_on = [
    aws_api_gateway_integration.lambda
  ]

  rest_api_id = aws_api_gateway_rest_api.demo_api.id

}

resource "aws_api_gateway_integration" "lambda" {

  rest_api_id = aws_api_gateway_rest_api.demo_api.id
  resource_id = aws_api_gateway_resource.users.id
  http_method = aws_api_gateway_method.get_users.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = data.aws_lambda_function.demo_lambda.invoke_arn

}

data "aws_lambda_function" "demo_lambda" {
  function_name = "demo-api-lambda"
}

resource "aws_lambda_permission" "apigw" {

  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = "demo-api-lambda"
  principal     = "apigateway.amazonaws.com"

  source_arn = "${aws_api_gateway_rest_api.demo_api.execution_arn}/*/*"

}