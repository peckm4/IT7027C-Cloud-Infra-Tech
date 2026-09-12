terraform {
	required_providers {
		aws = {
			source  = "hashicorp/aws"
			version = "~> 5.0"
		}
	}
}

provider "aws" {
	region                   = "us-east-1"

	# LocalStack/Ministack accepts any non-empty credentials.
	access_key                  = "test"
	secret_key                  = "test"
	s3_use_path_style = true
	skip_credentials_validation = true
	skip_requesting_account_id  = true
	skip_metadata_api_check     = true
	skip_region_validation      = true

	endpoints {
		s3 = "http://localhost:4566"
        sqs = "http://localhost:4566"
        sns = "http://localhost:4566"
	}
}

resource "aws_s3_bucket" "local_storage" {
    bucket = "local-cloud-storage"
}

resource "aws_sns_topic" "local_updates" {
    name = "local-cloud-updates-topic"
}

resource "aws_sqs_queue" "local_queue" {
    name = "local-cloud-queue"
}

resource "aws_sns_topic_subscription" "local_queue_policy" {
    topic_arn = aws_sns_topic.local_updates.arn
    protocol = "sqs"
    endpoint = aws_sqs_queue.local_queue.arn
}

