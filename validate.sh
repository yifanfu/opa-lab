#!/bin/bash

set -e

echo "🚀 Terraform + OPA Validation (Docker Compose)"
echo "==============================================="
echo ""

# Create output directory
mkdir -p output

echo "1️⃣ Initializing Terraform..."
docker compose run --rm terraform init

echo "2️⃣ Generating Terraform plan..."
docker compose run --rm terraform plan -out=tfplan

echo "3️⃣ Converting plan to JSON..."
docker compose run --rm terraform show -json tfplan > plan.json

echo "4️⃣ Checking plan file..."
echo "Plan file size: $(wc -c < plan.json) bytes"

echo "5️⃣ Running OPA policy evaluation..."
echo ""
echo "🔍 Checking if deployment is allowed:"
docker compose run --rm opa eval -d policy.rego -i plan.json "data.terraform.analysis.allow"

echo ""
echo "📊 Getting violations:"
docker compose run --rm opa eval -d policy.rego -i plan.json "data.terraform.analysis.violations" --format pretty

echo ""
echo "📈 Getting summary:"
docker compose run --rm opa eval -d policy.rego -i plan.json "data.terraform.analysis.summary" --format pretty

echo ""
echo "🚫 Getting deny messages:"
docker compose run --rm opa eval -d policy.rego -i plan.json "data.terraform.analysis.deny" --format pretty

echo ""
echo "✅ Validation completed!"
echo ""
echo "Summary: The policy should block the creation of .sh files."
echo "Expected result: allow = false, violations should include script.sh"