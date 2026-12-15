let carapace_completer = {|place|
  let completions = (carapace $place.command.0 nushell ...$place.command | from json)
  if ($completions | any {|completion| (($completion.value? | default "") | str trim -c '"') ends-with "ERR"}) {
    null
  } else {
    $completions
  }
}

$env.config.completions.external.completer = $carapace_completer
