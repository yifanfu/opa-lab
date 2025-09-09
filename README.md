# Terraform + OPA File Creation Detection Example

This example demonstrates how to use OPA (Open Policy Agent) to detect Terraform plans and ensure that `.sh` files are not allowed to be created.

## Project Structure

```
opa-lab/
├── main.tf              # Terraform configuration file
├── policy.rego          # OPA policy file  
├── compose.yaml         # Docker Compose services configuration
├── validate.sh          # Validation script
└── README.md           # Documentation
```

## Features

### Terraform Configuration (main.tf)
- Creates 4 `local_file` resources
- Includes allowed file types: `.txt`, `.json`, `.log`
- Includes prohibited file type: `.sh` (for testing OPA policy)

### OPA Policy (policy.rego)
- Detects `local_file` resources in Terraform plan
- Prohibits creation of files ending with `.sh`
- Provides detailed violation information and summary

### Docker Compose Configuration
- Uses official Terraform and OPA Docker images
- No need for local tool installation
- Modern compose.yaml specification
- Container orchestration with shared volumes

## Usage

### Quick Validation
```bash
./validate.sh
```

### Manual Steps

1. Start containers:
```bash
docker compose up -d
```

2. Initialize Terraform:
```bash
docker compose exec terraform terraform init
```

3. Generate plan:
```bash
docker compose exec terraform terraform plan -out=tfplan
```

4. Convert to JSON:
```bash
docker compose exec terraform terraform show -json tfplan > plan.json
```

5. Run OPA evaluation:
```bash
# Full analysis
docker compose exec opa opa eval -d policy.rego -i plan.json "data.terraform.analysis" --format pretty

# Check if allowed
docker compose exec opa opa eval -d policy.rego -i plan.json "data.terraform.analysis.allow"

# View violations
docker compose exec opa opa eval -d policy.rego -i plan.json "data.terraform.analysis.violations" --format pretty
```

6. Clean up:
```bash
docker compose down
```

## Expected Results

Since the Terraform configuration includes a `.sh` file, the OPA policy will:
- Return `allow: false`
- Identify the violating shell script file
- Provide detailed violation information
- Display summary statistics

## Policy Customization

You can modify the `policy.rego` file to:
- Add other prohibited file extensions
- Implement more complex validation rules
- Add file content checks
- Integrate other security policies

## Troubleshooting

If you encounter permission issues:
```bash
chmod +x validate.sh
```

If Docker image pulls fail, check your network connection or use a proxy.