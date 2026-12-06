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

run "recovery_topology" {
  command = apply
  variables {
    enable_recovery = true
  }
  override_data {
    target = data.oci_core_vnic_attachments.primary[0]
    values = { vnic_attachments = [{ vnic_id = "fixture-source-vnic" }] }
  }
  assert {
    condition     = length(oci_disaster_recovery_dr_protection_group.primary) == 1 && length(oci_disaster_recovery_dr_protection_group.standby) == 1 && length(oci_disaster_recovery_dr_plan.failover) == 1
    error_message = "Recovery requires two groups and one Failover plan."
  }
  assert {
    condition     = one(oci_disaster_recovery_dr_protection_group.primary[0].association).peer_region == var.lab.region
    error_message = "Peers must remain in the approved region."
  }
  assert {
    condition     = one([for member in oci_disaster_recovery_dr_protection_group.primary[0].members : member if member.member_type == "COMPUTE_INSTANCE_MOVABLE"]).destination_availability_domain == var.lab.standby_ad
    error_message = "Moving compute must explicitly target the standby AD."
  }
  assert {
    condition     = one(one([for member in oci_disaster_recovery_dr_protection_group.primary[0].members : member if member.member_type == "COMPUTE_INSTANCE_MOVABLE"]).vnic_mappings).source_vnic_id == "fixture-source-vnic"
    error_message = "Map the actual source VNIC."
  }
  assert {
    condition     = one(one([for member in oci_disaster_recovery_dr_protection_group.primary[0].members : member if member.member_type == "COMPUTE_INSTANCE_MOVABLE"]).vnic_mappings).destination_subnet_id == oci_core_subnet.standby.id && one(oci_disaster_recovery_dr_protection_group.primary[0].association).peer_id == oci_disaster_recovery_dr_protection_group.standby[0].id
    error_message = "Map the private standby subnet and exact peer."
  }
  assert {
    condition     = oci_disaster_recovery_dr_plan.failover[0].type == "FAILOVER" && oci_objectstorage_bucket.logs[0].access_type == "NoPublicAccess" && one(oci_core_volume_group.boot[0].volume_group_replicas).availability_domain == var.lab.standby_ad
    error_message = "Use native Failover, private logs and standby replication."
  }
}
run "recovery_default_off" {
  command = plan
  assert {
    condition     = length(oci_disaster_recovery_dr_protection_group.primary) == 0 && length(oci_disaster_recovery_dr_protection_group.standby) == 0 && length(oci_disaster_recovery_dr_plan.failover) == 0 && length(oci_core_volume_group.boot) == 0 && length(oci_objectstorage_bucket.logs) == 0
    error_message = "Default landing zone must not activate recovery."
  }
}

run "marker_publisher_opt_in" {
  command = plan
  variables {
    enable_marker_publisher = true
  }
  assert {
    condition     = length(oci_identity_policy.agent.statements) == 2 && strcontains(oci_identity_policy.agent.statements[1], "{OBJECT_CREATE}") && !strcontains(oci_identity_policy.agent.statements[1], "OBJECT_READ") && strcontains(oci_identity_policy.agent.statements[1], "proofs/${var.lab.run_id}/*")
    error_message = "Guest publisher may only create proof objects in its run scope."
  }
  assert {
    condition     = strcontains(base64decode(oci_core_instance.primary.metadata.user_data), "/etc/systemd/system/oci-lab-marker.service") && strcontains(base64decode(oci_core_instance.primary.metadata.user_data), "/etc/oci-lab-marker.json")
    error_message = "Publisher and settings must be installed before the protected boot."
  }
}
