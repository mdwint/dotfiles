{ pkgs, ... }:
let
  common = with pkgs; [
    awscli2
    btop
    entr
    fd
    fish
    fzf
    git
    git-filter-repo
    git-lfs
    git-town
    go
    htop
    hunk
    lsd
    mosh
    neovim
    nodejs
    ripgrep
    rustup
    tmux
    tree-sitter
    uv
    xxd
    zig
    zoxide
  ];

  darwin = with pkgs; [
    colima
    coreutils
    difftastic
    docker
    docker-buildx
    docker-compose
    fnm
    graphviz
    jdk17_headless
    ollama
    opencode
    parallel
    pgcli
    pyenv
    ruff
    terraform
    tokei
    watch
    wget
    yarn
    zlib
  ];

  linux = with pkgs; [
    alacritty
    aws-vault
    cmake
    emacs
    gcc
    ghostty
    gnumake
    jdk
    kdePackages.dragon
    libtool
    python3
    rclone
    signal-desktop
    unzip
    zip
  ];
in
{
  all = common ++ (if pkgs.stdenv.hostPlatform.isDarwin then darwin else linux);
}
