# Shell-agnostic aliases: Home Manager passes home.shellAliases to fish, nushell, bash and zsh.
{config, ...}: {
  home.shellAliases = {
    v = "nvim";
    ll = "eza -l -g --icons=always";
    lla = "ll --all";
    llt = "ll --tree";
    c = "clear";
    b = "bat -p";
    cs = "~/bin/cht.sh";
    d = "docker";
    dc = "docker compose";
    ff = "fzf --preview 'bat --style=numbers --color=always {}'";
    ffn = "ff | xargs nvim";
    s = "sudo env PATH=\"$PATH\"";
    k = "kubectl";
    kns = "kubens";
    kx = "kubectx";
    y = "yazi";
    pn = "pnpm";
    cl = "claude";
    m = "mise";
    ns = "mise -C ${config.programs.nh.flake} run switch";
  };
}
