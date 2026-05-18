# Static Website → AWS S3 with Terraform

Deploy any local static website to an S3 bucket in a few minutes.

---

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Terraform | ≥ 1.3 | https://developer.hashicorp.com/terraform/downloads |
| AWS CLI | ≥ 2.x | https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html |
| AWS credentials | – | `aws configure` |

---

## Project layout

```
terraform-s3-static-site/
├── main.tf                  # S3 bucket + website config + file upload
├── variables.tf             # All input variables
├── outputs.tf               # Website URL and bucket info
├── terraform.tfvars.example # Copy → terraform.tfvars and edit
└── website/                 # ← PUT YOUR WEBSITE FILES HERE
    ├── index.html
    ├── error.html
    └── ...
```

---

## Steps

### 1. Add your AWS credentials
```bash
aws configure
# Enter: Access Key ID, Secret Access Key, region, output format
```

### 2. Copy your website files
```bash
cp -r /path/to/your/local/site ./website
```

### 3. Set your variables
```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars — at minimum set bucket_name (must be globally unique)
```

### 4. Initialize Terraform
```bash
terraform init
```

### 5. Preview the plan
```bash
terraform plan
```

### 6. Deploy
```bash
terraform apply
# Type "yes" when prompted
```

After apply completes, Terraform prints the website URL:
```
Outputs:
  website_endpoint = "http://<bucket-name>.s3-website-us-east-1.amazonaws.com"
```

Open that URL in your browser — your site is live! 🎉

---

## Update your site

Whenever you change files locally, just re-run:
```bash
terraform apply
```
Terraform detects changed files (via MD5 hash) and re-uploads only those.

---

## Destroy / clean up

```bash
terraform destroy
```
This deletes the bucket and all its contents.

---

## Notes

- **HTTPS**: S3 static hosting is HTTP-only. For HTTPS, add a CloudFront distribution in front of the bucket (ask for the CloudFront extension of this config).
- **Custom domain**: Point a Route 53 (or any DNS) CNAME to the `website_domain` output value.
- **`error.html`**: Create this file in your site folder; it is served for missing pages. You can also change `error_document` in `terraform.tfvars`.
- **Large sites**: For sites with hundreds of files, `terraform apply` can be slow because Terraform tracks each file as a separate resource. Consider a `null_resource` + `aws s3 sync` approach for large sites.
