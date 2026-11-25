#cloud-config
package_update: true

bootcmd:
  - systemctl enable ssh
  - systemctl start ssh