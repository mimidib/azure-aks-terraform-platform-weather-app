terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=5.0.0"
    }
  }
  backend "azurerm" {
    storage_account_name = "githubactionsdib00016" # could also remove this and feed it in as a GitHub variable at terraform init time to reduce hard-coded values 
    container_name       = "tfstate"
    key                  = "prod.app.tfstate" # the blob name in the storage account container
  }

}

provider "azurerm" {
  features {

  }
}
