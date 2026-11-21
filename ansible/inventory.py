#!/usr/bin/env python3
import json
import subprocess
import sys

TERRAFORM_DIR = "../terraform"


def terraform_output() -> dict:
    result = subprocess.run(
        ["terraform", f"-chdir={TERRAFORM_DIR}", "output", "-json"],
        capture_output=True,
        text=True,
        check=True,
    )
    return json.loads(result.stdout)


def build_inventory() -> dict:
    output = terraform_output()
    ips = output.get("vm_public_ips", {}).get("value", [])
    hosts = {}
    for idx, ip in enumerate(ips):
        hosts[f"web-{idx + 1}"] = {
            "ansible_host": ip,
            "ansible_user": "ubuntu",
            "ansible_ssh_private_key_file": "~/.ssh/id_ed25519",
            "ansible_ssh_common_args": "-o StrictHostKeyChecking=no",
        }
    return {
        "_meta": {"hostvars": hosts},
        "web": {"hosts": list(hosts.keys())},
    }


def main() -> None:
    command = sys.argv[1] if len(sys.argv) > 1 else "list"
    if command == "--list":
        print(json.dumps(build_inventory(), indent=2))
    elif command == "--host":
        print(json.dumps({}))
    else:
        print(json.dumps(build_inventory(), indent=2))


if __name__ == "__main__":
    main()