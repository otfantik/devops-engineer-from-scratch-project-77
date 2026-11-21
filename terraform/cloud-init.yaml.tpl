#cloud-config
hostname: ${hostname}
manage_etc_hosts: true
ssh_pwauth: false
disable_root: true

users:
  - name: ubuntu
    groups: [sudo]
    sudo: "ALL=(ALL) NOPASSWD:ALL"
    shell: /bin/bash
    lock_passwd: true
    ssh_authorized_keys:
      - ${jsonencode(ssh_public_key)}

package_update: true

packages:
  - docker.io

runcmd:
  - systemctl enable --now docker
  - docker run -d --restart always --name whoami -p 80:80 ${app_image}
