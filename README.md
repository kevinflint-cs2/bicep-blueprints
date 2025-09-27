# bicep-blueprints
A collection of reusable Azure Bicep deployment blueprints for quickly provisioning cloud resources. Includes templates for core infrastructure (e.g., storage accounts) and advanced services (e.g., Azure AI Foundry agents), with more to come.

Here’s a clean, scalable repo layout for **bicep-blueprints** that makes adding new resources easy and keeps params/envs tidy:

```
bicep-blueprints/
├─ README.md
├─ templates/                    # Top-level deployable entry points (stacks)
│  ├─ core/                      # Foundational infra stacks (networks, logging, etc.)
│  │  └─ main.bicep
│  ├─ storage/
│  │  ├─ main.bicep              # Deployable storage stack (calls modules/storage)
│  │  └─ storage.parameters.json
│  └─ ai-foundry/
│     ├─ agent/
│     │  ├─ main.bicep           # Deployable AI Agent stack (calls modules/ai-foundry)
│     │  └─ agent.parameters.json
│     └─ project/
│        └─ main.bicep
│
├─ modules/                      # Reusable building blocks (no env-specific defaults)
│  ├─ common/
│  │  ├─ tags.bicep
│  │  ├─ diagnostics.bicep       # LA/Insights/DiagnosticSettings helper
│  │  └─ keyvault-secrets.bicep
│  ├─ storage/
│  │  └─ storage-account.bicep   # SA + containers + lifecycle rules
│  └─ ai-foundry/
│     ├─ project.bicep
│     └─ agent.bicep
│
├─ env/                          # Environment-scoped parameters (override per env)
│  ├─ dev/
│  │  ├─ core.parameters.json
│  │  ├─ storage.parameters.json
│  │  └─ agent.parameters.json
│  ├─ test/
│  │  └─ ...
│  └─ prod/
│     └─ ...
│
├─ examples/                     # Minimal, copy-pastable samples
│  ├─ deploy-storage.ps1
│  ├─ deploy-agent.ps1
│  └─ what-if.sh
│
├─ docs/                         # Short how-tos & design notes
│  ├─ naming.md
│  ├─ conventions.md
│  └─ ai-foundry-notes.md
│
├─ pipelines/                    # CI/CD (GitHub Actions/Azure DevOps)
│  ├─ github/
│  │  └─ deploy.yml
│  └─ azdo/
│     └─ deploy.yaml
│
└─ .bicepconfig.json             # Linter, module aliases, name rules
```

### How it works (quick mental model)

* **`modules/`**: small, reusable units (e.g., `storage-account.bicep`, `agent.bicep`). No environment defaults here—just inputs/outputs.
* **`templates/`**: user-facing “stacks” that **compose modules**. These are your entry points for `az deployment …`.
* **`env/`**: parameter files grouped by environment so you can run the same stack in `dev/test/prod` with different values.
* **`examples/`**: one-liners and scripts to show how to deploy/what-if quickly.
* **`pipelines/`**: CI that runs `bicep build`, `what-if`, and gated deploys.
* **`.bicepconfig.json`**: enforce naming, tags, required params, and module aliases.

### Example: template calling a module

`templates/storage/main.bicep`

```bicep
param location string
param name string
param sku 'Standard_LRS' | 'Standard_GRS' = 'Standard_LRS'
param tags object = {}

module sa '../../modules/storage/storage-account.bicep' = {
  name: 'storageAccount'
  params: {
    name: name
    location: location
    sku: sku
    tags: tags
  }
}

output storageId string = sa.outputs.resourceId
```

### Example: env params (dev)

`env/dev/storage.parameters.json`

```json
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "location": { "value": "eastus" },
    "name":     { "value": "wt3stdev1234" },
    "sku":      { "value": "Standard_LRS" },
    "tags":     { "value": { "env": "dev", "owner": "soc" } }
  }
}
```

### Deploy commands

```bash
# What-if (resource group scope)
az deployment group what-if \
  --resource-group rg-dev \
  --template-file templates/storage/main.bicep \
  --parameters @env/dev/storage.parameters.json

# Deploy
az deployment group create \
  --resource-group rg-dev \
  --template-file templates/storage/main.bicep \
  --parameters @env/dev/storage.parameters.json
```

### Naming & conventions (suggested)

* **Modules**: `modules/<service>/<unit>.bicep` (e.g., `modules/ai-foundry/agent.bicep`)
* **Stacks**: `templates/<service>/<stack>/main.bicep`
* **Params**: `env/<env>/<stack>.parameters.json`
* **Outputs**: expose IDs/connection info from modules via stack outputs
* **Tags**: centralize in `modules/common/tags.bicep`; apply consistently
* **Diagnostics**: wrap in `modules/common/diagnostics.bicep` and call from stacks

If you want, I can drop in a starter **`.bicepconfig.json`** and a **GitHub Actions** workflow that lints, runs `what-if`, and gates `prod` deploys.
