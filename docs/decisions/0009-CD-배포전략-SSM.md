# CD 배포 전략: S3 + SSM Send-Command

- **날짜**: 2026-12-03
- **상태**: 승인
- **결정자**: yezanee

## 맥락

GitHub Actions CD 파이프라인에서 Private Subnet EC2에 배포할 방법을 결정해야 했다.
EC2에 Public IP가 없고 SSH 접근이 불가하므로, AWS 내부 채널을 통한 배포 방식이 필요했다.
처음에는 CodeDeploy를 선택했으나, 프리티어 계정에서 CodeDeploy 서비스 구독이 불가하여 SSM으로 전환했다.

## 결정

**S3 + SSM Send-Command**를 사용하여 배포한다.

- CI 워크플로우 성공 시에만 CD 실행 (workflow_run + conclusion == 'success')
- GitHub Actions에서 JAR을 S3에 업로드
- SSM Send-Command로 EC2에서 S3 다운로드 + systemctl restart 실행
- 배포 결과는 SSM GetCommandInvocation으로 확인하고, 실패 시 워크플로우를 중단한다

## 대안

- **CodeDeploy**: Rolling/Blue-Green 배포, 자동 롤백을 지원하지만 프리티어 계정에서 사용 불가
- **EC2에서 직접 GitHub 다운로드**: NAT Gateway 경유로 S3 대비 느리고 비용 발생

## IAM Role 분리

GitHub Actions OIDC 인증을 위해 역할을 두 개로 분리한다.

- **github-deploy-role**: CD 워크플로우 전용. S3 PutObject/GetObject + SSM SendCommand/GetCommandInvocation 권한만 보유
- **github-infra-role**: Infra 워크플로우 전용. Terraform plan/apply에 필요한 광범위한 인프라 관리 권한 보유

## 결과

- CodeDeploy 대비 구성이 단순하다 (appspec.yml, Agent 불필요)
- 프리티어 계정에서 추가 비용 없이 사용 가능
- 자동 롤백은 지원되지 않으므로 수동 대응 필요
- 다중 서버 확장 시 CodeDeploy 전환을 재검토해야 한다
