terraform {
  required_version = "= 1.16.1"

  backend "local" {}

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = "= 9.15.0"
    }
  }
}
