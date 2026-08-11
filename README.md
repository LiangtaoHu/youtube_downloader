# Youtube Downloader

## Description
This repository contains the Terraform code to deploy a cloud web application where users can request to download youtube videos. 

## Architecture
The React SPA, hosted on an S3 bucket, connects to an API Gateway with two Lambda function for requesting downloads and checking the process on downloads. On requesting, before we push into SQS, we first check in DynamoDB if we've downloaded this video before and if it has an active S3 Presigned URL. If we've downloaded this before and we have an active link, we pass that to the user. If just don't have a link, we'll create one, set it into DynamoDB with its expiration time and return to the user. If the user passes in a playlist, we expand the list of videos and check which ones we already have downloaded. Then, we'll proceed by sending one by one, the videos down SQS. If it's a new download, then either a Lambda function or an ECS container instance (based on video length) will start the downloading process and publish it to the video bucket. At the same time, during the download process, there will be updates pushed to dynamodb every few seconds alerting the progress made. Users will be able to see the entire gallery of videos they've downloaded or are in the process of downloading and request S3 Presigned URLs to have them downloaded onto their local computer. 

CloudFront, Route 53, ACM are all used to make the custom website accessible. \
CloudWatch/CloudTrail will be used for monitoring and debugging purposes.