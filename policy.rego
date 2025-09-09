package terraform.analysis

import rego.v1

# Default deny
default allow := false

# Rule to deny creating .sh files
deny contains msg if {
    some resource in input.planned_values.root_module.resources
    resource.type == "local_file"
    filename := resource.values.filename
    endswith(filename, ".sh")
    msg := sprintf("Shell script files are not allowed: %v", [filename])
}

# Allow only when no deny rules are triggered
allow if {
    count(deny) == 0
}

# Violations list
violations contains violation if {
    some resource in input.planned_values.root_module.resources
    resource.type == "local_file"
    filename := resource.values.filename
    endswith(filename, ".sh")
    violation := {
        "resource": resource.address,
        "type": resource.type,
        "filename": filename,
        "reason": "Shell script files are prohibited by security policy"
    }
}

# Summary information
summary := {
    "total_files": count([r | r := input.planned_values.root_module.resources[_]; r.type == "local_file"]),
    "allowed_files": count([r | r := input.planned_values.root_module.resources[_]; r.type == "local_file"; not endswith(r.values.filename, ".sh")]),
    "blocked_files": count([r | r := input.planned_values.root_module.resources[_]; r.type == "local_file"; endswith(r.values.filename, ".sh")]),
    "policy_result": allow
}