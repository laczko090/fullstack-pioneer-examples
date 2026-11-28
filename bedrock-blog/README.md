# Bedrock blog draft generator

This on-demand example deploys a Lambda function, a private S3 bucket for drafts, and seven-day CloudWatch log retention in `us-east-1`. The function can invoke GPT‑OSS 120B and write only to the bucket’s `drafts/` prefix. It accepts source notes you supply. The selected Markdown can then go through your existing publishing workflow.

## Deploy and run

Use Terraform 1.10 or later, AWS CLI v2, and AWS credentials with permission to deploy the resources and invoke the function. The AWS account also needs access to `openai.gpt-oss-120b-1:0` in `us-east-1`.

```sh
terraform init
terraform plan
terraform apply

AWS_MAX_ATTEMPTS=1 aws lambda invoke \
  --region us-east-1 \
  --function-name "$(terraform output -raw function_name)" \
  --cli-binary-format raw-in-base64-out \
  --cli-read-timeout 100 \
  --payload file://brief.json \
  response.json
cat response.json
```

Check the invocation response for `FunctionError` before using `response.json`. A successful response contains an S3 URI under `draft`, the model ID, and usage. Download the draft with `aws s3 cp <draft-uri> ./draft.md` using an identity with read access to the bucket. Review it before adding it to a Markdown collection.

One synchronous invocation requests one draft. Invoking the function again can generate a second draft and incur another inference charge. The function rejects truncated responses before writing to S3. The example does not install a recurring trigger or change a website. Review [Bedrock pricing](https://aws.amazon.com/bedrock/pricing/) before invoking it. S3, Lambda, and CloudWatch usage may also incur costs.

## Remove the sample

Download any drafts you want to retain. Empty only the bucket named by `terraform output -raw draft_bucket`, then run `terraform destroy` from this directory. The sample uses local Terraform state.
