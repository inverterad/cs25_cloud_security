# Säkerhet i Moln- och Virtuella Tjänster

Här har jag samlat Terraform-kod och skärmdumpar på en miljö jag skapat för kursen Säkerhet i moln- och virtuella tjänster på Frans Schartaus Handelsinstitut.

# Diagram på miljön

![Diagram](Diagram_med_bakgrund_080526.drawio.png)

# Terraform-kod

\# | Kodblock | Beskrivning
-|-|-
1 | [Providers](./Projektkod/providers.tf) | EU-North-1 för miljön och US-East-1 för WAF
2 | [VPC](./Projektkod/vpc.tf) | Det mesta när det kommer till vårt nätverk
3 | [Security Groups](./Projektkod/security_groups.tf) | Reglerna för vår miljö, likt en brandvägg
4 | [EC2](./Projektkod/ec2.tf) | Våra virtuella maskiner för beräkningar
5 | [Endpoints](./Projektkod/endpoints.tf) | SSM och S3 Gateway
6 | [s3 Buckets](./Projektkod/s3.tf) | Ostrukturerad lagring
7 | [ALB och Target Groups](./Projektkod/alb.tf) | Application Load Balancer och det som hör till
8 | [CloudFront](./Projektkod/cloudfront.tf) | Vår proxy för frontend och annat smått och gott
9 | [WAF](./Projektkod/waf.tf) | Web Application Firewall
10 | [RDS](./Projektkod/rds.tf) | Databas - strukturerad och känslig data
11 | [Loggning](./Projektkod/logging.tf) | CloudTrail och VPC Flow Logs
12 | [IAM](./Projektkod/iam.tf) | Roller och användargrupper

# Skärmdumpar

Lite bildbevis på min miljö i AWS egna konsol efter den är uppsatt med Terraform.

## Nätverk
![VPC](<Screenshots/01 - VPC - Skärmbild 2026-05-13 100707.png>)
![Subnets](<Screenshots/02 - Subnets - Skärmbild 2026-05-13 100845.png>)
![Route tables](<Screenshots/03 - Route tables - Skärmbild 2026-05-13 100926.png>)
![Nat gateways](<Screenshots/14 - NAT Gateways - Skärmbild 2026-05-13 102528.png>)

## Security Groups
![Security groups](<Screenshots/04 - Security Groups - Skärmbild 2026-05-13 101100.png>)
![Example inbound rules](<Screenshots/04.01 - Security Group inbound example - Skärmbild 2026-05-13 102805.png>)
![Example outbound rules](<Screenshots/04.02 - Security Group outbound example - Skärmbild 2026-05-13 102805.png>)

## EC2
![EC2](<Screenshots/05 - EC2 - Skärmbild 2026-05-13 101138.png>)

## Endpoints
![Endpoints](<Screenshots/06 - Endpoints - Skärmbild 2026-05-13 101219.png>)
![Fleet manager](<Screenshots/16 - Fleet Manager - Skärmbild 2026-05-13 103504.png>)

## Buckets
![Buckets](<Screenshots/07 - Buckets - Skärmbild 2026-05-13 101257.png>)

## Application Load Balancer
![ALB](<Screenshots/08 - ALB - Skärmbild 2026-05-13 101342.png>)
![Target groups](<Screenshots/08.5 - Target Groups - Skärmbild 2026-05-13 102602.png>)

## CloudFront och WAF
![CloudFront](<Screenshots/09 - CloudFront - Skärmbild 2026-05-13 101418.png>)
![WAF](<Screenshots/10 - WAF - Skärmbild 2026-05-13 101725.png>)

## Relational Database
![RDS](<Screenshots/11 - RDS - Skärmbild 2026-05-13 102156.png>)

## Logging
![CloudTrail](<Screenshots/12 - CloudTrail - Skärmbild 2026-05-13 102244.png>)
![VPC flow logs](<Screenshots/13 - VPC Flow Logs - Skärmbild 2026-05-13 102455.png>)

## IAM
![IAM user groups](<Screenshots/15 - IAM user groups - Skärmbild 2026-05-13 103259.png>)
![IAM example](<Screenshots/15.5 - IAM Policy example - Skärmbild 2026-05-13 103344.png>)
![IAM backend role](<Screenshots/17 - IAM Backend Role - Skärmbild 2026-05-13 103615.png>)