{
  imports = [ ./macbook-common.nix ];

  # Stay awake with the lid closed
  system.activationScripts.postActivation.text = ''
    /usr/bin/pmset -a disablesleep 1
  '';
}
