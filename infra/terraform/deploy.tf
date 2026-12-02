# ──────────────────────────────────────
# S3 Bucket (배포 아티팩트)
# ──────────────────────────────────────

resource "aws_s3_bucket" "deploy" {
  bucket = "${local.name_prefix}-deploy"

  tags = local.common_tags
}

resource "aws_s3_bucket_lifecycle_configuration" "deploy" {
  bucket = aws_s3_bucket.deploy.id

  rule {
    id     = "cleanup-old-artifacts"
    status = "Enabled"

    filter {}

    expiration {
      days = 30
    }
  }
}
