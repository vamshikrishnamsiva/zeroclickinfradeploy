terraform {
  backend "s3" {
    bucket       = "terraform-remote-state-17122026"
    key          = "terraform-remote-state/dev/terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}
