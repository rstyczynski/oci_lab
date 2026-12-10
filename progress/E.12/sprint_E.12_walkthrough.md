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

## 2. Register a public name and prepare DNS

Use Terraform 1.4 or newer and an authenticated OCI CLI with the
`email-data-plane email-submitted-response submit-email` command. The OCI
identity needs permission to use the approved sender in the selected region
and compartment. If you already have a DKIM-enabled approved sender, use
its region and compartment and continue to step 3.

### Choose and verify a public name

- **Register a domain.** Search for an available name with a domain registrar,
  review the registration and renewal terms, register it, and verify your
  registrant email if required. Use the root domain or reserve a sending
  subdomain such as `mail-lab.example.com` in its DNS zone. Choose a registrar
  that permits custom nameservers if you want OCI to host the root zone.
  Cloudflare Registrar requires its own nameservers for the root zone.
  [Example registrar procedure](https://developers.cloudflare.com/registrar/get-started/register-domain/)
- **Use a subdomain of a domain you already control.** Add the email records
  in the existing authoritative DNS zone. To manage them in OCI, create a
  primary **Public Zone** in the exercise compartment, then have the parent
  zone administrator publish the OCI-assigned NS records for the subdomain.
  For an entire registered domain hosted in OCI, set those nameservers at
  the registrar instead. OCI provides DNS hosting and relies on the registrar
  or parent DNS administrator for public delegation.
  [Create a public zone](https://docs.oracle.com/en-us/iaas/Content/DNS/Concepts/gettingstarted_topic-Creating_a_Zone.htm)
  · [Delegate it](https://docs.oracle.com/en-us/iaas/Content/DNS/Concepts/gettingstarted_topic-Delegating_Your_Zone.htm)
- **Reproduce the free Dynu route used in E.12.** Create and verify a Dynu
  account. In **Control Panel → Dynamic DNS Service → Add**, choose
  **Use Our Domain Name**, enter an available hostname, and select a free
  suffix. Open that hostname’s **DNS Records** page to publish the CNAMEs
  below. The lab kept DNS at Dynu because its free hostname did not offer NS
  delegation and initially restricted TXT records. The same setup reached
  the Oracle mailbox, while Gmail rejected the test.
  [Dynu setup](https://www.dynu.com/Resources/Tutorials/DynamicDNS/GettingStarted)
  · [Dynu DNS records](https://www.dynu.com/en-US/Resources/Tutorials/DynamicDNS/CreateDDNSRecords)

For an OCI-hosted zone, check the public NS answer before continuing. Use the
exact delegated name in this command. The answer should list the OCI
nameservers assigned to the zone.

```bash
dig +short NS mail-lab.example.com
```

If you keep a sending subdomain in your existing DNS zone, publish records
through the provider that already serves that zone.

### Configure OCI Email Delivery and publish the records

1. **Create the email domain.** In OCI Email Delivery, choose the sending
   region and the exercise compartment. Create an email domain matching the
   domain in the intended From address exactly. For example, an address on
   `mail-lab.example.com` uses that full name as its OCI email domain.
2. **Publish the DKIM CNAME.** Open the email domain’s **DKIM** page, add a
   selector, and copy OCI’s generated record name and target. In DNS, publish
   them as a CNAME. If your editor appends the zone automatically, use a
   relative name. For a zone named `mail-lab.example.com`, the relative label
   is `<selector>._domainkey`. In a parent `example.com` zone it is
   `<selector>._domainkey.mail-lab`. Use the real target from OCI. Verify both
   the CNAME and the DKIM public key, then wait for OCI to show signing as
   **Active**. [Oracle’s DKIM procedure](https://docs.oracle.com/en-us/iaas/Content/Email/Tasks/managing_dkim-setup_email_domain_with_dkim.htm)
3. **Configure SPF and DMARC if you control TXT records.** For SPF, use the
   OCI include for your sending region. For Frankfurt, a new OCI-only SPF
   record can be `v=spf1 include:eu.rp.oracleemaildelivery.com ~all`. If an
   SPF record already exists at that DNS name, merge the OCI include into
   the existing policy so the name has a single SPF record. Check the policy at
   `_dmarc.<sending-domain>` and the parent’s policy. Use the domain owner’s
   approved DMARC policy. [Oracle’s regional SPF values](https://docs.oracle.com/en-us/iaas/Content/Email/Tasks/configurespf.htm) · [Gmail sender guidelines](https://support.google.com/mail/answer/81126)
4. **Add a custom return path for the E.12 setup.** In the OCI email domain,
   open **Custom Return Path**, choose a child name such as
   `bounce-fra.mail-lab.example.com`, and publish OCI’s generated CNAME.
   Verify that the name resolves to the given target and that a public TXT
   lookup follows the alias to the OCI SPF record. Wait for the return path
   to show **Active**. The lab used this to add an SPF-aligned envelope
   domain while its free Dynu hostname restricted TXT records.
   [Oracle’s custom return path procedure](https://docs.oracle.com/en-us/iaas/Content/Email/Tasks/creating_custom_return_path.htm)
5. **Create the approved sender.** Register the exact From address in the
   same OCI region and record the sender’s compartment for Terraform. Wait
   until the sender is **Active**.
   [Oracle’s approved sender procedure](https://docs.oracle.com/en-us/iaas/Content/Email/Reference/gettingstarted_topic-Create_an_approved_sender.htm)

### Check DNS before applying Terraform

Substitute your actual domain, selector, and return-path prefix below. The
first two lookups should show the OCI DKIM target and its public key. If you
configured a custom return path, its two lookups should show the OCI alias
and SPF record. Check the sending domain’s SPF and DMARC records when
configured. If OCI still reports `NEED_DNS`, compare the complete public
record names and targets with the OCI values and wait for DNS caches to
refresh. Continue after the DKIM key and approved sender are active.

```bash
mail_domain='mail-lab.example.com'
selector='replace-with-your-oci-selector'
return_path="bounce-fra.$mail_domain"

dig +short CNAME "$selector._domainkey.$mail_domain"
dig +short TXT "$selector._domainkey.$mail_domain"
dig +short CNAME "$return_path"
dig +short TXT "$return_path"
dig +short TXT "$mail_domain"
dig +short TXT "_dmarc.$mail_domain"
```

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

Replace the example address with the intended recipient. Review the plan
before confirming the apply. Terraform creates a local marker and runs the submit command once. A second ordinary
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
