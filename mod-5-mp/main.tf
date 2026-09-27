terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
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
	}
}

resource "aws_s3_bucket" "local_storage" {
    bucket = "local-cloud-bucket-mp"
}
resource "aws_s3_object" "sample_file" {
    bucket = aws_s3_bucket.local_storage.id
    key = "hello.txt"
    content = "Welcome to the Local S3 Object Storage Via MiniStack, mp!"
}