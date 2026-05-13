# Jag behöver lägga till olika providers. Huvudsakligen eu-north-1 där vi ska ha allt, men även us-east-1 för WAF. Terraform kommer klaga om jag inte har ett alias på us-east-1

provider "aws" {
  region = "eu-north-1"
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}