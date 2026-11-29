terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
        version = "~> 5.0"
    }
  }
}

# Primary region provider
provider "aws" {
    region = "us-east-1"
    access_key                  = "test"
    secret_key                  = "test"
    s3_use_path_style           = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true

    endpoints {
        s3 = "http://localhost:4566"
    }
}

#Disaster recovery region provider
provider "aws" {
    alias = "west"
    region = "us-west-2"

    access_key                  = "test"
    secret_key                  = "test"
    s3_use_path_style           = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    endpoints {
        s3 = "http://localhost:4566"
    }
}

#Primary Website Bucket
resource "aws_s3_bucket" "primary_website_bucket" {
    bucket = "primary-website-bucket"
}

resource "aws_s3_bucket_website_configuration" "primary_website_config" {
    bucket = aws_s3_bucket.primary_website_bucket.id

    index_document {
        suffix = "index.html"
    }
}

resource "aws_s3_object" "primary_index" {
    bucket = aws_s3_bucket.primary_website_bucket.id
    key    = "index.html"
    content = "<h1>Welcome to the Primary Website!</h1>"
    content_type = "text/html"
}

# Secondary Website Bucket in Disaster Recovery Region
resource "aws_s3_bucket" "secondary_website_bucket" {
    provider = aws.west
    bucket = "secondary-website-bucket"
}

resource "aws_s3_bucket_website_configuration" "secondary_website_config" {
    provider = aws.west
    bucket = aws_s3_bucket.secondary_website_bucket.id

    index_document {
        suffix = "index.html"
    }
}

resource "aws_s3_object" "secondary_index" {
    provider = aws.west
    bucket = aws_s3_bucket.secondary_website_bucket.id
    key    = "index.html"
    content = "<h1>Welcome to the Secondary Website!</h1>"
    content_type = "text/html"
}

#Active Website Output
output "primary_website_url" {
    value = aws_s3_bucket_website_configuration.secondary_website_config.website_endpoint
}