terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  required_version = ">= 1.3.0"
}

provider "aws" {
  region = var.aws_region
}

# ----------------------------
# S3 Bucket
# ----------------------------
resource "aws_s3_bucket" "website" {
  bucket        = var.bucket_name
  force_destroy = true

  tags = {
    Name        = var.bucket_name
    Environment = var.environment
  }
}

# Disable block public access so the bucket policy can make content public
resource "aws_s3_bucket_public_access_block" "website" {
  bucket = aws_s3_bucket.website.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# Enable static website hosting
resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.website.id

  index_document {
    suffix = var.index_document
  }

  error_document {
    key = var.error_document
  }
}

# Bucket policy — allow public read on all objects
resource "aws_s3_bucket_policy" "website" {
  bucket = aws_s3_bucket.website.id

  # Must wait until public-access block is disabled
  depends_on = [aws_s3_bucket_public_access_block.website]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.website.arn}/*"
      }
    ]
  })
}

# ----------------------------
# Upload website files
# ----------------------------
locals {
  # Detect MIME types for common static-site extensions
  mime_types = {
    "html" = "text/html"
    "htm"  = "text/html"
    "css"  = "text/css"
    "js"   = "application/javascript"
    "json" = "application/json"
    "png"  = "image/png"
    "jpg"  = "image/jpeg"
    "jpeg" = "image/jpeg"
    "gif"  = "image/gif"
    "svg"  = "image/svg+xml"
    "ico"  = "image/x-icon"
    "txt"  = "text/plain"
    "pdf"  = "application/pdf"
    "woff"  = "font/woff"
    "woff2" = "font/woff2"
    "ttf"   = "font/ttf"
    "eot"   = "application/vnd.ms-fontobject"
    "mp4"   = "video/mp4"
    "webp"  = "image/webp"
    "xml"   = "application/xml"
  }

  # Collect all files from the website source directory
  website_files = fileset(var.website_source_path, "**/*")
}

resource "aws_s3_object" "website_files" {
  for_each = local.website_files

  bucket = aws_s3_bucket.website.id
  key    = each.value
  source = "${var.website_source_path}/${each.value}"

  # Derive content type from file extension; default to octet-stream
  content_type = lookup(
    local.mime_types,
    lower(reverse(split(".", reverse(split("/", each.value))[0]))[0]),
    "application/octet-stream"
  )

  # Re-upload if the file content changes
  etag = filemd5("${var.website_source_path}/${each.value}")
}
