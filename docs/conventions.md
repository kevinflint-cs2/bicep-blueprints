---

# Repository Conventions

This document defines the coding, structural, and process conventions for the **bicep-blueprints** repository.
Following these conventions ensures consistency, readability, and reliable deployments.

---

## 1. Coding Style

### General

* Use **Bicep modules** (`modules/`) for reusable building blocks.
* Entry-point templates (`templates/`) should be **composable** and not contain resource definitions that could live in a module.
* Always prefer **parameters** over hard-coded values.
* Use **explicit parameter types** (`string`, `int`, `bool`, `array`, `object`, or union types).

### Indentation & Formatting

* Use **2 spaces** for indentation.
* One resource/module per line — keep declarations compact and readable.
* Align `=` in multi-line parameter definitions for readability.

### Example

```bicep
param location string
param sku 'Standard_LRS' | 'Standard_GRS' = 'Standard_LRS'
param tags object = {}

module sa '../modules/storage/storage-account.bicep' = {
  name: 'storageAccount'
  params: {
    name: name
    location: location
    sku: sku
    tags: tags
  }
}
```

---

## 2. Parameters & Outputs

* Parameters should follow **camelCase** (see [naming.md](./naming.md)).
* Defaults should be safe and **non-production** (`Standard_LRS`, `dev` region).
* Outputs should expose **IDs and connection info** for chaining deployments.
* Sensitive values (secrets, keys, connection strings) **must not** be output directly — store in **Key Vault**.

---

## 3. Environment Organization

* Environment-specific overrides live in `env/<environment>/`.
* Parameters use the file naming pattern:

  ```
  <stack>.parameters.json
  ```
* Example:

  ```
  env/dev/storage.parameters.json
  env/prod/agent.parameters.json
  ```

---

## 4. Repository Layout

* **modules/** → Reusable building blocks
* **templates/** → Deployable entry points
* **env/** → Environment parameter files
* **examples/** → Minimal deployment examples (scripts, what-if demos)
* **docs/** → Design notes, naming, conventions
* **pipelines/** → CI/CD definitions (GitHub Actions, Azure DevOps)

---

## 5. Pipelines & Automation

* All templates must pass:

  * **Linting** (`bicep build`, `bicep linter`)
  * **Validation** (`az deployment what-if`)
* Pull Requests should:

  * Run validation for **dev** parameters at minimum
  * Block merge on linter errors
* Production deployments should require **approval gates**.

---

## 6. Security Practices

* Secrets must never be stored in parameter files or templates.

  * Use **Key Vault references** instead.
* Apply **diagnostic settings** by default using `modules/common/diagnostics.bicep`.
* Enforce **tags** for `env`, `owner`, and `project` (see [naming.md](./naming.md)).
* Enable **resource locks** on critical resources (`CanNotDelete`).

---

## 7. Documentation

* Each new template/module must include:

  * Purpose (one-sentence)
  * Parameters and outputs (with descriptions)
  * Example deployment command(s)
* Update **README.md** when a new template is added.

---

## 8. Versioning & Changes

* Use **semantic versioning** for modules:

  * Breaking changes → major version bump
  * Additive changes → minor version bump
  * Bug fixes → patch version
* Track versions in release notes or GitHub tags.

---

With these conventions in place, contributors can add new templates/modules with confidence that they’ll integrate smoothly into the repo and CI/CD flow.

---