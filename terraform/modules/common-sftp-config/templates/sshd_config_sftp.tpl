# Shared SFTP-only sshd_config block, appended to the host's main
# sshd_config by cloud-init.tpl at boot. Identical on Azure and AWS.
#
# See docs/SECURITY.md for why ChrootDirectory permissions matter here.

Match Group sftpusers
    ChrootDirectory ${chroot_root}/%u
    ForceCommand internal-sftp
    AllowTcpForwarding no
    X11Forwarding no
    PasswordAuthentication no
