#cloud-config
# Shared bootstrap for both Azure and AWS SFTP hosts.
# Keeps the sshd/chroot/group setup identical across clouds so
# provision_user.sh behaves the same regardless of underlying provider.

groups:
  - sftpusers

runcmd:
  - mkdir -p ${chroot_root}
  - chown root:root ${chroot_root}
  - chmod 755 ${chroot_root}
  - echo "Include /etc/ssh/sshd_config.d/*.conf" >> /etc/ssh/sshd_config
  - systemctl restart sshd

write_files:
  - path: /etc/ssh/sshd_config.d/10-sftp-only.conf
    permissions: "0644"
    content: |
      Match Group sftpusers
          ChrootDirectory ${chroot_root}/%u
          ForceCommand internal-sftp
          AllowTcpForwarding no
          X11Forwarding no
          PasswordAuthentication no
