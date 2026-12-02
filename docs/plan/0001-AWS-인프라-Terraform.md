# AWS 인프라 Terraform 구성 작업 계획

- **날짜**: 2026-12-03
- **상태**: 승인
- **관련 이슈**: #8
- **관련 결정**: docs/decisions/0008-인프라-아키텍처.md

## 목표

Terraform으로 AWS 인프라를 구성하여 모아모아 백엔드를 배포 가능한 상태로 만든다.

## 아키텍처

```
Internet
   │
   ▼
CloudFront (HTTPS → HTTP)
   │  VPC Origin (managed ENI)
   │
┌──┼─────────────────────── VPC 10.0.0.0/16 ───────────────────────┐
│  │                                                                 │
│  │  Public Subnet 10.0.1.0/24 (ap-northeast-2a)                  │
│  │  ┌────────────┐  ┌──────────┐                                  │
│  │  │ NAT Gateway│  │ IGW      │ ← VPC Origin 요건 (라우팅 아님)  │
│  │  │ + EIP      │  └──────────┘                                  │
│  │  └────────────┘                                                │
│  │                                                                 │
│  │  Private Subnet 10.0.10.0/24 (ap-northeast-2a)                │
│  │  ┌────────────┐  ┌────────────────┐                            │
│  └─▶│ CF managed │  │ EC2 (Java 17)  │ → outbound via NAT        │
│     │ ENI        │─▶│ No public IP   │                            │
│     └────────────┘  └───────┬────────┘                            │
│                             │ port 3306                            │
│                      ┌──────▼─────────┐                            │
│                      │ RDS MySQL      │                            │
│                      │ (private)      │                            │
│                      └────────────────┘                            │
│                                                                    │
│  Private Subnet 10.0.11.0/24 (ap-northeast-2c) ← RDS 서브넷 그룹 │
└────────────────────────────────────────────────────────────────────┘
```

## 사전 조건

- [x] 인프라 아키텍처 결정 완료 (docs/decisions/0008-인프라-아키텍처.md)
- [ ] AWS 계정 및 IAM 사용자 준비
- [ ] Terraform CLI 설치
- [ ] S3 버킷 수동 생성 (`moamoa-terraform-state`)

## 디렉토리 구조

```
infra/terraform/
├── backend.tf           # S3 원격 상태 저장소
├── provider.tf          # AWS provider (~> 5.83)
├── variables.tf         # 입력 변수
├── locals.tf            # 공통 태그, 네이밍
├── vpc.tf               # VPC, 서브넷, IGW, NAT, 라우트 테이블
├── security_groups.tf   # 보안 그룹 (EC2 / RDS)
├── ec2.tf               # EC2, IAM Role (SSM), User Data
├── rds.tf               # RDS MySQL, 서브넷 그룹, 파라미터 그룹
├── cloudfront.tf        # CloudFront VPC Origin + Distribution
├── outputs.tf           # 출력값
├── terraform.tfvars     # 기본값 (git 추적, 비밀 없음)
└── secrets.tfvars       # DB 비밀번호 등 (.gitignore)
```

## 작업 순서

1. [ ] `.gitignore`에 Terraform 관련 항목 추가
2. [ ] `backend.tf`, `provider.tf`, `variables.tf`, `locals.tf` 작성
3. [ ] `vpc.tf`: VPC, 서브넷 3개, IGW, NAT Gateway, 라우트 테이블
4. [ ] `security_groups.tf`: EC2 SG (CloudFront prefix list), RDS SG (EC2만)
5. [ ] `rds.tf`: 서브넷 그룹, 파라미터 그룹, RDS 인스턴스
6. [ ] `ec2.tf`: IAM Role (SSM), AMI 조회, EC2 인스턴스 + User Data
7. [ ] `cloudfront.tf`: VPC Origin + Distribution (CachingDisabled)
8. [ ] `outputs.tf`, `terraform.tfvars` 작성

## 주요 설계 포인트

### 보안 그룹 (2개)

| SG | Ingress | Egress |
|----|---------|--------|
| EC2 | 8080 from CloudFront prefix list | 80/443 to 0.0.0.0/0, 3306 to RDS SG |
| RDS | 3306 from EC2 SG | (없음) |

### EC2 접속

- SSM Session Manager 사용 (SSH 불필요, port 22 미개방)
- IAM Role에 `AmazonSSMManagedInstanceCore` 정책 부착

### CloudFront VPC Origin

- `aws_cloudfront_vpc_origin` 리소스로 managed ENI 생성
- EC2 private DNS를 origin domain으로 지정
- CachingDisabled 정책 (REST API용)

## 검증 기준

- [ ] `terraform validate` 통과
- [ ] `terraform plan` 정상 출력
- [ ] 리소스 의존 관계 올바름

## 예상 월 비용

| 리소스 | 비용 |
|--------|------|
| EC2 t3.small | ~$19 |
| RDS db.t3.micro | ~$16 |
| NAT Gateway | ~$35 |
| CloudFront | ~$1 |
| **합계** | **~$71/월** |

## 메모

- AWS provider 버전 `~> 5.83` 이상 필요 (CloudFront VPC Origins 지원)
- RDS 서브넷 그룹은 2개 AZ의 서브넷이 필수 → ap-northeast-2c에 빈 서브넷 추가
- VPC에 Internet Gateway 필요 (VPC Origin 필수 요건, 라우팅에는 미사용)
- `secrets.tfvars`는 반드시 `.gitignore`에 추가
