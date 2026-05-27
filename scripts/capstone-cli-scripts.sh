
# Step 1: AWS Config
aws iam create-role --role-name aws-config-role \
  --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"config.amazonaws.com"},"Action":"sts:AssumeRole"}]}'
aws iam attach-role-policy --role-name aws-config-role \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWS_ConfigRole
aws s3api create-bucket --bucket aws-config-bucket-803871049728 --region us-east-1
aws configservice put-delivery-channel \
  --delivery-channel name=default,s3BucketName=aws-config-bucket-803871049728
aws configservice put-configuration-recorder \
  --configuration-recorder name=default,roleARN=arn:aws:iam::803871049728:role/aws-config-role \
  --recording-group allSupported=true
aws configservice start-configuration-recorder --configuration-recorder-name default

# Step 2: Config Rule
aws configservice put-config-rule \
  --config-rule '{"ConfigRuleName":"restricted-ssh","Source":{"Owner":"AWS","SourceIdentifier":"INCOMING_SSH_DISABLED"}}'

# Step 3: SQS
aws sqs create-queue --queue-name capstone-audit-queue

# Step 4: Kinesis
aws kinesis create-stream --stream-name capstone-event-stream --shard-count 1

# Step 5: Lambda
aws iam create-role --role-name lambda-role \
  --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"lambda.amazonaws.com"},"Action":"sts:AssumeRole"}]}'
aws iam attach-role-policy --role-name lambda-role \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
aws lambda create-function --function-name CapstoneEvaluator \
  --runtime python3.9 --role arn:aws:iam::803871049728:role/lambda-role \
  --handler lambda.lambda_handler --zip-file fileb://function.zip
aws lambda update-function-configuration --function-name CapstoneEvaluator \
  --tracing-config Mode=Active

# Step 6: Step Functions
aws iam create-role --role-name stepfunctions-role \
  --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"states.amazonaws.com"},"Action":"sts:AssumeRole"}]}'
aws stepfunctions create-state-machine --name CapstoneAutoRemediation \
  --definition file://state-machine.json \
  --role-arn arn:aws:iam::803871049728:role/stepfunctions-role

# Step 7: EventBridge
aws iam create-role --role-name eventbridge-role \
  --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"events.amazonaws.com"},"Action":"sts:AssumeRole"}]}'
aws events put-rule --name ConfigNonCompliantRule \
  --event-pattern '{"source":["aws.config"],"detail-type":["Config Rules Compliance Change"]}'
aws events put-targets --rule ConfigNonCompliantRule \
  --targets '[{"Id":"1","Arn":"arn:aws:states:us-east-1:803871049728:stateMachine:CapstoneAutoRemediation","RoleArn":"arn:aws:iam::803871049728:role/eventbridge-role"},{"Id":"2","Arn":"arn:aws:sqs:us-east-1:803871049728:capstone-audit-queue"},{"Id":"3","Arn":"arn:aws:kinesis:us-east-1:803871049728:stream/capstone-event-stream","RoleArn":"arn:aws:iam::803871049728:role/eventbridge-role","KinesisParameters":{"PartitionKeyPath":"$.id"}}]'

# Step 8: CloudWatch + SNS
aws sns create-topic --name capstone-alerts
aws cloudwatch put-metric-alarm --alarm-name HighCPUAlarm \
  --metric-name CPUUtilization --namespace AWS/EC2 \
  --statistic Average --period 60 --threshold 80 \
  --comparison-operator GreaterThanThreshold --evaluation-periods 2 \
  --alarm-actions arn:aws:sns:us-east-1:803871049728:capstone-alerts

# Step 9: Test
aws ec2 create-default-vpc
aws ec2 create-security-group --group-name capstone-test-sg \
  --description "Capstone test security group" --vpc-id <VPC_ID>
aws ec2 authorize-security-group-ingress --group-id <SG_ID> \
  --protocol tcp --port 22 --cidr 0.0.0.0/0
aws configservice start-config-rules-evaluation --config-rule-names restricted-ssh
EOF