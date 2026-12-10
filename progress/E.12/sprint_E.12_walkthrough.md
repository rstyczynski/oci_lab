# Sprint E.12 — Send an HTML email from Terraform

This exercise tests PBI-038. A standalone Terraform apply submits one message
through OCI Email Delivery over HTTPS. The recipient checks that the message
renders the **OCI Email Delivery** heading, bold **Terraform** text, and a
working link to this guide.

## 1. Read the sprint setup

Read the [Sprint E.12 setup](sprint_E.12_setup.md) for the scope, prerequisites,
and acceptance criterion. Then open the
[Terraform example](../../infra/examples/html-email/main.tf) to see how
`terraform_data` invokes OCI CLI `SubmitEmail` with HTML and plain-text bodies.

## 2. Prepare a sender

Use Terraform 1.4 or newer and an authenticated OCI CLI with the
`email-data-plane email-submitted-response submit-email` command. The OCI
identity needs permission to use the approved sender in the selected region
and compartment.

If you need to create the sender, use a public domain you are authorized to
send from. In OCI Email Delivery, create an email domain and generate a
DKIM selector. At your authoritative DNS provider, publish the CNAME that
OCI gives you. Verify that the record resolves publicly and that OCI shows
DKIM signing as active. Then register the exact From address as an approved
sender in that region. Configure SPF and DMARC according to the domain
owner’s policy. [Oracle’s email domain and DKIM procedure](https://docs.oracle.com/en-us/iaas/Content/Email/Tasks/managing_dkim-setup_email_domain_with_dkim.htm)

## 3. Run the Terraform example

Clone the exercise branch and enter its standalone example directory.

```bash
git clone --branch codex/e12-html-email --single-branch https://github.com/rstyczynski/oci_lab.git
cd oci_lab/infra/examples/html-email
```

Set the profile, region, approved sender’s compartment and address, and the
mailbox you are authorized to test. These are runtime inputs.

```bash
export OCI_CLI_PROFILE='<configured-profile>'
export OCI_CLI_REGION='<approved-sender-region>'
export TF_VAR_compartment_id='<approved-sender-compartment-ocid>'
export TF_VAR_sender='<approved-sender-address>'
```

Replace the example address with the intended recipient. Initialize and apply. Review the plan before confirming. The apply creates a
local Terraform marker and runs the submit command once. A second ordinary
apply with the same state does not send the message again.

```bash
terraform init
terraform apply -var='recipient=recipient@example.com'
```

## 4. Verify the result and read the sprint evidence

Record the envelope ID that OCI returns. If the recipient does not find the
message, check the domain’s outbound logs for a successful SMTP relay or
bounce. Then open **OCI Terraform HTML email exercise | Sprint E.12** in
the recipient’s mailbox and verify the heading, bold text, and this link.

The [Sprint E.12 integration evidence](sprint_E.12_tests.md) records the
original Outlook pass and Gmail rejection. The
[example README](../../infra/examples/html-email/README.md) includes the
rerun command for a deliberate second submission.
