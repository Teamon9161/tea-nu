# config.nu
#
# Installed by:
# version = "0.109.1"
#
# This file is used to override default Nushell settings, define
# (or import) custom commands, or run any other startup tasks.
# See https://www.nushell.sh/book/configuration.html
#
# Nushell sets "sensible defaults" for most configuration settings, 
# so your `config.nu` only needs to override these defaults if desired.
#
# You can open this file in your default editor using:
#     config nu
#
# You can also pretty-print and page through the documentation for configuration
# options using:
#     config nu --doc | nu-highlight | less -R

use std/util "path add"

const NU_PLUGIN_DIRS = [
  ($nu.current-exe | path dirname)
  ...$NU_PLUGIN_DIRS
]

$env.config.buffer_editor = "code"

def install-uv [] {
    if $nu.os-info.name == "windows" {
        http get https://astral.sh/uv/install.ps1
        | save -f install-uv.ps1
        powershell -NoProfile -ExecutionPolicy Bypass -File install-uv.ps1
    } else {
        http get https://astral.sh/uv/install.sh
        | save -f install-uv.sh
        sh install-uv.sh
    }
}


def --env activate [env_name: string, base: path = "~/envs"] {
    let venv_path = ($base | path expand | path join $env_name)
    
    $env.VIRTUAL_ENV = $venv_path
    let bin_dir = if $nu.os-info.name == "windows" { "Scripts" } else { "bin" }
    path add ($venv_path | path join $bin_dir)

    # === prompt 修改
    $env._OLD_PROMPT_COMMAND = $env.PROMPT_COMMAND
    let home = $nu.home-path
    let short_pwd = {|| $env.PWD | str replace $home "~" }
    
    $env.PROMPT_COMMAND = {|| $"(ansi green)($env_name)(ansi reset) (do $short_pwd)" }
}

def --env deactivate [] {
    let bin_dir = if $nu.os-info.name == "windows" { "Scripts" } else { "bin" }
    let scripts_path = ($env.VIRTUAL_ENV | path join $bin_dir)
    
    $env.PATH = ($env.PATH | where { |p| $p != $scripts_path })
    
    # 还原 prompt
    $env.PROMPT_COMMAND = $env._OLD_PROMPT_COMMAND
    
    hide-env VIRTUAL_ENV
    hide-env _OLD_PROMPT_COMMAND
}