resource "aws_secretsmanager_secret" "dynamodb_username" {
    name = "yt-dl-dynamodb-username"
}

resource "aws_secretsmanager_secret_version" "dynamodb_username" {
    secret_id = aws_secretsmanager_secret.dynamodb_username.id
    secret_string = var.dynamodb_username
}

resource "aws_secretsmanager_secret" "dynamodb_password" {
    name = "yt-dl-dynamodb-password"
}

resource "aws_secretsmanager_secret_version" "dynamodb_password" {
    secret_id = aws_secretsmanager_secret.dynamodb_password.id
    secret_string = var.dynamodb_password
}

/*
HK takes the form of VIDEO#<ID> [ID is the youtube ID]
SK takes the form of USER#<ID> [ID is Cognito ID]
Extra Attributes are Download-Progress (Integer), S3Location (String), Link (String), ExpirationTime (String)
*/
resource "aws_dynamodb_table" "yt_dl_dynamodb_table" {
    name = "yt-dl-dynamo-table"
    billing_mode = "PAY_PER_REQUEST"
    hash_key = "HK"
    range_key = "SK"

    attribute {
        name = "HK"
        type = "S"
    }
    attribute {
        name = "SK"
        type = "S"
    }
    point_in_time_recovery {
        enabled = true
    }
    tags = {
        Project = "Youtube Downloader"
    }
}