# Sprint E.12 — Integration evidence

This is the public summary of the original live experiment.

## Oracle mailbox

OCI accepted the Terraform HTML submission using the lab's DKIM-enabled
sender. The receiving gateway returned SMTP `250 2.0.0`, and OCI recorded
no DKIM signing error. The recipient confirmed that Outlook displayed the
**OCI Email Delivery** heading and bold **Terraform** text.

## Gmail comparison

OCI accepted the submission, but Gmail returned SMTP `550 5.7.1` and rejected
the message as likely spam. An active DKIM selector and a custom return path
with aligned SPF were in place on the final retry. The bounce did not
identify a DNS provider block.

## Reproduce the test

Use the [exercise walkthrough](sprint_E.12_walkthrough.md) and compare the
message's envelope ID, recipient SMTP outcome, and visible HTML. The
welcome email includes GitHub guide links and an optional animated badge.
