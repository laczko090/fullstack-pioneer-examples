# FullStack Pioneer examples

Companion code for [Build an AI-powered blog with Amazon Bedrock and Terraform](https://fullstackpioneer.com/articles/build-an-ai-powered-blog/). The examples cover two parts of the workflow: generating a private Markdown draft and checking which article revision passed CI.

## Replay a stale build locally

Run this first with Node.js 24. It uses synthetic commit IDs and needs no AWS account.

```sh
node review-revision-replay.mjs
```

The replay starts a build for revision A, moves the pull request to B, and delivers A's result late. It also checks duplicate delivery and a build that checked out a different commit. The final line confirms that B has a passing check after a build actually resolves and passes B.

## Generate a draft on AWS

See the [Bedrock and Terraform example](bedrock-blog/README.md). It includes the Terraform configuration, a Python Lambda handler, and one sample editorial brief. One manual invocation produces a Markdown draft in private S3 once generation completes. Review the draft before adding it to a publishing workflow.
