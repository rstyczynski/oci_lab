output "lab" {
  value = {
    vcn_id            = oci_core_vcn.lab.id
    primary_subnet_id = oci_core_subnet.primary.id
    standby_subnet_id = oci_core_subnet.standby.id
    primary_id        = oci_core_instance.primary.id
    boot_volume_id    = oci_core_instance.primary.boot_volume_id
    volume_group_id   = (var.enable_volume_replication || var.enable_recovery) ? oci_core_volume_group.boot[0].id : null
    replica_id        = (var.enable_volume_replication || var.enable_recovery) && !var.disable_volume_group_replication ? one(oci_core_volume_group.boot[0].volume_group_replicas).volume_group_replica_id : null
    primary_group_id  = var.enable_recovery ? oci_disaster_recovery_dr_protection_group.primary[0].id : null
    standby_group_id  = var.enable_recovery ? oci_disaster_recovery_dr_protection_group.standby[0].id : null
    failover_plan_id  = var.enable_recovery ? oci_disaster_recovery_dr_plan.failover[0].id : null
    zone_id           = one(oci_cloud_guard_security_zone.lab[*].id)
    recipe_id         = one(oci_cloud_guard_security_recipe.lab[*].id)
    bucket_name       = var.enable_recovery ? oci_objectstorage_bucket.logs[0].name : null
    namespace         = var.lab.namespace
  }
}
