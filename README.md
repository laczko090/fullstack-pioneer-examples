# FullStack Pioneer examples

A collection of companion code for [FullStack Pioneer](https://fullstackpioneer.com/) articles. Browse the examples by article below, or use [Releases](https://github.com/laczko090/fullstack-pioneer-examples/releases) to find a versioned snapshot.

## Examples by article

### [Build an AI-powered blog with Amazon Bedrock and Terraform](https://fullstackpioneer.com/articles/build-an-ai-powered-blog/)

- [Bedrock and Terraform project](bedrock-blog/README.md) — Generate a private Markdown draft on AWS.
- [Offline CI replay](bedrock-blog/review-revision-replay.mjs) — Check which article revision passed CI locally without an AWS account.

#### Run the offline replay

Run the replay with Node.js 24. It uses synthetic commit IDs.

```sh
node bedrock-blog/review-revision-replay.mjs
```

The replay starts a build for revision A, moves the pull request to B, and delivers A's result late. It also checks duplicate delivery and a build that checked out a different commit. The final line confirms that B has a passing check after a build actually resolves and passes B.

#### Generate a draft on AWS

See the [Bedrock and Terraform example](bedrock-blog/README.md). It includes the Terraform configuration, a Python Lambda handler, and one sample editorial brief. One manual invocation produces a Markdown draft in private S3 once generation completes. Review the draft before adding it to a publishing workflow.
