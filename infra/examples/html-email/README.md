# OCI Email Delivery HTML proof

The Terraform apply runs OCI CLI `SubmitEmail` once per state using HTTPS. The
message includes an HTML heading, bold text, an animated GIF, and a
plain-text fallback. This
example uses an existing approved sender and stores only a Terraform marker.

Follow the [Sprint E.12 walkthrough](../../../progress/E.12/sprint_E.12_walkthrough.md)
for sender setup, a live run, and the integration evidence.

## Configuration

Use Terraform 1.4 or newer and an OCI CLI with the `submit-email` command.
Configure OCI CLI authentication and select the region where the sender is
approved. Use a sender domain with active DKIM and an OCI identity with
permission to submit mail from that sender.

Set these inputs before running Terraform.

```bash
export OCI_CLI_PROFILE='<configured-profile>'
export OCI_CLI_REGION='<approved-sender-region>'
export TF_VAR_compartment_id='<approved-sender-compartment-ocid>'
export TF_VAR_sender='<approved-sender-address>'
```

From this directory, initialize Terraform and apply. Replace the example
address with the intended recipient. Terraform prompts before sending.

```bash
terraform init
terraform apply -var='recipient=recipient@example.com'
```

The OCI response ID confirms submission. Check the recipient mailbox for
**OCI Terraform HTML email exercise | Sprint E.12** and verify the heading, bold text, and guide link. The GIF may appear as a
static image depending on the mail client's settings. To deliberately send the email again from the same state, run
`terraform apply -replace=terraform_data.html_email -var='recipient=recipient@example.com'`.

## PBI-038 live test notes

On 2026-12-10, OCI rejected the first HTTPS Terraform apply because the
regional Oracle notification address lacked DKIM. The lab then claimed
`ocilab-am1vodln.gleeze.com` on Dynu and registered it as an email domain in the
Frankfurt lab compartment.

Dynu published the OCI-generated DKIM CNAME with a 120-second TTL. The parent
zone advertised a 1,800-second negative-cache TTL, which can preserve an
earlier lookup that found no record. Dynu restricts TXT records on newly
registered free names, so this test isolates DKIM. A second selector's CNAME
was published before OCI created its key to avoid a fresh lookup race.

The acceptance check is an OCI submission response followed by the recipient
seeing the heading and bold text in the received email.
