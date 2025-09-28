#!/bin/bash
# ... (기존의 패키지 설치, git clone, 배포 스크립트 실행 부분) ...

# === CloudWatch Agent 설치 및 실행 추가 ===
# 1. 에이전트 설치
yum install -y amazon-cloudwatch-agent

# 2. 에이전트 설정 파일 생성 (SSM 대신 Here Document 사용)
tee /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json > /dev/null <<'EOF'
{
  "agent": {
    "run_as_user": "root"
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/nginx/simple-showcase-backend.access.log",
            "log_group_name": "/simple-showcase/nginx/access.log",
            "log_stream_name": "{instance_id}",
            "timestamp_format": "%d/%b/%Y:%H:%M:%S %z"
          },
          {
            "file_path": "/var/log/nginx/simple-showcase-backend.error.log",
            "log_group_name": "/simple-showcase/nginx/error.log",
            "log_stream_name": "{instance_id}",
            "timestamp_format": "%d/%b/%Y:%H:%M:%S %z"
          }
        ]
      }
    }
  }
}
EOF

# 3. 에이전트 실행
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json -s