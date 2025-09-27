# Codespaces + Azure (az/azd) + Bicep: Hands-On Guide

A hands-on, copy-pasteable guide to get productive in **GitHub Codespaces** with **PowerShell**, **Azure CLI (az)**, and **Azure Developer CLI (azd)**, then deploy a real **Bicep** template.

## 0) Prerequisites

* GitHub repository you can open in Codespaces
* Azure subscription with permissions to create resource groups and storage accounts
* Recommended: Resource group naming like `rg-codespace-dev-<region>`

## 1) Create & open a Codespace

1. Push (or fork) a repo in GitHub.
2. Click **<> Code** → **Codespaces** tab → **Create codespace on main**.
3. Wait for the container to build; VS Code for Web opens.

> Tip: You can also use the green **Dev Container/Codespaces** status in the bottom-left to reopen locally in VS Code Desktop.

## 2) Minimal `devcontainer.json` (PowerShell, az, azd, Bicep)

Create the folder and file:

```bash
mkdir -p .devcontainer
touch .devcontainer/devcontainer.json
```

Then copy the following content (JSON with comments is supported by devcontainers):

```jsonc
{
  "name": "azure-dev-codespace",
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu-22.04",
  "customizations": {
    "vscode": {
      "extensions": [
        "ms-vscode.powershell",
        "ms-azuretools.vscode-azurecli",
        "ms-azuretools.vscode-bicep",
        "ms-azuretools.azure-dev"
      ]
    }
  },
  "postCreateCommand": "/bin/bash -lc 'set -euo pipefail && sudo apt-get update && sudo apt-get install -y curl ca-certificates apt-transport-https lsb-release gnupg wget && wget -q https://packages.microsoft.com/config/ubuntu/22.04/packages-microsoft-prod.deb && sudo dpkg -i packages-microsoft-prod.deb && rm packages-microsoft-prod.deb && sudo apt-get update && sudo apt-get install -y powershell && curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash && curl -fsSL https://aka.ms/install-azd.sh | sudo bash && az bicep install && pwsh -v && az version && azd version'"
}
```

**What each part does**

* `name`: Label for this devcontainer.
* `image`: The container base image used in Codespaces.
* `customizations.vscode.extensions`: Installs helpful extensions (PowerShell, Azure CLI helper, Bicep, Azure Dev tools).
* `postCreateCommand`: Runs once after the container is built. It:

  * Installs PowerShell (pwsh)
  * Installs Azure CLI (az) — `curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash`
  * Installs Azure Developer CLI (azd) — `curl -fsSL https://aka.ms/install-azd.sh | sudo bash`
  * Installs Bicep via `az bicep install`
  * Prints versions so you can verify

> If your base image changes (e.g., Debian vs Ubuntu), the package commands may differ slightly.

## 3) Rebuild the Codespace when you change the devcontainer

Whenever you edit files in `.devcontainer/` (like `devcontainer.json`), rebuild:

* VS Code Command Palette: **Codespaces: Rebuild Container** (or **Dev Containers: Rebuild Container** if local),
* or use the green corner status → **Rebuild Container**.

## 4) What are `az` and `azd`? (and why use them)

**Azure CLI (`az`)**
Resource-centric CLI. Create, query, configure, and delete Azure resources. Great for scripting and one-off admin.

**Azure Developer CLI (`azd`)**
App-centric CLI that orchestrates infra + app deployment + environments. Works with Bicep/ARM/Terraform and app code. `azd up` provisions infra then deploys app(s); `azd down` removes infra/app cleanly.

**Benefits**

* `az`: precise control for any single resource or query; perfect for validation & troubleshooting.
* `azd`: consistent project lifecycle, repeatable environments, easy CI/CD integration.

## 5) Sign in to Azure

```bash
# In the Codespace terminal
az login --use-device-code
az account show -o table

# For azd (recommended as well)
azd auth login
```

## 6) Useful `az` samples

**List resource groups (name + location)**

```bash
az group list --query "[].{name:name, location:location}" -o table
```

**List storage accounts in your subscription**

```bash
az storage account list \
  --query "[].{name:name, resourceGroup:resourceGroup, location:primaryLocation, sku:sku.name}" -o table
```

**Show Azure regions (short + friendly name)**

```bash
az account list-locations --query "[].{name:name, displayName:displayName}" -o table | head -n 25
```

## 7) Project layout for `azd` + Bicep

Create these files:

```
.
├─ azure.yaml
└─ infra/
   └─ main.bicep
```

Commands:

```bash
touch azure.yaml
mkdir -p ./infra
touch ./infra/main.bicep
```

**`azure.yaml`**

```yaml
name: storage-sample
infra:
  provider: bicep
  path: ./infra
```

**`infra/main.bicep` (single-file version)**

```bicep
@description('Azure region (defaults to RG location)')
param location string = resourceGroup().location

@description('Globally unique storage account name')
param storageAccountName string

@description('Storage SKU')
@allowed([
  'Standard_LRS'
  'Standard_GRS'
  'Standard_RAGRS'
  'Standard_ZRS'
  'Premium_LRS'
])
param skuName string = 'Standard_LRS'

resource sa 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  sku: {
    name: skuName
  }
  kind: 'StorageV2'
  properties: {
    allowBlobPublicAccess: false
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
  }
}

output storageAccountId string = sa.id
```

> Choose a unique name (letters/numbers only, 3–24 chars) for `storageAccountName`.

## 8) Deploy the storage account with `azd`

Create an environment (e.g., `dev`) and provision:

```bash
# From the repo root in your Codespace
azd env new dev --location eastus2

# When prompted for parameters, supply a unique storage account name
azd up   # provisions infra (and would deploy app if defined)
```

**Passing parameters**
During `azd up`, `azd` will prompt for `storageAccountName` if it’s not defaulted. You can also set env vars with `azd env set <NAME> <VALUE>` and reference them in Bicep via a default or in a wrapper script. For a simple demo, responding to the prompt is easiest.

## 9) Verify storage account settings with `az`

```bash
# Replace with your values
RG="$(azd env get-value AZURE_RESOURCE_GROUP)"
SA_NAME="<yourStorageAccountName>"

az storage account show \
  -g "$RG" -n "$SA_NAME" \
  --query "{sku:sku.name, httpsOnly:supportsHttpsTrafficOnly, minTls:minimumTlsVersion, allowPublicBlob:allowBlobPublicAccess}" \
  -o table
```

## 10) Tear down with `azd down`

```bash
azd down   # removes resources created by this azd environment
```

## 11) Refactor to Bicep modules

Split the storage account into a module:

```
.
├─ azure.yaml
└─ infra/
   ├─ main.bicep
   └─ modules/
      └─ storage.bicep
```

Create files:

```bash
mkdir -p ./infra/modules
touch ./infra/modules/storage.bicep
```

**`infra/modules/storage.bicep`**

```bicep
param location string
param storageAccountName string
param skuName string

resource sa 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageAccountName
  location: location
  sku: { name: skuName }
  kind: 'StorageV2'
  properties: {
    allowBlobPublicAccess: false
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_2'
  }
}

output id string = sa.id
```

**`infra/main.bicep` (module composed)**

```bicep
param location string = resourceGroup().location
param storageAccountName string
param skuName string = 'Standard_LRS'

module storage './modules/storage.bicep' = {
  name: 'storageModule'
  params: {
    location: location
    storageAccountName: storageAccountName
    skuName: skuName
  }
}

output storageAccountId string = storage.outputs.id
```

## 12) Bicep parameter files (`.bicepparam`)

Bicep parameter files keep values (like names/SKUs) separate from templates and are great for different environments.

Create `infra/main.bicepparam`:

```bicep
using './main.bicep'

// ⚠️ Storage account names must be globally unique, 3–24 lowercase alphanumerics.
param storageAccountName = 'st<youruniqueid>dev001'
param skuName = 'Standard_LRS'
```

You can create separate files per environment, e.g., `main.dev.bicepparam`, `main.prod.bicepparam`.

Redeploy with `azd up`.

### (Option) Deploy with parameters using `az` (resource-group deployment)

This is separate from `azd` and shows pure-`az` parameterized deployment.

```bash
# 1) Create (or reuse) a resource group
az group create -n rg-param-demo -l eastus2

# 2) Deploy using the parameter file
az deployment group create \
  -g rg-param-demo \
  -f infra/main.bicep \
  -p infra/main.bicepparam \
  -o table

# 3) Validate
az storage account list --resource-group rg-param-demo \
  --query "[].{name:name, sku:sku.name, location:primaryLocation}" -o table
```

## 13) Quick reference – installer commands

**Install az (Azure CLI)**

```bash
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
```

**Install azd (Azure Developer CLI)**

```bash
curl -fsSL https://aka.ms/install-azd.sh | bash
```

**Install Bicep via az**

```bash
az bicep install
```

## 14) Common gotchas

* **Name uniqueness:** Storage account names are global; use a suffix/prefix.
* **Permissions:** Ensure your signed-in user/subscription can create resources.
* **Rebuilds:** After editing `.devcontainer/*`, always “Rebuild Container”.
* **Regions:** Set a supported region for Storage (e.g., `eastus2`, `centralus`).

## 15) Next steps

* Add more modules (e.g., Key Vault, Log Analytics)
* Introduce environment-specific parameter files
* Wire this project into CI/CD to run `azd up` on pull requests

