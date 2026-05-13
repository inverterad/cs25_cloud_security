#####
##### --- IAM-grupper och policies ---
#####

#
# --- Developer ---
#

resource "aws_iam_group" "developers" {
  name = "developers"
}

resource "aws_iam_policy" "developer_policy" {
  name        = "developer-policy"
  description = "Read access for logs, s3 and ec2. Only write to frontend-app bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadCloudTrailLogs"
        Effect = "Allow"
        Action = [
          "cloudtrail:LookupEvents",
          "cloudtrail:GetTrailStatus",
          "cloudtrail:DescribeTrails"
        ]
        Resource = "*"
      },
      {
        Sid    = "ReadS3Logs"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::cloudfront-logs-unique-bucket",
          "arn:aws:s3:::cloudfront-logs-unique-bucket/*"
        ]
      },
      {
        Sid    = "S3AppReadWrite"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          "arn:aws:s3:::cloudfront-frontend-unique-bucket",
          "arn:aws:s3:::cloudfront-frontend-unique-bucket/*"
        ]
      },
      {
        Sid    = "ReadEC2Status"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeInstanceStatus",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeSubnets",
          "ec2:DescribeVpcs"
        ]
        Resource = "*"
      },
      {
        Sid    = "ReadRDSStatus"
        Effect = "Allow"
        Action = [
          "rds:DescribeDBInstances",
          "rds:DescribeDBSubnetGroups"
        ]
        Resource = "*"
      },
      {
        Sid    = "ReadCloudFrontStatus"
        Effect = "Allow"
        Action = [
          "cloudfront:GetDistribution",
          "cloudfront:ListDistributions"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_group_policy_attachment" "developers" {
  group      = aws_iam_group.developers.name
  policy_arn = aws_iam_policy.developer_policy.arn
}

#
# --- Administrator ---
#

# Breda rättigheter, här gäller det att vara noga med vem som får tillgång till ett konto i den här gruppen.

resource "aws_iam_group" "administrators" {
  name = "administrators"
}

resource "aws_iam_group_policy_attachment" "administrators" {
  group      = aws_iam_group.administrators.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
