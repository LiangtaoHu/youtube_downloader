resource "aws_sqs_queue" "video_url_queue" {
    name = "yt-dl-sqs-queue"
    message_retention_seconds = 3600
    max_message_size = 1024
    receive_wait_time_seconds = 5
    visibility_timeout_seconds = 180 //Additional time will be given via ChangeMessageVisiblity if its a longer video being downloaded
    sqs_managed_sse_enabled = true
    tags = {
        Project = "Youtube Downloader"
    }
}

resource "aws_lambda_permission" "download_video_allow_sqs" {
    statement_id = "yt-dl-sqs-invoke-download-video"
    action = "lambda:InvokeFunction"
    function_name = aws_lambda_function.lambda_download_video_func.arn
    principal = "sqs.amazonaws.com"
    source_arn = "${aws_sqs_queue.video_url_queue.arn}"
}