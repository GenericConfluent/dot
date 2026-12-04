# Nushell Environment Config File
#
# version = "0.84.0"

def create_left_prompt [] {
    mut home = ""
    try {
        if $nu.os-info.name == "windows" {
            $home = $env.USERPROFILE
        } else {
            $home = $env.HOME
        }
    }

    let dir = ([
        ($env.PWD | str substring 0..($home | str length) | str replace $home "~"),
        ($env.PWD | str substring ($home | str length)..)
    ] | str join)

    let path_color = (if (is-admin) { ansi red_bold } else { ansi green_bold })
    let separator_color = (if (is-admin) { ansi light_red_bold } else { ansi light_green_bold })
    let path_segment = $"($path_color)($dir)"

    $path_segment | str replace --all (char path_sep) $"($separator_color)/($path_color)"
}

def create_right_prompt [] {
    # create a right prompt in magenta with green separators and am/pm underlined
    let time_segment = ([
        (ansi reset)
        (ansi magenta)
        (date now | format date '%Y/%m/%d %r')
    ] | str join | str replace --regex --all "([/:])" $"(ansi green)${1}(ansi magenta)" |
        str replace --regex --all "([AP]M)" $"(ansi magenta_underline)${1}")

    let last_exit_code = if ($env.LAST_EXIT_CODE != 0) {([
        (ansi rb)
        ($env.LAST_EXIT_CODE)
    ] | str join)
    } else { "" }

    ([$last_exit_code, (char space), $time_segment] | str join)
}

# Use nushell functions to define your right and left prompt
$env.PROMPT_COMMAND = {|| create_left_prompt }
# $env.PROMPT_COMMAND_RIGHT = {|| create_right_prompt }

# The prompt indicators are environmental variables that represent
# the state of the prompt
$env.PROMPT_INDICATOR = {|| "> " }
$env.PROMPT_INDICATOR_VI_INSERT = {|| ": " }
$env.PROMPT_INDICATOR_VI_NORMAL = {|| "> " }
$env.PROMPT_MULTILINE_INDICATOR = {|| "::: " }
$env.COLORTERM = "truecolor"

# Specifies how environment variables are:
# - converted from a string to a value on Nushell startup (from_string)
# - converted from a value back to a string when running external commands (to_string)
# Note: The conversions happen *after* config.nu is loaded
$env.ENV_CONVERSIONS = {
    "PATH": {
        from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
        to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
    }
    "Path": {
        from_string: { |s| $s | split row (char esep) | path expand --no-symlink }
        to_string: { |v| $v | path expand --no-symlink | str join (char esep) }
    }
}

# Directories to search for scripts when calling source or use
$env.NU_LIB_DIRS = [
    # ($nu.default-config-dir | path join 'scripts') # add <nushell-config-dir>/scripts
]

# Directories to search for plugin binaries when calling register
$env.NU_PLUGIN_DIRS = [
    # ($nu.default-config-dir | path join 'plugins') # add <nushell-config-dir>/plugins
]

# To add entries to PATH (on Windows you might use Path), you can use the following pattern:
# $env.PATH = ($env.PATH | split row (char esep) | prepend '/some/path')

# Nix: the Determinate installer only hooks bash/zsh/fish, so mirror
# /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh here.
let nix_link = if ($env.HOME | path join ".local/state/nix/profile" | path exists) {
    $env.HOME | path join ".local/state/nix/profile"
} else {
    $env.HOME | path join ".nix-profile"
}
$env.NIX_PROFILES = $"/nix/var/nix/profiles/default ($nix_link)"
$env.XDG_DATA_DIRS = (
    $env.XDG_DATA_DIRS? | default "/usr/local/share:/usr/share" | split row (char esep)
    | append [($nix_link | path join "share") "/nix/var/nix/profiles/default/share"]
    | uniq | str join (char esep)
)
if ("NIX_SSL_CERT_FILE" not-in $env) and ("/etc/ssl/certs/ca-certificates.crt" | path exists) {
    $env.NIX_SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt"
}

# Mirrored from ~/.bashrc (keep in sync).
# CMPUT 429
$env.C429_RESOURCES = ($env.HOME | path join "tools/429-resources")
$env.GEM_PATH = ($env.C429_RESOURCES | path join "gem5")
$env.GEM_CONFIGS = $"($env.C429_RESOURCES)/gem5/configs,"
$env.GEM_TESTS = $"($env.C429_RESOURCES)/gem5/tests,"
$env.GEM5_CONFIG = ($env.C429_RESOURCES | path join "benchmarks/sources.json")
$env.GEM5_RESOURCE_DIR = ($env.GEM_PATH | path join ".gem5-resources")
$env.CC = "gcc-11"
$env.CXX = "g++-11"

# GPGPU-SIM / Isaac Sim
$env.CUDA_INSTALL_PATH = "/usr/lib/cuda"
$env.ISAACSIM_PATH = ($env.HOME | path join "isaacsim")
$env.ISAACSIM_PYTHON = ($env.ISAACSIM_PATH | path join "python.sh")
$env.ISAACSIM = ($env.ISAACSIM_PATH | path join "isaac-sim.sh")

# CMPUT 415
$env.ANTLR_INS = ($env.HOME | path join "tools/antlr/antlr4-install")
$env.ANTLR_JAR = ($env.HOME | path join "tools/antlr/antlr-install/bin/antlr-4.13.0-complete.jar")
$env.CLASSPATH = (
    $env.CLASSPATH? | default "" | split row (char esep) | where $it != ""
    | prepend $env.ANTLR_JAR | uniq | str join (char esep)
)
$env.MLIR_INS = ($env.HOME | path join "tools/llvm-build")
$env.MLIR_DIR = $"($env.MLIR_INS)/lib/cmake/mlir/"

# PATH is built from the inherited one each startup (deduped) instead of a
# hardcoded snapshot, so new entries like Nix's aren't thrown away.
let personal = [
    ($env.MLIR_INS | path join "bin")
    ($nix_link | path join "bin")
    "/nix/var/nix/profiles/default/bin"
    "/usr/local/cuda-12.9/bin"
    ($env.HOME | path join ".elan/bin")
    ($env.HOME | path join ".local/bin")
    ($env.HOME | path join ".npm-global")
    ($env.HOME | path join ".cargo/bin")
    ($env.HOME | path join ".deno/bin")
]
let inherited = ($env.PATH | split row (char esep))
# Entries already present keep their place, so a shell started inside a
# dev shell (nix develop, direnv) doesn't push its tools behind these.
$env.PATH = (
    $inherited
    | prepend ($personal | where {|p| $p not-in $inherited })
    | append [
        ($env.HOME | path join ".npm-global/bin")
        ($env.HOME | path join "Android/Sdk/platform-tools")
    ]
    | uniq
)

# Must come after PATH is set up, since these tools may live in Nix/cargo.
mkdir ~/.cache/starship
starship init nu | str replace -a "let-env " '$env.' | $"export-env {($in)}" | save -f ~/.cache/starship/init.nu

mkdir ~/.cache/zoxide
zoxide init nushell | save -f ~/.cache/zoxide/init.nu

if ("__zoxide_hooked" in $env) {
    $env.__zoxide_hooked = ($env.__zoxide_hooked == "true")
}


