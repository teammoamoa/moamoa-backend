# AWS 인프라 Terraform 설계 및 구현

- **날짜**: 2026-12-03
- **작업자**: yezanee + Claude

## 작업 목표

모아모아 백엔드를 AWS에 배포하기 위한 인프라를 Terraform으로 설계하고 코드를 작성한다.

## 대화 요약

### 주요 요청과 결과

- 요청: Terraform으로 AWS 인프라 설계. Public IP 없이 Private IP만 개방, 통로는 NAT Gateway + CloudFront, 단일 AZ/단일 서버
- 결과: `infra/terraform/` 디렉토리에 11개 파일 생성, `terraform validate` 및 `terraform plan` 성공

### 발생한 이슈

- **CloudFront + ALB 구조 제안에 대한 사용자 피드백**: 초기 설계에서 ALB를 포함했으나, 사용자가 CloudFront VPC Origins(2024.11 출시) 기능을 언급. ALB 없이 CloudFront가 private EC2에 직접 연결 가능. ALB 제거로 월 ~$18 절약
- **이슈 템플릿 미준수**: `/issue` 스킬로 이슈를 생성했으나 `.github/ISSUE_TEMPLATE/` 의 yml 템플릿 형식을 따르지 않음. feature.yml 템플릿에 맞춰 본문 수정
- **이슈 타입 혼동**: 처음 `chore`로 분류했으나 인프라 구성은 `feat`이 적절. 제목과 본문 수정
- **em dash 사용**: 문서와 이슈에 em dash(`—`)를 사용했으나 사용자가 이 기호를 싫어함. 모든 문서에서 제거하고 메모리에 저장
- **AWS 자격증명 노출**: 사용자가 Access Key/Secret Key를 채팅에 붙여넣음. 즉시 키 삭제 및 재생성 안내
- **Terraform CLI 설치**: `brew install terraform`이 실패. Hashicorp 라이선스 변경으로 `brew install hashicorp/tap/terraform`으로 설치 필요

### AI가 제안한 선택지와 결정

- 선택지: AWS 리전 (서울 vs 기타) → 결정: ap-northeast-2 (서울)
- 선택지: Health check (Actuator 추가 vs 커스텀 vs 나중에) → 결정: 인프라만 먼저 구현
- 선택지: EC2 접속 방식 (SSM vs SSH) → 결정: SSM Session Manager
- 선택지: NAT 방식 (Gateway $35 vs Instance $4 vs VPC Endpoint) → 결정: NAT Gateway
- 선택지: DynamoDB state lock (사용 vs 제거) → 결정: 제거 (혼자 작업)
- 선택지: 변수 정리 (하드코딩 vs 유지) → 결정: 변수 유지 (향후 다중 환경 가능성)
- 선택지: Terraform backend (S3 vs local) → 결정: S3
- (결정 기록 생성 여부: Y, `docs/decisions/0008-인프라-아키텍처.md`)

## 생성된 파일

### 인프라 코드 (`infra/terraform/`)
- `backend.tf`, `provider.tf`, `variables.tf`, `locals.tf`
- `vpc.tf`, `security_groups.tf`, `rds.tf`, `ec2.tf`, `user_data.sh`
- `cloudfront.tf`, `outputs.tf`, `terraform.tfvars`, `secrets.tfvars`

### 문서
- `docs/decisions/0008-인프라-아키텍처.md` (결정 기록)
- `docs/plan/0001-AWS-인프라-Terraform.md` (작업 계획서)

### 기타
- `.gitignore`에 Terraform 항목 추가
- GitHub 이슈 #8 생성 (`feat: AWS 인프라 Terraform 구성`)
- S3 버킷 `moamoa-terraform-state` 생성 (버전 관리 활성화)

## 다음에 할 일

- [ ] `terraform apply -var-file=secrets.tfvars` 실행 (실제 AWS 리소스 생성, 월 ~$71)
- [ ] EC2에 Spring Boot JAR 배포 방법 결정 (수동 / CodeDeploy / GitHub Actions)
- [ ] CloudFront URL로 API 동작 확인
- [ ] SSM Session Manager로 EC2 접속 테스트
- [ ] (향후) 커스텀 도메인 + ACM 인증서, CI/CD, CloudWatch 모니터링

## 메모

- `secrets.tfvars`는 `.gitignore`에 포함되어 커밋되지 않음. DB 비밀번호가 들어있으므로 안전하게 관리 필요
- CloudFront VPC Origins는 AWS provider `~> 5.83` 이상 필요 (현재 v5.100.0 설치됨)
- RDS 서브넷 그룹은 2개 AZ의 서브넷이 필수이므로 ap-northeast-2c에 빈 서브넷을 추가함
- VPC에 Internet Gateway는 VPC Origin의 필수 요건이지만 실제 라우팅에는 사용되지 않음