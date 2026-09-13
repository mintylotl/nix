{ config, pkgs, ... }:
{

  home.file.".zmodules" = {
    enable = true;
    text = ''
      zinit light zsh-users/zsh-autosuggestions
      zinit light zsh-users/zsh-syntax-highlighting

      #zinit ice depth=1
      #zinit light romkatv/powerlevel10k
      zinit light sindresorhus/pure

      zinit ice fpath"src"
      zinit light zsh-users/zsh-completions
      zi ice as"program" make'!' atclone'./direnv hook zsh > zhook.zsh' atpull'%atclone' src"zhook.zsh"
      zi light direnv/direnv
    '';
  };

  programs.zsh = {
    enable = true;
    completionInit = "";
    initContent = ''
      ZINIT_HOME="''${XDG_DATA_HOME:-''${HOME}/.local/share}/zinit/zinit.git"
      SCRIPTS_DIR="$HOME"/.scripts

      [ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
      [ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"

      alias ls="ls --color"
      alias e="exit"
      alias ..="cd .."

      alias vd="veracrypt -t -d"
      alias vc="veracrypt -t -c"
      alias vm="veracrypt -t"

      alias mounts="sudo $SCRIPTS_DIR/system/mounts.sh"
      alias nixosFlake="sudo nixos-rebuild switch --flake /etc/nixos#banana"
      alias nixosFlakeF="sudo nixos-rebuild switch --flake /etc/nixos#banana --no-reexec --offline"
      alias nixosUpgrade="git add . && git commit -a -m "pre-upgrade" &&\
        nix flake update && git commit -a -m 'flake:update'\
        nixosFlake; home-manager expire-generations 1min;\
        nix profile wipe-history; garb"

      alias tday="timew day from 6:00 - 20:00"
      alias lday="timew day from now - 20:00"
      alias resume="timew continue && timew join @2 @1"
      alias fetch="fetcher.sh"
      alias emacsc="emacsclient -c -a emacs -s "$HOME"/.doom.d/emacflurry/mcflurry"
      alias emacst="emacsclient -ca emacs -ts "$HOME"/.doom.d/emacflurry/mcflurry"
      alias garb="sudo $SCRIPTS_DIR/system/nixosgarbage.sh 1"
      alias garbBige="sudo $SCRIPTS_DIR/system/nixosgarbage.sh 0"
      alias blender3="$HOME"/.local/state/nix/profiles/blender3/bin/blender
      alias todosC="git commit -a -m "todos@$(date +'%Y-%m-%dT%H:%M:%S')""
      alias grub="grub --install-directory=${pkgs.grub2}/lib/grub/i386-pc"
      alias gacha="$HOME"/.programs/gacha/life_gacha

      alias lwc="exec labwc"
      alias kde="export XDG_CURRENT_DESKTOP= && exec startplasma-wayland"

      alias labwc="XDG_CURRENT_DESKTOP=labwc:wlroots XDG_SESSION_TYPE=wayland labwc"
        # --gocryptfs
        alias crypts="sudo -E /etc/nixos/dots/scripts/system/http_crypt.sh"
        alias cryptsU="sudo -E /etc/nixos/dots/scripts/system/http_crypt.sh 3"
        alias org="sudo -E /etc/nixos/dots/scripts/system/http_crypt.sh org"
        alias orgu="umount -l ''${HOME}/.orgnotes"

        # --wireguard
        alias wgVlanU="sudo wg-quick up ~/.wireguard/vlan.conf"
        alias wgVlanD="sudo wg-quick down ~/.wireguard/vlan.conf"
        alias wgClientU="sudo wg-quick up ~/.wireguard/client2.conf"
        alias wgClientD="sudo wg-quick down ~/.wireguard/client2.conf"

      # Show time when the last command finished
      precmd() {
        RPROMPT="%F{8}%D{%H:%M:%S}%f"
      }

      PATH="/home/jwm/.cargo/bin:/home/jwm/.rustup/toolchains/stable-x86_64-unknown-linux-gnu/bin:$SCRIPTS_DIR/scripts:$HOME/.local/bin:$HOME/.emacs.d/bin:$PATH"
      PURE_PROMPT_SYMBOL='❯'
      PURE_GIT_PULL=1
      PURE_GIT_UNTRACKED_DIRTY=1

      autoload -Uz compinit
      autoload -U promptinit; promptinit

      if [[ "jwm" == "$(whoami)" ]];
      then
        eval $(ssh-agent -s) >/dev/null
        ssh-add -q ~/".ssh/github_ssh.key"
      fi

      source "''${ZINIT_HOME}/zinit.zsh"
      source "''${HOME}/.zmodules"

      LS_COLORS=$(vivid generate nord)
      bindkey -e

      typeset -A ZSH_HIGHLIGHT_STYLES

      ZSH_HIGHLIGHT_STYLES[command]='fg=#81A1C1'
      ZSH_HIGHLIGHT_STYLES[builtin]='fg=#81A1C1'
      ZSH_HIGHLIGHT_STYLES[function]='fg=#88C0D0'
      ZSH_HIGHLIGHT_STYLES[alias]='fg=#8FBCBB'
      ZSH_HIGHLIGHT_STYLES[precommand]='fg=#A3BE8C'
      ZSH_HIGHLIGHT_STYLES[comment]='fg=#616E88'
      ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#BF616A'
      ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#B48EAD'
      ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#A3BE8C'
      ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#EBCB8B'
      ZSH_HIGHLIGHT_STYLES[path]='fg=#8FBCBB'
      ZSH_HIGHLIGHT_STYLES[globbing]='fg=#D08770'
      ZSH_HIGHLIGHT_STYLES[default]='none'

      compinit
      zstyle ':completion:*' completer _complete _ignored _files
      zstyle ':completion:*' file-sort name
      zstyle ':completion:*' list-colors 'tty=1'
      zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'
      zstyle ':completion:*' special-dirs true
      zstyle ':completion:*' menu select=1
      zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
      zstyle ':completion:*' list-dirs-first true
      zstyle ':completion:*' rehash true
    '';
  };
}
