{
  config,
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ../core
    inputs.home-manager.darwinModules.home-manager
  ];

  # Primary user (required by nix-darwin homebrew module)
  system.primaryUser = config.mainUser;

  # User Configuration
  users.users.${config.mainUser} = {
    name = config.mainUser;
    home = "/Users/${config.mainUser}";
  };

  # Home Manager Configuration
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {
      inherit inputs;
      user = config.mainUser;
    };
  };

  # Fonts
  fonts.packages = with pkgs; [
    hackgen-nf-font
  ];

  # Homebrew
  homebrew = {
    enable = true;

    # Keep Homebrew's own auto-update when running `brew` manually
    global.autoUpdate = true;

    # Allow Homebrew auto-update on switch, but only install missing casks (let apps update themselves)
    onActivation = {
      autoUpdate = true;
      upgrade = false;
      cleanup = "none";
    };

    casks = [
      "antigravity"
      "google-chrome"
      "google-drive"
      "visual-studio-code"
    ];
  };
}
