import json

def lambda_handler(event, context):
    print ("Received Event: " + json.dumps(event))

    return {
        "statusCode": 200,
        "body": json.dumps("Successfully executed local Lambda function!")
    }