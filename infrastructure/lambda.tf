/* ========================================================================== */
/* Download Video Lambda Function                                             */
/* ========================================================================== */
resource "aws_iam_role" "lambda_download_video_role" {
    name = "lambda-download-video-role"
    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
            Action = "sts:AssumeRole"
            Effect = "Allow"
            Prinicipal = {Service = "lambda.amazonaws.com"}
        }]
    })
    description = "IAM Role used for the video downloader lambda function"
}

data "aws_iam_policy_document" "lambda_dynamo_write_statement" {
    statement {
        effect = "Allow"
        actions = ["dynamodb:UpdateItem", "dynamodb:PutItem"]
        resources = [aws_dynamodb_table.yt_dl_dynamo_table.arn]
    }
}

resource "aws_iam_policy" "lambda_dynamo_write_policy" {
    name = "lambda-dynamo-write-policy"
    description = "This IAM Policy allows people to write and update items for the Youtube Downloader Dynamo table"
    policy = data.aws_iam_policy_document.lambda_dynamo_write_statement.json
    tags = {
        Project = "Youtube Downloader"
    }
}

resource "aws_iam_role_policy_attachment" "lambda_download_video_attach_dynamo_write" {
    role = aws_iam_role.lambda_download_video_role.name
    policy_arn = aws_iam_policy.lambda_dynamo_write_policy.arn
}

data "aws_iam_policy_document" "lambda_SQS_pull_statement" {
    statement {
        effect = "Allow"
        actions = ["sqs:RecieveMessage", "sqs:DeleteMessage", "sqs:ChangeMessageVisibility"]
        resources = [aws_sqs_queue.youtube_downloader_queue.arn]
    }
}

resource "aws_iam_policy" "lambda_SQS_pull_policy" {
    name = "lambda-SQS-pull-policy" 
    description = "This IAM Policy allows people to pull messages, change their visiblity, and delete them if successful"
    policy = data.aws_iam_policy_document.lambda_SQS_pull_statement.json
}

resource "aws_iam_role_policy_attachment" "lambda_download_video_attach_SQS_pull" {
    role = aws_iam_role.lambda_download_video_role.name
    policy_arn = aws_iam_policy.lambda_SQS_pull_policy.arn
}

data "aws_iam_policy_document" "lambda_upload_s3_object_statement" {
    statement {
        effect = "Allow"
        actions = ["s3:PutObject"]
        resources = [aws_s3_bucket.video_bucket.arn]
    }
}

resource "aws_iam_policy" "lambda_upload_s3_object_policy" {
    name = "lambda-upload-s3-object-policy" 
    description = "This IAM Policy allows people to put objects in the youtube downloader video bucket"
    policy = data.aws_iam_policy_document.lambda_upload_s3_object_statement.json
}

resource "aws_iam_role_policy_attachment" "lambda_download_video_attach_upload_s3_object" {
    role = aws_iam_role.lambda_download_video_role.name
    policy_arn = aws_iam_policy.lambda_upload_s3_object_policy.arn
}

data "archive_file" "lambda_download_video_file" {
    type = "zip"
    source_file = "${path.module}/../lambda/download_video.py"
    output_path = "${path.module}/../lambda/download_video.zip"
}

// TODO: Env Variables, Lambda Layer for yt-dl
resource "aws_lambda_function" "lambda_download_video_func" {
    filename = data.archive_file.lambda_download_video_file.output_path
    function_name = "lambda-download-video-func"
    role = aws_iam_role.lambda_download_video_role.arn
    handler = "download_video.handler"
    source_code_hash = data.archive_file.lambda_download_video_file.output_base64sha256
    runtime = "python3.12"
    environment {
      variables = {
      }
    }
    tags = {
        Project = "Youtube Downloader"
    }
}
/* ========================================================================== */
/* Request Video Download Lambda Function                                     */
/* ========================================================================== */
resource "aws_iam_role" "lambda_request_video_role" {
    name = "lambda-request-video-role"
    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
            Action = "sts:AssumeRole"
            Effect = "Allow"
            Prinicipal = {Service = "lambda.amazonaws.com"}
        }]
    })
    description = "IAM Role used for the request video lambda function"
}

data "aws_iam_policy_document" "lambda_SQS_put_statement" {
    statement {
        effect = "Allow"
        actions = ["sqs:SendMessage", "sqs:SendMessageBatch"]
        resources = [aws_sqs_queue.youtube_downloader_queue.arn]
    }
}

resource "aws_iam_policy" "lambda_SQS_put_policy" {
    name = "lambda-SQS-put-policy" 
    description = "This IAM Policy allows people to send messages individually or in bulk if successful"
    policy = data.aws_iam_policy_document.lambda_SQS_put_statement.json
}

resource "aws_iam_role_policy_attachment" "lambda_request_video_attach_SQS_pull" {
    role = aws_iam_role.lambda_download_video_role.name
    policy_arn = aws_iam_policy.lambda_SQS_put_policy.arn
}

data "aws_iam_policy_document" "lambda_dynamo_read_statements" {
    statement {
        effect = "Allow"
        actions = ["dynamodb:GetItem", "dynamodb:Query"]
        resources = [aws_dynamodb_table.yt_dl_dynamo_table.arn]
    }
}

resource "aws_iam_policy" "lambda_dynamo_read_policy" {
    name = "lambda-dynamo-read-policy"
    description = "This IAM Policy allows people to retrieve and query from the Youtube Downloader Dynamo table"
    policy = data.aws_iam_policy_document.lambda_dynamo_read_statements.json
}

resource "aws_iam_role_policy_attachment" "lambda_request_video_attach_dynamo_read" {
    role = aws_iam_role.lambda_request_video_role.name
    policy_arn = aws_iam_policy.lambda_dynamo_read_policy.arn
}

resource "aws_iam_role_policy_attachment" "lambda_request_video_attach_dynamo_write" {
    role = aws_iam_role.lambda_request_video_role.name
    policy_arn = aws_iam_policy.lambda_dynamo_write_policy.arn
}

data "aws_iam_policy_document" "lambda_get_s3_object_statement" {
    statement {
        effect = "Allow"
        actions = ["s3:GetObject"]
        resources = [aws_s3_bucket.video_bucket.arn]
    }
}

resource "aws_iam_policy" "lambda_get_s3_object_policy" {
    name = "lambda-get-s3-object-policy" 
    description = "This IAM Policy allows people to get objects from the Youtube Download Video bucket (mainly used for S3 Presigned URLs)"
    policy = data.aws_iam_policy_document.lambda_get_s3_object_statement.json
}

resource "aws_iam_role_policy_attachment" "lambda_request_video_attach_get_s3_object" {
    role = aws_iam_role.lambda_request_video_role.name
    policy_arn = aws_iam_policy.lambda_get_s3_object_policy.arn
}

data "archive_file" "lambda_request_video_file" {
    type = "zip"
    source_file = "${path.module}/../lambda/request_video.py"
    output_path = "${path.module}/../lambda/request_video.zip"
}

// TODO: Env Variables, Lambda Layer for yt-dl (for checking video length)
resource "aws_lambda_function" "lambda_request_video_func" {
    filename = data.archive_file.lambda_request_video_file.output_path
    function_name = "lambda-request-video-func"
    role = aws_iam_role.lambda_request_video_role.arn
    handler = "request_video.handler"
    source_code_hash = data.archive_file.lambda_request_video_file.output_base64sha256
    runtime = "python3.12"
    environment {
      variables = {
      }
    }
    tags = {
        Project = "Youtube Downloader"
    }
}
/* ========================================================================== */
/* Check Progress Lambda Function                                             */
/* ========================================================================== */
resource "aws_iam_role" "lambda_check_progress_role" {
    name = "lambda-check-progress-role"
    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
            Action = "sts:AssumeRole"
            Effect = "Allow"
            Prinicipal = {Service = "lambda.amazonaws.com"}
        }]
    })
    description = "IAM Role used for the check progress lambda function"
}

resource "aws_iam_role_policy_attachment" "lambda_check_progress_attach_dynamo_read" {
    role = aws_iam_role.lambda_check_progress_role.name
    policy_arn = data.aws_iam_policy.lambda_dynamo_read_policy.arn
}

data "archive_file" "lambda_check_progress_file" {
    type = "zip"
    source_file = "${path.module}/../lambda/check_progress.py"
    output_path = "${path.module}/../lambda/check_progress.zip"
}

// TODO: Env variables
resource "aws_lambda_function" "lambda_check_progress_func" {
    filename = data.archive_file.lambda_check_progress_file.output_path
    function_name = "lambda-check-progress-func"
    role = aws_iam_role.lambda_check_progress_role.arn
    handler = "check_progress.handler"
    source_code_hash = data.archive_file.lambda_check_progress_file.output_base64sha256
    runtime = "python3.12"
    environment {
      variables = {
      
      }
    }
    tags = {
        Project = "Youtube Downloader"
    }
}