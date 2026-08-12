resource "aws_s3_bucket" "video_bucket" {
    bucket = "yt-dl-video-bucket"
    tags = {
        Project = "Youtube Downloader"
    }
}

resource "aws_s3_bucket" "frontend_bucket" {
    bucket = "yt-dl-frontend-bucket"
    tags = {
        Project = "Youtube Downloader"
    }
}