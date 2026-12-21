# Lab 02: IAM Security & Policies

## What I Built
Using AWS CLI (via LocalStack), I programmatically:
1. Created an IAM user called `junior-dev`.
2. Wrote a JSON policy document that grants **read-only** access to S3 buckets.
3. Published the policy to AWS as `S3ReadOnlyAccess`.
4. Attached the policy to the user `junior-dev`.
5. Verified the attachment using `list-attached-user-policies`.

## Why This Matters
The **Principle of Least Privilege** is a core security concept in cloud engineering. Users should only have the minimum permissions required to do their jobs. My `junior-dev` user can **view** S3 buckets, but cannot **create, delete, or modify** them—exactly how production environments should be configured.

## Key Commands Used
- `aws iam create-user`
- `aws iam create-policy`
- `aws iam attach-user-policy`
- `aws iam list-attached-user-policies`

## Interview Answer
*"In a secure AWS environment, I never give users more permissions than they need. I create IAM users for each person, write fine-grained JSON policies, and attach them to enforce least-privilege access. This prevents accidental data deletion or unauthorized access."*
