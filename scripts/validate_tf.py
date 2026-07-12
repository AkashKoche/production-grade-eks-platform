#!/usr/bin/env python3

import sys
import re
import os

def validate_tfvars(file_path):
    print(f"Analyzing {file_path} for production compliance...")

    if not os.path.exists(file_path):
        print(f"Error: {file_path} not found.")
        return False

    with open(file_path, 'r') as f:
        content = f.read()

    public_cidr_pattern = r'public_access_cidrs\s*=\s*\[([^\]]*)\]'
    match = re.search(public_cidr_pattern, content)

    if match:
        array_contents = match.group(1)
        if "0.0.0.0/0" in array_contents:
            print("SECURITY VIOLATION: '0.0.0.0/0' detected in public_access_cidrs.")
            print("Production EKS clusters must restrict control plane access to whitelisted corporate IPs.")
            return False

    print("Pre-deployment configuration validation passed successfully.")
    return True

if __name__ == "__main__":
    target_file = "tf-components/03-eks-cluster/terraform.tfvars"

    success = validate_tfvars(target_file)
    if not success:
        sys.exit(1)
    sys.exit(0)
