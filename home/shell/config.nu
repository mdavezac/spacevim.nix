# Nushell Config File
#
# version = "0.84.0"
let dark_theme = {
        binary: '#d3869b'
        block: '#7daea3'
        cell-path: '#d4be98'
        closure: '#89b482'
        custom: '#d4be98'
        duration: '#d8a657'
        float: '#ea6962'
        glob: '#d4be98'
        int: '#d3869b'
        list: '#89b482'
        nothing: '#ea6962'
        range: '#d8a657'
        record: '#89b482'
        string: '#a9b665'

        bool: {|| if $in { '#89b482' } else { '#d8a657' } }

        date: {|| (date now) - $in |
            if $in < 1hr {
                { fg: '#ea6962' attr: 'b' }
            } else if $in < 6hr {
                '#ea6962'
            } else if $in < 1day {
                '#d8a657'
            } else if $in < 3day {
                '#a9b665'
            } else if $in < 1wk {
                { fg: '#a9b665' attr: 'b' }
            } else if $in < 6wk {
                '#89b482'
            } else if $in < 52wk {
                '#7daea3'
            } else { 'dark_gray' }
        }

        filesize: {|e|
            if $e == 0b {
                '#d4be98'
            } else if $e < 1mb {
                '#89b482'
            } else {{ fg: '#7daea3' }}
        }

        shape_and: { fg: '#d3869b' attr: 'b' }
        shape_binary: { fg: '#d3869b' attr: 'b' }
        shape_block: { fg: '#7daea3' attr: 'b' }
        shape_bool: '#89b482'
        shape_closure: { fg: '#89b482' attr: 'b' }
        shape_custom: '#a9b665'
        shape_datetime: { fg: '#89b482' attr: 'b' }
        shape_directory: '#89b482'
        shape_external: '#89b482'
        shape_external_resolved: '#89b482'
        shape_externalarg: { fg: '#a9b665' attr: 'b' }
        shape_filepath: '#89b482'
        shape_flag: { fg: '#7daea3' attr: 'b' }
        shape_float: { fg: '#ea6962' attr: 'b' }
        shape_garbage: { fg: '#FFFFFF' bg: '#FF0000' attr: 'b' }
        shape_glob_interpolation: { fg: '#89b482' attr: 'b' }
        shape_globpattern: { fg: '#89b482' attr: 'b' }
        shape_int: { fg: '#d3869b' attr: 'b' }
        shape_internalcall: { fg: '#89b482' attr: 'b' }
        shape_keyword: { fg: '#d3869b' attr: 'b' }
        shape_list: { fg: '#89b482' attr: 'b' }
        shape_literal: '#7daea3'
        shape_match_pattern: '#a9b665'
        shape_matching_brackets: { attr: 'u' }
        shape_nothing: '#ea6962'
        shape_operator: '#d8a657'
        shape_or: { fg: '#d3869b' attr: 'b' }
        shape_pipe: { fg: '#d3869b' attr: 'b' }
        shape_range: { fg: '#d8a657' attr: 'b' }
        shape_raw_string: { fg: '#d4be98' attr: 'b' }
        shape_record: { fg: '#89b482' attr: 'b' }
        shape_redirection: { fg: '#d3869b' attr: 'b' }
        shape_signature: { fg: '#a9b665' attr: 'b' }
        shape_string: '#a9b665'
        shape_string_interpolation: { fg: '#89b482' attr: 'b' }
        shape_table: { fg: '#7daea3' attr: 'b' }
        shape_vardecl: { fg: '#7daea3' attr: 'u' }
        shape_variable: '#d3869b'

        foreground: '#d4be98'
        background: '#1d2021'
        cursor: '#d4be98'

        empty: '#7daea3'
        header: { fg: '#a9b665' attr: 'b' }
        hints: '#1d2021'
        leading_trailing_space_bg: { attr: 'n' }
        row_index: { fg: '#a9b665' attr: 'b' }
        search_result: { fg: '#ea6962' bg: '#d4be98' }
        separator: '#d4be98'
}

# The default config record. This is where much of your global configuration is setup.
$env.config = {
    show_banner: false # true or false to enable or disable the welcome banner at startup
    color_config: $dark_theme # if you want a more interesting theme, you can replace the empty record with `$dark_theme`, `$light_theme` or another custom record

    history: {
        file_format: sqlite
    }

    ls: {
        use_ls_colors: true # use the LS_COLORS environment variable to colorize output
        clickable_links: true # enable or disable clickable links. Your terminal has to support links.
    }

    rm: {
        always_trash: false # always act as if -t was given. Can be overridden with -p
    }


    explore: {
        try: {
            border_color: {fg: "white"}
        },
        status_bar_background: {fg: "#1D1F21", bg: "#C4C9C6"},
        command_bar_text: {fg: "#C4C9C6"},
        highlight: {fg: "black", bg: "yellow"},
        status: {
            error: {fg: "white", bg: "red"},
            warn: {}
            info: {}
        },
        table: {
            split_line: {fg: "#404040"},
            selected_cell: {},
            selected_row: {},
            selected_column: {},
            show_cursor: true,
            line_head_top: true,
            line_head_bottom: true,
            line_shift: true,
            line_index: true,
        },
        config: {
            border_color: {fg: "white"}
            cursor_color: {fg: "black", bg: "light_yellow"}
        },
    }

    cursor_shape: {
        emacs: line # block, underscore, line, blink_block, blink_underscore, blink_line (line is the default)
        vi_insert: block # block, underscore, line , blink_block, blink_underscore, blink_line (block is the default)
        vi_normal: underscore # block, underscore, line, blink_block, blink_underscore, blink_line (underscore is the default)
    }

    footer_mode: 25 # always, never, number_of_rows, auto
    float_precision: 2 # the precision for displaying floats in tables
    buffer_editor: "" # command that will be used to edit the current line buffer with ctrl+o, if unset fallback to $env.EDITOR and $env.VISUAL
    use_ansi_coloring: true
    bracketed_paste: true # enable bracketed paste, currently useless on windows
    edit_mode: emacs # emacs, vi
    shell_integration: {
        # osc2 abbreviates the path if in the home_dir, sets the tab/window title, shows the running command in the tab/window title
        osc2: true
        # osc7 is a way to communicate the path to the terminal, this is helpful for spawning new tabs in the same directory
        osc7: true
        # osc8 is also implemented as the deprecated setting ls.show_clickable_links, it shows clickable links in ls output if your terminal supports it. show_clickable_links is deprecated in favor of osc8
        osc8: true
        # osc9_9 is from ConEmu and is starting to get wider support. It's similar to osc7 in that it communicates the path to the terminal
        osc9_9: false
        # osc133 is several escapes invented by Final Term which include the supported ones below.
        # 133;A - Mark prompt start
        # 133;B - Mark prompt end
        # 133;C - Mark pre-execution
        # 133;D;exit - Mark execution finished with exit code
        # This is used to enable terminals to know where the prompt is, the command is, where the command finishes, and where the output of the command is
        osc133: true
        # osc633 is closely related to osc133 but only exists in visual studio code (vscode) and supports their shell integration features
        # 633;A - Mark prompt start
        # 633;B - Mark prompt end
        # 633;C - Mark pre-execution
        # 633;D;exit - Mark execution finished with exit code
        # 633;E - NOT IMPLEMENTED - Explicitly set the command line with an optional nonce
        # 633;P;Cwd=<path> - Mark the current working directory and communicate it to the terminal
        # and also helps with the run recent menu in vscode
        osc633: true
        # reset_application_mode is escape \x1b[?1l and was added to help ssh work better
        reset_application_mode: true
    }
    render_right_prompt_on_last_line: false # true or false to enable or disable right prompt to be rendered on last line of the prompt.
}


export def pa [...args: string] {
  ^$"($env.HOME)/.local/bin/pax" ...$args
}

def session-names [] {
  let directories = fd "" ...([ "~/catapult" "~/personal" "~/kagenova"] | each { path expand } | where { path exists }) --max-depth 1 -t d | lines | each { $in | path basename }
  let tmux_sessions = do -i { tmux list-sessions -F '#{session_name}' } | complete | get stdout | lines
  $directories | append $tmux_sessions | uniq
}

export def session [name: string@session-names, ...name_parts: string] {
    let session_name = ([$name] | append $name_parts | str join " ")
    let tmux_target = $"=($session_name):"
    let existing_session = (do -i { tmux has-session -t $tmux_target } | complete | get exit_code) == 0
    if $existing_session {
      if ("TMUX" in $env) {
        tmux switch-client -t $tmux_target
      } else {
        tmux attach-session -t $tmux_target
      }
      return
    }

    let locations  = fd $"($session_name)$" -t d ~/ --maxdepth 2 -E Library | lines
    if ($locations | length) > 0 {
    let location = $locations | first | path expand
    let session = $location | path basename
      # zellij attach -c $session options --default-cwd $location
      tmux new-session -As $session -c $location
    } else {
      echo $"Could not find session ($session_name)"
    }
}

export def rename-tmux-session [] {
    if not ("TMUX" in $env) {
        return
    }

    let repository_result = do -i { git rev-parse --show-toplevel } | complete
    if $repository_result.exit_code != 0 {
        return
    }

    let repository = $repository_result.stdout | str trim | path basename
    let branch = git branch --show-current | str trim | str replace -r '^mayeul/' '' | str replace -r '^(c|C)-(\d+)-' '[C-$2] '
    let new_session_name = if ($branch | is-empty) or $branch == "main" {
        $repository
    } else {
        $"($branch) -> ($repository)"
    }
    let current_session = do -i { tmux display-message -p '#S' } | complete
    if $current_session.exit_code == 0 {
        if ($current_session.stdout | str trim) == $new_session_name {
            return
        }
    }

    tmux rename-session $new_session_name
}

# Run a custom job while updating Herdr workspace pane metadata.
# Example: run-tracked --name "Compiling" { cargo build }
export def run-tracked [
    action: closure       # Work to run
    --name: string = "cli" # Name shown in Herdr while the work runs
] {
    # Fallback to current pane if HERDR_PANE_ID is missing.
    let pane_id = ($env | get -o HERDR_PANE_ID | default "current")

    herdr pane report-agent $pane_id --source "custom:nushell-tracker" --state "working" --agent $name | ignore
    herdr pane report-metadata $pane_id --source "custom:nushell-tracker" --state-label $"working=($name)" --token $"summary=($name)" | ignore

    try {
        # Run directly so the closure retains the current terminal's live output.
        do $action
        if ($env.LAST_EXIT_CODE? | default 0) != 0 {
            error make {msg: $"Command failed with exit code ($env.LAST_EXIT_CODE)"}
        }

        herdr pane report-agent $pane_id --source "custom:nushell-tracker" --state "idle" --agent $name | ignore
        herdr pane report-metadata $pane_id --source "custom:nushell-tracker" --state-label "idle=Done" --token "summary=Done" | ignore
    } catch { |err|
        herdr pane report-agent $pane_id --source "custom:nushell-tracker" --state "blocked" --agent $name | ignore
        herdr pane report-metadata $pane_id --source "custom:nushell-tracker" --state-label "blocked=Failed" --token "summary=Failed" | ignore
        error make {msg: $"Command failed: ($err.msg)"}
    }
}


# Pick an assigned Linear issue, then open its branch in a Rex tab backed by a Git worktree.
export def linear-worktree [
    --team: string = "Catapult"
    --repo: string
    --worktree-root: string = "~/catapult/worktrees"
] {
    if ($env.REX_BLOCK? | is-empty) {
        error make {msg: "linear-worktree must be run from a Rex terminal"}
    }

    let repo_path = $repo | default $env.PWD
    let repo_result = (^git -C $repo_path rev-parse --show-toplevel | complete)
    if $repo_result.exit_code != 0 {
        error make {msg: $"Not inside a Git repository: ($repo_result.stderr | str trim)"}
    }
    let repo_root = $repo_result.stdout | str trim

    let issues_result = (^linear issue mine --team $team --state unstarted --state started --json --no-pager | complete)
    if $issues_result.exit_code != 0 {
        error make {msg: $"Could not load Linear issues: ($issues_result.stderr | str trim)"}
    }
    let issues = try { $issues_result.stdout | from json } catch {|err|
        error make {msg: $"Linear returned invalid JSON: ($err.msg)"}
    }
    if ($issues | is-empty) {
        print "No assigned unstarted or started issues."
        return
    }

    # Fetch complete issue bodies and branch names in one batched CLI request.
    let issue_ids = $issues | get identifier
    let details_result = (^linear issue view --no-comments --json ...$issue_ids | complete)
    if $details_result.exit_code != 0 {
        error make {msg: $"Could not load issue details: ($details_result.stderr | str trim)"}
    }
    let details = try { $details_result.stdout | from json } catch {|err|
        error make {msg: $"Linear returned invalid issue details JSON: ($err.msg)"}
    }

    let rows = $issues | each {|issue|
        let detail = $details | where identifier == $issue.identifier | first
        {
            identifier: $issue.identifier
            title: $issue.title
            state: ($issue.state | get -o name | default "Unknown")
            priority: ($issue.priorityLabel | default "No priority")
            description: ($detail.description | default "_No issue description._")
            branch: ($detail.branchName | default "")
            url: $issue.url
        }
    }

    let picker = $rows
        | tui search --fuzzy --columns [identifier title] --bind /
        | tui split --ratio 55 [
            (tui table --id issues --columns [identifier title state priority])
            (tui preview --from issues {|row|
                [
                    $"# ($row.identifier) — ($row.title)"
                    ""
                    $"**State:** ($row.state)  ·  **Priority:** ($row.priority)"
                    ""
                    $row.description
                    ""
                    $"Branch: `($row.branch)`"
                    ""
                    $row.url
                ] | str join "\n"
            })
        ]
        | tui run

    if $picker.action != "submit" or ($picker.selected | is-empty) {
        return
    }
    let selected = $picker.selected

    let branch = $selected.branch
    if ($branch | is-empty) {
        error make {msg: $"Linear has no suggested branch name for ($selected.identifier)"}
    }
    let branch_check = (^git -C $repo_root check-ref-format --branch $branch | complete)
    if $branch_check.exit_code != 0 {
        error make {msg: $"Linear returned an invalid branch name: ($branch)"}
    }

    let worktrees_result = (^git -C $repo_root worktree list --porcelain | complete)
    if $worktrees_result.exit_code != 0 {
        error make {msg: $"Could not list Git worktrees: ($worktrees_result.stderr | str trim)"}
    }
    let worktrees = $worktrees_result.stdout
        | parse --regex '(?ms)^worktree (?<path>[^\n]+)\nHEAD [^\n]+(?:\nbranch refs/heads/(?<branch>[^\n]+))?'
    let matching_worktrees = $worktrees | where {|worktree|
        ($worktree | get -o branch | default "") == $branch
    }

    let worktree_path = if ($matching_worktrees | is-not-empty) {
        ($matching_worktrees | first).path
    } else {
        let root = $worktree_root | path expand
        let repo_name = $repo_root | path basename
        let issue_path = $branch | str replace --all "/" "-"
        let parent = $root | path join $repo_name
        let path = $parent | path join $issue_path
        if ($path | path exists) {
            error make {msg: $"Worktree destination already exists but is not registered: ($path)"}
        }
        mkdir $parent

        let local_ref = (^git -C $repo_root show-ref --verify --quiet $"refs/heads/($branch)" | complete)
        let remote_ref = (^git -C $repo_root show-ref --verify --quiet $"refs/remotes/origin/($branch)" | complete)
        let add_result = if $local_ref.exit_code == 0 {
            ^git -C $repo_root worktree add $path $branch | complete
        } else if $remote_ref.exit_code == 0 {
            ^git -C $repo_root worktree add --track -b $branch $path $"origin/($branch)" | complete
        } else {
            let head_result = (^git -C $repo_root symbolic-ref --quiet --short refs/remotes/origin/HEAD | complete)
            let base_branch = if $head_result.exit_code == 0 {
                $head_result.stdout | str trim | str replace --regex '^origin/' ''
            } else {
                "main"
            }
            let fetch_result = (^git -C $repo_root fetch origin $base_branch | complete)
            if $fetch_result.exit_code != 0 {
                error make {msg: $"Could not fetch origin/($base_branch): ($fetch_result.stderr | str trim)"}
            }
            ^git -C $repo_root worktree add -b $branch $path $"origin/($base_branch)" | complete
        }
        if $add_result.exit_code != 0 {
            error make {msg: $"Could not create worktree: ($add_result.stderr | str trim)"}
        }
        $path
    }

    let label = $"($selected.identifier) ($selected.title)"
    let open_result = (^rex window new $label --cwd $worktree_path --json | complete)
    if $open_result.exit_code != 0 {
        error make {msg: $"Created/found worktree at ($worktree_path), but could not open a Rex tab: ($open_result.stderr | str trim)"}
    }
    print $"Opened ($selected.identifier) in a Rex tab at ($worktree_path)"
}

# Report interactive command status only in a Rex terminal, not in a nested multiplexer.
if $nu.is-interactive and $env.TERM_PROGRAM? == "rex" and ($env.REX_BLOCK? | is-not-empty) and (is-terminal --stdout) and ("TMUX" not-in $env) and ("ZELLIJ" not-in $env) {
    $env.config.hooks.pre_execution = ($env.config.hooks.pre_execution | append {||
        if (commandline | str trim | is-not-empty) {
            $env.NU_REX_COMMAND_PENDING = true
            print --no-newline "\u{001b}]7501;state=working:id=nushell:app=nushell\u{0007}"
        }
    })
    # Read the command's result before other prompt hooks can run external commands.
    $env.config.hooks.pre_prompt = ($env.config.hooks.pre_prompt | prepend {||
        if ($env.NU_REX_COMMAND_PENDING? | default false) {
            hide-env NU_REX_COMMAND_PENDING
            let state = if $env.LAST_EXIT_CODE == 0 { "done" } else { "error" }
            print --no-newline $"\u{001b}]7501;state=($state):id=nushell:app=nushell\u{0007}"
        }
    })
}

$env.config.hooks.pre_prompt = ($env.config.hooks.pre_prompt | append { || rename-tmux-session })
