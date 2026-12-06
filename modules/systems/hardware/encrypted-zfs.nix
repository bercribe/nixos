{config, ...}: {
  imports = [
    ./zfs.nix
    ../network/ssh-server.nix
  ];

  sops.secrets = {
    zfs-drive = {};
  };

  # hosts ssh server on boot for decrypting drives
  boot.initrd = {
    availableKernelModules = ["r8169"];
    systemd = {
      network = {
        enable = true;
        networks."10-lan" = {
          matchConfig.Name = "en*";
          networkConfig.DHCP = "yes";
          dhcpV4Config.ClientIdentifier = "mac"; # claim the main IP
        };
      };
      # ssh login goes straight to the ZFS key prompt
      users.root.shell = "/bin/systemd-tty-ask-password-agent";
    };
    network = {
      # This will use udhcp to get an ip address.
      # Make sure you have added the kernel module for your network driver to `boot.initrd.availableKernelModules`,
      # so your initrd can load it!
      # Static ip addresses might be configured using the ip argument in kernel command line:
      # https://www.kernel.org/doc/Documentation/filesystems/nfs/nfsroot.txt
      enable = true;
      ssh = {
        enable = true;
        # To prevent ssh clients from freaking out because a different host key is used,
        # a different port for ssh is useful (assuming the same host has also a regular sshd running)
        port = 2222;
        # hostKeys paths must be unquoted strings, otherwise you'll run into issues with boot.initrd.secrets
        # the keys are copied to initrd from the path specified; multiple keys can be set
        # you can generate any number of host keys using
        # `ssh-keygen -t ed25519 -N "" -f /secrets/initrd/ssh_host_ed25519_key`
        hostKeys = [/secrets/initrd/ssh_host_ed25519_key];
        # public ssh key used for login
        authorizedKeys = config.users.users.mawz.openssh.authorizedKeys.keys;
      };
    };
  };
}
