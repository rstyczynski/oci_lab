provider "oci" {
  auth                = "APIKey"
  config_file_profile = var.oci_profile
  region              = var.lab.region
}

provider "oci" {
  alias               = "cloud_guard"
  auth                = "APIKey"
  config_file_profile = var.oci_profile
  region              = var.lab.reporting_region
}

locals {
  tags = { "oci-lab-e1-run" = var.lab.run_id }
}

resource "oci_cloud_guard_security_recipe" "lab" {
  count             = var.create_security_zone ? 1 : 0
  provider          = oci.cloud_guard
  compartment_id    = var.lab.compartment_id
  display_name      = format("%s-recipe", var.lab.run_id)
  security_policies = toset(values(var.lab.security_policy_ids))
  freeform_tags     = local.tags
}

resource "oci_cloud_guard_security_zone" "lab" {
  count                               = var.create_security_zone ? 1 : 0
  provider                            = oci.cloud_guard
  compartment_id                      = var.lab.compartment_id
  display_name                        = format("%s-zone", var.lab.run_id)
  security_zone_recipe_id             = oci_cloud_guard_security_recipe.lab[0].id
  is_inheritance_after_delete_enabled = true
  freeform_tags                       = local.tags
}

resource "oci_core_vcn" "lab" {
  compartment_id = var.lab.compartment_id
  cidr_blocks    = [var.lab.vcn_cidr]
  is_ipv6enabled = false
  display_name   = format("%s-vcn", var.lab.run_id)
  freeform_tags  = local.tags
  depends_on     = [oci_cloud_guard_security_zone.lab]
}

resource "oci_core_service_gateway" "lab" {
  compartment_id = var.lab.compartment_id
  vcn_id         = oci_core_vcn.lab.id
  display_name   = format("%s-services", var.lab.run_id)
  freeform_tags  = local.tags
  services {
    service_id = var.lab.service_id
  }
}

resource "oci_core_route_table" "private" {
  compartment_id = var.lab.compartment_id
  vcn_id         = oci_core_vcn.lab.id
  display_name   = format("%s-private", var.lab.run_id)
  freeform_tags  = local.tags
  route_rules {
    destination       = var.lab.service_cidr
    destination_type  = "SERVICE_CIDR_BLOCK"
    network_entity_id = oci_core_service_gateway.lab.id
  }
}

resource "oci_core_security_list" "agent" {
  compartment_id = var.lab.compartment_id
  vcn_id         = oci_core_vcn.lab.id
  display_name   = format("%s-agent", var.lab.run_id)
  freeform_tags  = local.tags
  egress_security_rules {
    protocol         = "6"
    destination      = var.lab.service_cidr
    destination_type = "SERVICE_CIDR_BLOCK"
    stateless        = false
    tcp_options {
      min = 443
      max = 443
    }
  }
}

locals {
  agent_policy = format("Allow any-user to use instance-agent-command-execution-family in compartment id %s where all {request.instance.compartment.id = '%s', request.instance.id = target.instance.id}", var.lab.compartment_id, var.lab.compartment_id)
}

resource "oci_identity_policy" "agent" {
  compartment_id = var.lab.compartment_id
  name           = format("%s-agent", var.lab.run_id)
  description    = "Allow disposable lab instances to execute their own commands"
  statements     = concat([local.agent_policy], var.enable_marker_publisher ? [local.marker_policy] : [])
  freeform_tags  = local.tags
}

resource "oci_core_subnet" "primary" {
  compartment_id             = var.lab.compartment_id
  availability_domain        = var.lab.primary_ad
  cidr_block                 = var.lab.primary_cidr
  vcn_id                     = oci_core_vcn.lab.id
  display_name               = format("%s-primary", var.lab.run_id)
  prohibit_public_ip_on_vnic = true
  route_table_id             = oci_core_route_table.private.id
  security_list_ids          = [oci_core_security_list.agent.id]
  freeform_tags              = local.tags
}

resource "oci_core_subnet" "standby" {
  compartment_id             = var.lab.compartment_id
  availability_domain        = var.lab.standby_ad
  cidr_block                 = var.lab.standby_cidr
  vcn_id                     = oci_core_vcn.lab.id
  display_name               = format("%s-standby", var.lab.run_id)
  prohibit_public_ip_on_vnic = true
  route_table_id             = oci_core_route_table.private.id
  security_list_ids          = [oci_core_security_list.agent.id]
  freeform_tags              = local.tags
}

resource "oci_core_instance" "primary" {
  metadata            = var.enable_marker_publisher ? { user_data = base64encode(local.marker_cloud_init) } : {}
  compartment_id      = var.lab.compartment_id
  availability_domain = var.lab.primary_ad
  display_name        = format("%s-primary", var.lab.run_id)
  shape               = var.lab.shape
  freeform_tags       = local.tags

  shape_config {
    ocpus         = var.lab.ocpus
    memory_in_gbs = var.lab.memory_in_gbs
  }
  source_details {
    source_type = "image"
    source_id   = var.lab.image_id
  }
  create_vnic_details {
    subnet_id        = oci_core_subnet.primary.id
    assign_public_ip = var.public_workload
  }
  agent_config {
    are_all_plugins_disabled = false
    plugins_config {
      name          = "Compute Instance Run Command"
      desired_state = "ENABLED"
    }
  }
  depends_on = [oci_identity_policy.agent]
}
