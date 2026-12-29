terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.100.0"
    }
  }
}

provider "yandex" {
  token     = var.token
  folder_id = var.folder_id
  zone      = "ru-central1-a"
}

variable "token" {
  type      = string
  sensitive = true
}

variable "folder_id" {
  type = string
}

resource "yandex_kms_symmetric_key" "bucket-key" {
  name              = "bucket-encryption-key"
  description       = "Key for encrypting Object Storage bucket"
  default_algorithm = "AES_256"
  rotation_period   = "8760h"
}

resource "yandex_storage_bucket" "encrypted-bucket" {
  bucket    = "vika-encrypted-2026-12-29"
  folder_id = var.folder_id
  acl       = "public-read"

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        kms_master_key_id = yandex_kms_symmetric_key.bucket-key.id
        sse_algorithm     = "aws:kms"
      }
    }
  }
}