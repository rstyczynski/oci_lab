mock_provider "oci" {}
mock_provider "oci" {
  alias = "cloud_guard"
}

variables {
  oci_profile = "test-profile"
  lab = {
    compartment_id   = "ocid1.compartment.oc1..child"
    region           = "eu-frankfurt-1"
    reporting_region = "eu-frankfurt-1"
    primary_ad       = "fixture:EU-FRANKFURT-1-AD-1"
    standby_ad       = "fixture:EU-FRANKFURT-1-AD-2"
    run_id           = "e1-000000000000000000000001"
    shape            = "VM.Standard.E5.Flex"
    ocpus            = 1
    memory_in_gbs    = 8
    image_id         = "ocid1.image.oc1.eu-frankfurt-1.example"
    vcn_cidr         = "10.10.0.0/24"
    primary_cidr     = "10.10.0.0/27"
    standby_cidr     = "10.10.0.32/27"
    service_id       = "ocid1.service.oc1.eu-frankfurt-1.example"
    service_cidr     = "all-fra-services-in-oracle-services-network"
    namespace        = "fixture"
    security_policy_ids = {
      deny_db_instance_public_access                  = "deny_db"
      deny_public_exposure_of_security_zone_instances = "deny_instance"
      deny_public_load_balancer                       = "deny_lb"
      deny_public_subnets                             = "deny_subnet"
    }
  }
}

run "private_cross_ad_plan" {
  command = plan

  assert {
    condition     = oci_core_subnet.primary.prohibit_public_ip_on_vnic && oci_core_subnet.standby.prohibit_public_ip_on_vnic && !oci_core_instance.primary.create_vnic_details[0].assign_public_ip
    error_message = "E.1 workload networking must be private."
  }
  assert {
    condition     = oci_cloud_guard_security_zone.lab[0].compartment_id == var.lab.compartment_id && contains(oci_cloud_guard_security_recipe.lab[0].security_policies, var.lab.security_policy_ids.deny_public_exposure_of_security_zone_instances)
    error_message = "The child Security Zone recipe must contain the compute public-exposure policy."
  }
  assert {
    condition     = oci_core_subnet.primary.availability_domain == var.lab.primary_ad && oci_core_subnet.standby.availability_domain == var.lab.standby_ad
    error_message = "Private workload subnets must land in the declared ADs."
  }
  assert {
    condition     = length(oci_core_volume_group.boot) == 0 && length(oci_disaster_recovery_dr_protection_group.primary) == 0 && length(oci_disaster_recovery_dr_protection_group.standby) == 0 && length(oci_disaster_recovery_dr_plan.failover) == 0 && length(oci_objectstorage_bucket.logs) == 0
    error_message = "The E.1 landing zone must provision zero recovery resources."
  }
}

run "reject_same_ad" {
  command = plan
  variables {
    lab = merge(var.lab, { standby_ad = var.lab.primary_ad })
  }
  expect_failures = [var.lab]
}

run "reject_public_workload" {
  command = plan
  variables {
    public_workload = true
  }
  expect_failures = [var.public_workload]
}

run "reject_missing_compute_exposure_policy" {
  command = plan
  variables {
    lab = merge(var.lab, {
      security_policy_ids = {
        for name, id in var.lab.security_policy_ids : name => id
        if name != "deny_public_exposure_of_security_zone_instances"
      }
    })
  }
  expect_failures = [var.lab]
}


run "preserve_existing_zone" {
  command = plan
  variables {
    create_security_zone = false
  }
  assert {
    condition     = length(oci_cloud_guard_security_zone.lab) == 0 && length(oci_cloud_guard_security_recipe.lab) == 0
    error_message = "The existing zone and recipe must stay outside the run's Terraform state."
  }
  assert {
    condition     = !oci_core_instance.primary.create_vnic_details[0].assign_public_ip && oci_core_subnet.primary.prohibit_public_ip_on_vnic
    error_message = "An existing zone must not change the private VM or subnet settings."
  }
}
