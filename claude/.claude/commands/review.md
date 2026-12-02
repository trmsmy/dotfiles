---
description: Review the current branch like a staff engineer
---
Review the diff of the current branch against main. Order findings by severity:
1. Correctness bugs and missing tests
2. Security (secrets, injection, IAM scope in Terraform/CDK)
3. Boundaries, naming and API design
4. Nits (only if few)
For each: file:line, the problem, and a concrete fix. End with a one-line verdict.
