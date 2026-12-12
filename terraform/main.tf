terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }

  required_version = ">= 1.4.0"
}

provider "local" {}

variable "project_name" {
  description = "Project name"
  type        = string
  default     = "github-actions-practice"
}

variable "project_version" {
  description = "Project version"
  type        = string
  default     = "1.0.0"
}

variable "author" {
  description = "Project author"
  type        = string
  default     = "kaeraea"
}

resource "terraform_data" "project_directories" {
  input = "deploy,configs,logs"

  provisioner "local-exec" {
    command     = "New-Item -ItemType Directory -Force -Path '${path.module}/deploy','${path.module}/configs','${path.module}/logs' | Out-Null"
    interpreter = ["PowerShell", "-Command"]
  }
}

resource "local_file" "deploy_marker" {
  filename   = "${path.module}/deploy/.gitkeep"
  content    = ""
  depends_on = [terraform_data.project_directories]
}

resource "local_file" "logs_marker" {
  filename   = "${path.module}/logs/.gitkeep"
  content    = ""
  depends_on = [terraform_data.project_directories]
}

resource "local_file" "app_config" {
  filename = "${path.module}/configs/app_config.json"

  content = jsonencode({
    project_name = var.project_name
    version      = var.project_version
    author       = var.author
  })

  depends_on = [terraform_data.project_directories]
}