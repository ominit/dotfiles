def manifest [host: string] {
  let path = ^nix build --no-link --print-out-paths $".#nixosConfigurations.\"($host)\".config.system.build.generators"
  open ($path | str trim)
}

def sops-index [keys: list<string>] {
  ["generators" ...$keys] | each {|key| $'["($key)"]' } | str join
}

def generated-secrets [manifest: record] {
  if ($manifest.secretsFile | path exists) {
    open $manifest.secretsFile | get -o generators | default {}
  } else {
    {}
  }
}

def wanted-files [manifest: record, generator: string, secret: bool] {
  $manifest.generators
    | get -o $generator
    | get -o files
    | default {}
    | transpose name file
    | where {|f| $f.file.secret == $secret }
    | each {|f| $f.name }
}

def is-generated [manifest: record, generator: string, files: record] {
  let secrets = generated-secrets $manifest
  $files | transpose name file | all {|f|
    if $f.file.secret {
      ($secrets | get -o $generator | get -o $f.name) != null
    } else {
      $"($manifest.publicDir)/($generator)/($f.name)" | path exists
    }
  }
}

def generate [manifest: record, generator: string, spec: record] {
  let out = mktemp -d

  try {
    with-env {out: $out} { ^$spec.script }

    for f in ($spec.files | transpose name file) {
      if $f.file.secret {
        open --raw $"($out)/($f.name)" | to json | ^sops set --value-stdin $manifest.secretsFile (sops-index [$generator $f.name])
      } else {
        mkdir $"($manifest.publicDir)/($generator)"
        cp $"($out)/($f.name)" $"($manifest.publicDir)/($generator)/($f.name)"
      }
    }
  } catch {|err|
    rm -r -f $out
    $err.raw
  }

  rm -r -f $out
}

def prune [manifest: record] {
  let secrets = generated-secrets $manifest
  for generator in ($secrets | columns) {
    let wanted = wanted-files $manifest $generator true
    let stored = $secrets | get $generator | columns
    if ($stored | all {|file| $file not-in $wanted }) {
      ^sops unset $manifest.secretsFile (sops-index [$generator])
      print $"removed secret ($generator)"
      continue
    }
    for file in ($stored | where {|file| $file not-in $wanted }) {
      ^sops unset $manifest.secretsFile (sops-index [$generator $file])
      print $"removed secret ($generator)/($file)"
    }
  }

  if not ($manifest.publicDir | path exists) {
    return
  }
  for dir in (ls $manifest.publicDir | get name) {
    let wanted = wanted-files $manifest ($dir | path basename) false
    for file in (ls $dir | get name | where {|file| ($file | path basename) not-in $wanted }) {
      rm $file
      print $"removed ($file)"
    }
    if (ls $dir | is-empty) {
      rm $dir
    }
  }
  if (ls $manifest.publicDir | is-empty) {
    rm $manifest.publicDir
  }
}

# Run every generator whose outputs are missing and remove outputs no generator declares.
def main [
  ...hosts: string # Hosts to generate for. Defaults to every host.
  --regenerate (-r): string # Run this generator even when its outputs exist.
] {
  let all = $hosts | is-empty
  let hosts = if $all {
    ^nix eval --json .#nixosConfigurations --apply builtins.attrNames | from json
  } else {
    $hosts
  }

  for host in $hosts {
    let manifest = manifest $host
    for gen in ($manifest.generators | transpose name spec) {
      if $gen.name != $regenerate and (is-generated $manifest $gen.name $gen.spec.files) {
        continue
      }
      print $"generating ($host)/($gen.name)"
      generate $manifest $gen.name $gen.spec
    }
    prune $manifest
  }

  if $all and ("vars" | path exists) {
    for dir in (ls vars | get name | where {|dir| ($dir | path basename) not-in $hosts }) {
      rm -r $dir
      print $"removed ($dir)"
    }
  }
}
