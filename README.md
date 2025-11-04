# AWS Terraform 학습용 프로젝트

각 모듈의 `main.tf` 파일을 열어 해당 리소스의 사용 예시와 옵션을 확인할 수 있다.


## AWS 서비스 목록

### 네트워크 및 인프라 (10개)
- **VPC** (`modules/vpc/`) - 가상 사설 클라우드
- **EC2** (`modules/ec2/`) - 가상 서버
- **EFS** (`modules/efs/`) - 공유 파일 시스템
- **VPC Endpoints** (`modules/vpc-endpoints/`) - 프라이빗 AWS 서비스 접근
- **Route 53** (`modules/route53/`) - DNS 서비스
- **VPN** (`modules/vpn/`) - 사이트 간 VPN 연결
- **Transit Gateway** (`modules/transit-gateway/`) - 중앙 집중식 네트워크 허브
- **NLB** (`modules/nlb/`) - Network Load Balancer
- **Bastion Host** (`modules/bastion/`) - 점프 서버
- **Lightsail** (`modules/lightsail/`) - 간단한 가상 서버

### 컴퓨팅 및 컨테이너 (6개)
- **Lambda** (`modules/lambda/`) - 서버리스 함수
- **ECS** (`modules/ecs/`) - 컨테이너 오케스트레이션
- **EKS** (`modules/eks/`) - Kubernetes 서비스
- **Auto Scaling** (`modules/autoscaling/`) - 자동 스케일링
- **Batch** (`modules/batch/`) - 배치 컴퓨팅
- **ECR** (`modules/ecr/`) - 컨테이너 레지스트리

### 데이터베이스 (7개)
- **RDS** (`modules/rds/`) - 관계형 데이터베이스
- **Aurora** (`modules/aurora/`) - 고성능 관계형 데이터베이스
- **DynamoDB** (`modules/dynamodb/`) - NoSQL 데이터베이스
- **ElastiCache** (`modules/elasticache/`) - 인메모리 캐시
- **DocumentDB** (`modules/documentdb/`) - MongoDB 호환 데이터베이스
- **Neptune** (`modules/neptune/`) - 그래프 데이터베이스
- **Redshift** (`modules/redshift/`) - 데이터 웨어하우스

### 스토리지 (3개)
- **S3** (`modules/s3/`) - 객체 스토리지
- **EFS** (`modules/efs/`) - 공유 파일 시스템
- **Glacier** (`modules/glacier/`) - 아카이브 스토리지

### 메시징 및 이벤트 (4개)
- **SNS** (`modules/sns/`) - 알림 서비스
- **SQS** (`modules/sqs/`) - 메시지 큐
- **EventBridge** (`modules/eventbridge/`) - 이벤트 버스
- **MQ** (`modules/mq/`) - 메시지 브로커 (ActiveMQ, RabbitMQ)

### API 및 네트워크 서비스 (4개)
- **API Gateway** (`modules/apigateway/`) - REST API
- **ALB** (`modules/alb/`) - Application Load Balancer
- **CloudFront** (`modules/cloudfront/`) - CDN
- **AppSync** (`modules/appsync/`) - GraphQL API

### 보안 서비스 (14개)
- **IAM** (`modules/iam/`) - 접근 제어
- **Security Groups** (`modules/security-groups/`) - 방화벽
- **GuardDuty** (`modules/guardduty/`) - 위협 탐지
- **Security Hub** (`modules/securityhub/`) - 보안 중앙 관리
- **CloudTrail** (`modules/cloudtrail/`) - API 로깅
- **AWS Config** (`modules/config/`) - 규정 준수
- **Secrets Manager** (`modules/secrets-manager/`) - 비밀 정보 관리
- **SSM Parameter Store** (`modules/ssm/`) - 파라미터 저장소
- **ACM** (`modules/acm/`) - SSL/TLS 인증서
- **WAF** (`modules/waf/`) - Web Application Firewall
- **Shield** (`modules/shield/`) - DDoS 보호
- **KMS** (`modules/kms/`) - 키 관리 서비스
- **Macie** (`modules/macie/`) - 데이터 보안 및 개인정보 보호
- **Inspector** (`modules/inspector/`) - 취약점 평가

### 모니터링 및 로깅 (2개)
- **CloudWatch** (`modules/cloudwatch/`) - 모니터링 및 로깅
- **CloudTrail** (`modules/cloudtrail/`) - API 로깅

### 개발 도구 및 CI/CD (4개)
- **CodeBuild** (`modules/codebuild/`) - 빌드 서비스
- **CodeDeploy** (`modules/codedeploy/`) - 배포 자동화
- **CodePipeline** (`modules/codepipeline/`) - CI/CD 파이프라인
- **Step Functions** (`modules/stepfunctions/`) - 서버리스 워크플로우

### 데이터 분석 (5개)
- **Athena** (`modules/athena/`) - 서버리스 쿼리 서비스
- **Redshift** (`modules/redshift/`) - 데이터 웨어하우스
- **Glue** (`modules/glue/`) - ETL 서비스
- **Kinesis** (`modules/kinesis/`) - 실시간 데이터 스트리밍
- **OpenSearch** (`modules/opensearch/`) - 검색 및 분석 엔진

### 사용자 관리 (1개)
- **Cognito** (`modules/cognito/`) - 사용자 인증 및 관리

### 기타 서비스 (6개)
- **Backup** (`modules/backup/`) - 중앙 집중식 백업
- **Systems Manager** (`modules/systems-manager/`) - 인프라 관리 및 자동화
- **SES** (`modules/ses/`) - 이메일 발송 서비스
- **Transfer Family** (`modules/transfer-family/`) - 파일 전송 서비스 (SFTP)
- **Budget** (`modules/budget/`) - 비용 관리 및 예산
- **WorkSpaces** (`modules/workspaces/`) - 가상 데스크톱
