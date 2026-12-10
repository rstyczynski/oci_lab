# Sprint E.12 — Setup

This public summary covers PBI-038, the small Terraform experiment to verify
HTML email delivery with OCI Email Delivery. The sprint checks sender
authentication, OCI submission, SMTP relay, and recipient rendering.

## Scope

Send one message per Terraform apply using a DKIM-enabled approved sender
and an authorized recipient. Use OCI CLI HTTPS submission, a local
Terraform marker, and separate HTML and plain-text bodies.

## Acceptance

OCI accepts a submission from Terraform and the recipient confirms that
the heading and bold text render. The updated welcome email adds a guide
link and a decorative GIF. Verify the link when reviewing the new version.

Continue with the [exercise walkthrough](sprint_E.12_walkthrough.md) and
[public integration evidence](sprint_E.12_tests.md).
