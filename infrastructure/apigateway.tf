resource "aws_api_gateway_rest_api" "rest_api" {
    name = "yt-dl-rest-api"
    endpoint_configuration {
      types = ["REGIONAL"]
    }
}

/* ========================================================================== */
/* Cognito Identity Provider                                                  */
/* ========================================================================== */
resource "aws_api_gateway_authorizer" "cognito_user_pools_auth" {
    name = "yt-dl-api-gateway-cognito-user-pool-auth"
    rest_api_id = aws_api_gateway_rest_api.rest_api.id
    type = "COGNITO_USER_POOLS"
    provider_arns = [aws_cognito_user_pool.user_pool.arn]
    identity_source = "method.request.header.Authorization"
}

resource "aws_api_gateway_resource" "api_prefix" {
  rest_api_id = aws_api_gateway_rest_api.rest_api.id
  parent_id = aws_api_gateway_rest_api.rest_api.root_resource_id
  path_part = "api"
}
/* ========================================================================== */
/* Linking Check Progress Lambda                                              */
/* ========================================================================== */
resource "aws_api_gateway_resource" "check_progress" {
    rest_api_id = aws_api_gateway_rest_api.rest_api.id
    path_part = "check_progress"
    parent_id = aws_api_gateway_rest_api.api_prefix.id
}

resource "aws_api_gateway_method" "check_progress" {
    rest_api_id = aws_api_gateway_rest_api.rest_api.id
    resource_id = aws_api_gateway_resource.check_progress.id
    http_method = "GET"
    authorization = "COGNITO_USER_POOLS"
    authorizer_id = aws_api_gateway_authorizer.cognito_user_pools_auth.id
}

resource "aws_api_gateway_integration" "check_progress" {
    rest_api_id = aws_api_gateway_rest_api.rest_api.id
    resource_id = aws_api_gateway_resource.check_progress.id
    http_method = aws_api_gateway_method.check_progress.http_method
    type = "AWS_PROXY"
    integration_http_method = "GET"
    uri = aws_lambda_function.lambda_check_progress_func.invoke_arn
}

// The star allows all stages of the api gateway to call the lambda function
resource "aws_lambda_permission" "check_progress_allow_api_gateway" {
  statement_id  = "yt-dl-rest-api-invoke-check-progress"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambda_check_progress_func.arn
  principal     = "apigateway.amazonaws.com"
  source_arn = "${aws_api_gateway_rest_api.rest_api.execution_arn}/*/GET/api/check_progress"
}
/* ========================================================================== */
/* Request Video Lambda                                                       */
/* ========================================================================== */
resource "aws_api_gateway_resource" "request_video" {
    rest_api_id = aws_api_gateway_rest_api.rest_api.id
    path_part = "request_video"
    parent_id = aws_api_gateway_rest_api.api_prefix.id
}

resource "aws_api_gateway_method" "request_video" {
    rest_api_id = aws_api_gateway_rest_api.rest_api.id
    resource_id = aws_api_gateway_resource.request_video.id
    http_method = "POST"
    authorization = "COGNITO_USER_POOLS"
    authorizer_id = aws_api_gateway_authorizer.cognito_user_pools_auth.id
}

resource "aws_api_gateway_integration" "request_video" {
    rest_api_id = aws_api_gateway_rest_api.rest_api.id
    resource_id = aws_api_gateway_resource.request_video.id
    http_method = aws_api_gateway_method.request_video.http_method
    type = "AWS_PROXY"
    integration_http_method = "POST"
    uri = aws_lambda_function.lambda_request_video.invoke_arn
}

// The star allows all stages of the api gateway to call the lambda function
resource "aws_lambda_permission" "request_video_allow_api_gateway" {
  statement_id  = "yt-dl-rest-api-invoke-request-video"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambda_request_video_func.arn
  principal     = "apigateway.amazonaws.com"
  source_arn = "${aws_api_gateway_rest_api.rest_api.execution_arn}/*/GET/api/request_video"
}

// Finalizing it all
resource "aws_api_gateway_deployment" "rest_api" {
    rest_api_id = aws_api_gateway_rest_api.rest_api.id
    triggers = {
        api_structure = sha1(jsonencode([
            aws_api_gateway_resource.api_prefix,
            aws_api_gateway_resource.check_progress,
            aws_api_gateway_resource.request_video,
            aws_api_gateway_method.check_progress,
            aws_api_gateway_method.request_video,
            aws_api_gateway_integration.check_progress,
            aws_api_gateway_integration.request_video
        ]))
        lambda_definitions = join(",", [
            aws_lambda_function.lambda_request_video_func.source_code_hash,
            aws_lambda_function.lambda_check_progress_func.source_code_hash,
        ])
    }
    lifecycle {
        create_before_destroy = true
    }
}

resource "aws_api_gateway_stage" "rest_api" {
    deployment_id = aws_api_gateway_deployment.rest_api.id
    rest_api_id = aws_api_gateway_rest_api.rest_api.id
    stage_name = "dev"
}