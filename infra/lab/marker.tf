variable "enable_marker_publisher" {
  description = "Publish exact local marker reports for the E.7 private drill experiment."
  type        = bool
  default     = false
}

locals {
  marker_settings = {
    run_id      = var.lab.run_id
    original_ad = var.lab.primary_ad
    seed        = "${var.lab.run_id}-e7-marker"
    marker_path = "/var/tmp/oci-lab-e3-marker"
    region      = var.lab.region
    namespace   = var.lab.namespace
    bucket      = "${var.lab.run_id}-logs"
  }
  marker_cloud_init = "#cloud-config\n${yamlencode({
    write_files = [
      { path = "/etc/oci-lab-marker.json", permissions = "0600", encoding = "b64", content = base64encode(jsonencode(local.marker_settings)) },
      { path = "/usr/local/lib/oci-lab-marker.py", permissions = "0700", encoding = "b64", content = filebase64("${path.module}/marker_publisher.py") },
      { path = "/usr/local/sbin/oci-lab-marker", permissions = "0700", encoding = "b64", content = filebase64("${path.module}/marker-start.sh") },
      { path = "/etc/systemd/system/oci-lab-marker.service", permissions = "0644", content = "[Unit]\nDescription=Private lab local marker publisher\nAfter=network-online.target\nWants=network-online.target\n[Service]\nType=simple\nExecStart=/usr/local/sbin/oci-lab-marker\nRestart=on-failure\nRestartSec=15\n[Install]\nWantedBy=multi-user.target\n" }
    ]
    runcmd = [["systemctl", "daemon-reload"], ["systemctl", "enable", "--now", "oci-lab-marker.service"]]
  })}"
  marker_policy = "Allow any-user to {OBJECT_CREATE} in compartment id ${var.lab.compartment_id} where all {request.principal.type = 'instance', request.instance.compartment.id = '${var.lab.compartment_id}', target.bucket.name = '${var.lab.run_id}-logs', target.object.name = 'proofs/${var.lab.run_id}/*'}"
}
