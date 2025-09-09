terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

# Create a valid .txt file
resource "local_file" "example_txt" {
  content  = "This is a valid text file."
  filename = "${path.module}/output/example.txt"
}

# Create another valid .json file
resource "local_file" "config_json" {
  content = jsonencode({
    "name" = "test-config"
    "version" = "1.0.0"
    "settings" = {
      "debug" = true
      "timeout" = 30
    }
  })
  filename = "${path.module}/output/config.json"
}

# Create an invalid .sh file (should be blocked by OPA policy)
resource "local_file" "script_sh" {
  content  = "#!/bin/bash\necho 'This script should be blocked by OPA policy'"
  filename = "${path.module}/output/script.sh"
}

# Create a .log file
resource "local_file" "application_log" {
  content  = "[INFO] Application started successfully\n[DEBUG] Configuration loaded\n[INFO] Ready to accept connections"
  filename = "${path.module}/output/application.log"
}