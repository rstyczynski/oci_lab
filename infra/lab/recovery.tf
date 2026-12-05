# E.2 storage replication is independent of the deferred E.3 FSDR prototype.
data "oci_core_vnic_attachments" "primary" {
  count          = var.enable_recovery ? 1 : 0
  compartment_id = var.lab.compartment_id
  instance_id    = oci_core_instance.primary.id
}

resource "oci_core_volume_group" "boot" {
  count               = (var.enable_volume_replication || var.enable_recovery) ? 1 : 0
  compartment_id      = var.lab.compartment_id
  availability_domain = var.lab.primary_ad
  display_name        = format("%s-boot", var.lab.run_id)
  freeform_tags       = local.tags
  source_details {
    type       = "volumeIds"
    volume_ids = [oci_core_instance.primary.boot_volume_id]
  }
  volume_group_replicas_deletion = var.disable_volume_group_replication ? true : null
  preserve_volume_replica        = var.disable_volume_group_replication ? false : null
  dynamic "volume_group_replicas" {
    for_each = var.disable_volume_group_replication ? [] : [1]
    content {
      availability_domain = var.lab.standby_ad
      display_name        = format("%s-replica", var.lab.run_id)
    }
  }
}

resource "oci_objectstorage_bucket" "logs" {
  count          = var.enable_recovery ? 1 : 0
  compartment_id = var.lab.compartment_id
  namespace      = var.lab.namespace
  name           = format("%s-logs", var.lab.run_id)
  access_type    = "NoPublicAccess"
  freeform_tags  = local.tags
  depends_on     = [oci_cloud_guard_security_zone.lab]
}

resource "oci_disaster_recovery_dr_protection_group" "primary" {
  count          = var.enable_recovery ? 1 : 0
  compartment_id = var.lab.compartment_id
  display_name   = format("%s-primary", var.lab.run_id)
  freeform_tags  = local.tags
  log_location {
    bucket    = oci_objectstorage_bucket.logs[0].name
    namespace = oci_objectstorage_bucket.logs[0].namespace
  }
  association {
    role        = "PRIMARY"
    peer_id     = oci_disaster_recovery_dr_protection_group.standby[0].id
    peer_region = var.lab.region
  }
  members {
    member_type = "VOLUME_GROUP"
    member_id   = oci_core_volume_group.boot[0].id
  }
  members {
    member_type                     = "COMPUTE_INSTANCE_MOVABLE"
    destination_availability_domain = var.lab.standby_ad
    member_id                       = oci_core_instance.primary.id
    destination_compartment_id      = var.lab.compartment_id
    vnic_mappings {
      source_vnic_id        = one(data.oci_core_vnic_attachments.primary[0].vnic_attachments).vnic_id
      destination_subnet_id = oci_core_subnet.standby.id
    }
  }
}

resource "oci_disaster_recovery_dr_protection_group" "standby" {
  count          = var.enable_recovery ? 1 : 0
  compartment_id = var.lab.compartment_id
  display_name   = format("%s-standby", var.lab.run_id)
  freeform_tags  = local.tags
  log_location {
    bucket    = oci_objectstorage_bucket.logs[0].name
    namespace = oci_objectstorage_bucket.logs[0].namespace
  }
}

resource "oci_disaster_recovery_dr_plan" "failover" {
  count                  = var.enable_recovery ? 1 : 0
  dr_protection_group_id = oci_disaster_recovery_dr_protection_group.standby[0].id
  type                   = "FAILOVER"
  display_name           = format("%s-failover", var.lab.run_id)
  freeform_tags          = local.tags
  depends_on             = [oci_disaster_recovery_dr_protection_group.primary]
}
