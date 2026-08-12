# resource "iam_role" "ecs_cluster_role" {

# }

# resource "aws_ecs_task_definition" "download_long_video" {
#     family = "yt-dl-download-long-video"
#     container_definitions = 
# }

# resource "aws_ecs_cluster" "long_video_cluster" {
#     name = "yt-dl-download-long-video-cluster"
# }

# resource "aws_ecs_service" "ecs_task" {
#     name = "yt-dl-ecs-task"
#     cluster = aws_ecs_cluster.long_video_cluster.id
#     task_definition = aws_ecs_task_definition.download_long_video.arn
#     iam_role = iam_role.ecs_cluster_role.arn
#     launch_type = "FARGATE"
# }