
terraform {
  required_version = ">= 1.9.0"

  
  backend "kubernetes" {
    secret_suffix = "state"
    namespace     = "chaymaa09-dev"
    config_path   = "~/.kube/config"
  }

  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.33"
    }
  }
}



provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = "chaymaa09-dev/api-rm2-thpm-p1-openshiftapps-com:6443/chaymaa09"
}

variable "namespace_name" {
  description = "Existing OpenShift Developer Sandbox namespace"
  type        = string
  default     = "chaymaa09-dev"
}

resource "kubernetes_config_map" "app_config" {
  metadata {
    name      = "fastapi-config"
    namespace = var.namespace_name
  }


  data = {
    APP_NAME    = "fastapi-starter"
    ENVIRONMENT = "production"
  }
}
