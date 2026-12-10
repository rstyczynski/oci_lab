terraform {
  required_version = ">= 1.4"
}

variable "compartment_id" {
  type        = string
  description = "OCID of the compartment containing the approved sender."
}

variable "sender" {
  type        = string
  description = "Approved OCI Email Delivery sender address."
}

variable "recipient" {
  type        = string
  description = "Email address that will receive the test."
}

locals {
  exercise_url = "https://github.com/rstyczynski/oci_lab/blob/codex/e12-html-email/progress/E.12/sprint_E.12_walkthrough.md"
  exercise_raw = "https://raw.githubusercontent.com/rstyczynski/oci_lab/refs/heads/codex/e12-html-email/progress/E.12/sprint_E.12_walkthrough.md"
  welcome_gif  = "https://raw.githubusercontent.com/rstyczynski/oci_lab/refs/heads/codex/e12-html-email/infra/examples/html-email/welcome.gif"
}

resource "terraform_data" "html_email" {
  provisioner "local-exec" {
    command = "oci email-data-plane email-submitted-response submit-email --from-json \"$EMAIL_REQUEST\""

    environment = {
      EMAIL_REQUEST = jsonencode({
        sender = {
          compartmentId = var.compartment_id
          senderAddress = { email = var.sender }
        }
        recipients = { to = [{ email = var.recipient }] }
        subject    = "OCI Terraform HTML email exercise | Sprint E.12"
        bodyHtml   = <<-HTML
          <h1>OCI Email Delivery</h1>
          <p><img src="${local.welcome_gif}" width="240" height="96" alt="An envelope with a delivery check mark" style="display:block;max-width:100%;height:auto;border:0"></p>
          <p>Sent by <strong>Terraform</strong>. Sprint E.12 shows how to send an HTML email through the OCI Email Delivery HTTPS API and verify that the formatting survives delivery.</p>
          <ol>
            <li>Use Terraform 1.4 or newer and an authenticated OCI CLI. Select the region and compartment of a DKIM-enabled approved sender.</li>
            <li>Open the exercise guide and set the sender inputs. Run <code>terraform init</code>, then <code>terraform apply -var='recipient=recipient@example.com'</code> with the intended recipient.</li>
            <li>Record the OCI envelope ID. Verify that the recipient receives the message and sees this heading and the bold Terraform text.</li>
          </ol>
          <p>The guide links the RUP Strikes Back sprint setup, the Terraform example, and the integration evidence.</p>
          <p><a href="${local.exercise_url}">Open the Sprint E.12 exercise guide on GitHub</a> · <a href="${local.exercise_raw}">Raw Markdown</a></p>
        HTML
        bodyText   = <<-TEXT
          OCI Email Delivery — sent by Terraform

          Sprint E.12 shows how to send an HTML email through OCI Email Delivery HTTPS and verify its formatting.

          1. Use Terraform 1.4 or newer and an authenticated OCI CLI. Select the region and compartment of a DKIM-enabled approved sender.
          2. Open the guide and set the sender inputs. Run terraform init, then terraform apply -var='recipient=recipient@example.com' with the intended recipient.
          3. Record the OCI envelope ID. Verify that the recipient receives the message and that the HTML shows a heading and bold Terraform text.

          Sprint E.12 exercise guide: ${local.exercise_url}
          Raw Markdown: ${local.exercise_raw}
        TEXT
      })
    }
  }
}
