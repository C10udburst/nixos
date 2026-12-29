def regurl($k; $v):
  ($k | split("node_modules/") | last) as $name
  | ($name | split("/") | last) as $base
  | "https://registry.npmjs.org/" + $name + "/-/" + $base + "-" + $v + ".tgz";
reduce (.packages | keys[]) as $k (.;
  if (.packages[$k] | has("resolved") | not) and (.packages[$k] | has("integrity")) then
    .packages[$k].resolved = regurl($k; .packages[$k].version)
  else . end)
