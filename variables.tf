variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name (used as the website domain if no CloudFront)"
  type        = string
}

variable "environment" {
  description = "Deployment environment tag (e.g. dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "website_source_path" {
  description = "Local path to the folder containing your website files (e.g. ./website)"
  type        = string
  default     = "./website"
}

variable "index_document" {
  description = "Default root document served by S3 static hosting"
  type        = string
  default     = "index.html"
}

variable "error_document" {
  description = "Document served for 4xx errors"
  type        = string
  default     = "error.html"
}
