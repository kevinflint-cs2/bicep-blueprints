---

# Naming Conventions

Consistent naming is critical for readability, maintainability, and discoverability of Bicep templates. This document defines the naming rules used in the **bicep-blueprints** repository.

---

## Repository Structure

* **Modules**: `modules/<service>/<unit>.bicep`
  Example: `modules/storage/storage-account.bicep`
* **Templates (Stacks)**: `templates/<service>/<stack>/main.bicep`
  Example: `templates/ai-foundry/agent/main.bicep`
* **Parameters**: `env/<environment>/<stack>.parameters.json`
  Example: `env/dev/storage.parameters.json`
* **Docs**: `docs/<topic>.md`
  Example: `docs/naming.md`
* **Examples**: `examples/<purpose>.<ext>`
  Example: `examples/deploy-storage.ps1`

---

## File Naming

* Use **lowercase** with hyphens (`-`) as separators.
* Avoid abbreviations unless Azure itself uses them (`kv`, `rg`, `vm`, etc.).
* Entry point files in templates should always be named **`main.bicep`**.
* Environment parameter files use the pattern:

  ```
  <stack>.parameters.json
  ```

---

## Resource Naming

Follow [Azure recommended resource naming rules](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming). In general:

* **Use a consistent prefix** (e.g., `wt3-` for Watchtower team resources).
* **Environment marker** should be included (`-dev`, `-test`, `-prod`).
* Keep within Azure character limits per resource type.

**Examples**:

* Storage Account: `wt3stdev1234`
* Key Vault: `wt3-kv-prod-01`
* Resource Group: `rg-ai-dev`

---

## Parameters

* Use **camelCase** for parameter names.
* Keep parameter names **short but descriptive**.
* Avoid repeating resource type in the parameter name unless necessary.

**Examples**:

```bicep
param location string
param tags object = {}
param sku 'Standard_LRS' | 'Standard_GRS'
param aiAgentName string
```

---

## Variables

* Use **camelCase** for variables.
* Prefer `param` over `var` where user input is possible.
* Keep variables **local** to modules unless exported via outputs.

---

## Outputs

* Use **camelCase** for output names.
* Outputs should be **descriptive of the value** (e.g., `storageId`, not `id`).

**Example**:

```bicep
output storageId string = sa.outputs.resourceId
```

---

## Tags

* Tags are centralized in `modules/common/tags.bicep`.
* Standard tags should include:

  * `env`: environment (`dev`, `test`, `prod`)
  * `owner`: owning team or contact
  * `project`: project name (e.g., `ai-foundry`)

---

## Examples of Good Naming

| Scope          | Example                          |
| -------------- | -------------------------------- |
| Template file  | `templates/storage/main.bicep`   |
| Module file    | `modules/ai-foundry/agent.bicep` |
| Env params     | `env/dev/agent.parameters.json`  |
| Resource group | `rg-ai-foundry-dev`              |
| Key Vault      | `wt3-kv-dev-01`                  |

---

With these conventions, you can add new templates/modules without second-guessing how they should be named.

---
