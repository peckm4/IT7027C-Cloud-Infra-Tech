terraform {
    required_providers {
        aws     = { source = "hashicorp/aws" }
        archive = { source = "hashicorp/archive" }
}
    backend "s3" {
        bucket = "my-local-cloud-bucket-mp"
        key = "terraform.tfstate"
        endpoint = "http://localhost:4566"
    
        region = "us-east-1"
    
        access_key                  = "test"
        secret_key                  = "test"
    
        skip_credentials_validation = true
        skip_requesting_account_id  = true
        skip_metadata_api_check     = true
        skip_region_validation      = true
        kip_s3_checksum = true

        use_path_style = true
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
		dynamodb = "http://localhost:4566"
        lambda = "http://localhost:4566"
        iam = "http://localhost:4566"
	}
}

resource "aws_dynamodb_table" "local_db" {
    name = "ServerlessOrders"
    billing_mode = "PAY_PER_REQUEST"
    hash_key = "OrderID"
    attribute {
        name = "OrderID"
        type = "S"
    }
}

resource "aws_iam_role" "lambda_iam" {
    name = "local_lamnda_iam_role"
    assume_role_policy = jsonencode({
        Version = "2012-10-17"
        Statement = [{
            Effect = "Allow"
            Action = "sts:AssumeRole"
            Principal = {
                Service = "lambda.amazonaws.com"
            }
        }]
    })
}

data "archive_file" "zipped_python_file" {
    type = "zip"
    source_file = "lambda_function.py"
    output_path = "lambda_function.zip"
}

resource "aws_lambda_function" "lambda_function" {
    filename = data.archive_file.zipped_python_file.output_path
    source_code_hash = data.archive_file.zipped_python_file.output_base64sha256
    handler = "lambda_function.lambda_handler"
    function_name = "Ordering_Process"
    runtime = "python3.12"
    role = aws_iam_role.lambda_iam.arn
}