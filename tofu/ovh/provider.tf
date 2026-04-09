# tofu init -backend-config=/bkp/tofu/backend.hcl
# tofu plan -var-file=/bkp/tofu/ovh/terraform.tfvars

terraform {
  required_version = "~> 1.11"
  required_providers {
    ovh = {
      source  = "ovh/ovh"
      version = "~> 2.12"
    }
  }

  backend "s3" {
    key = "state/ovh/opentofu.tfstate"
  }
}

provider "ovh" {
  endpoint           = "ovh-eu"
  application_key    = var.application_key
  application_secret = var.application_secret
  consumer_key       = var.consumer_key
}
