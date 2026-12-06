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

run "storage_only_cross_ad_plan" {
  command = plan
  variables {
    enable_volume_replication = true
  }
  assert {
    condition     = length(oci_core_volume_group.boot) == 1 && length(oci_disaster_recovery_dr_protection_group.primary) == 0 && length(oci_disaster_recovery_dr_protection_group.standby) == 0 && length(oci_disaster_recovery_dr_plan.failover) == 0 && length(oci_objectstorage_bucket.logs) == 0
    error_message = "Storage validation must replicate without provisioning FSDR or its bucket."
  }
  assert {
    condition     = one(oci_core_volume_group.boot[0].volume_group_replicas).availability_domain == var.lab.standby_ad && oci_core_volume_group.boot[0].availability_domain == var.lab.primary_ad
    error_message = "Replication must cross the selected availability domains."
  }
}

run "storage_cleanup_keeps_group_and_disables_replication" {
  command = plan
  variables {
    enable_volume_replication        = true
    disable_volume_group_replication = true
  }
  assert {
    condition     = length(oci_core_volume_group.boot) == 1 && oci_core_volume_group.boot[0].volume_group_replicas_deletion && !oci_core_volume_group.boot[0].preserve_volume_replica
    error_message = "Cleanup must keep the group and disable its replicas natively without preserving individual replication."
  }
  assert {
    condition     = output.lab.replica_id == null
    error_message = "Cleanup must not expose a replica that is being deleted."
  }
}
