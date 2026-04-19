# Fabric Terraform

## Provider versioning

This repository uses the recommended Terraform approach for provider versioning:

- Declare the provider source and a compatible version range in `required_providers`.
- Keep provider configuration in a root-level `providers.tf` file.
- Commit the `.terraform.lock.hcl` file in each root module or executable sample.

For the Microsoft Fabric provider, the configuration uses `~> 1.9` instead of an exact pin such as `1.9.1`.
This allows compatible patch upgrades while preventing unintended jumps to a newer minor or major line.

The exact provider version selected for each sample is recorded in its corresponding `.terraform.lock.hcl` file after running `terraform init`.
This keeps executions reproducible without forcing manual updates in the Terraform code every time a patch release is published.

The `.terraform.lock.hcl` file should be committed to git and should not be ignored in this repository.

In this repository, lockfiles are committed for executable roots under `tf_sample_cases/`.
Reusable child modules under `tf_modules/` declare version constraints, but they do not own lockfiles because Terraform resolves and locks providers from the root module that is being executed.
