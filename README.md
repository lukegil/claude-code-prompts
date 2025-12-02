
This is a set of scripts to pull claude code from npm, update the source to include request logging, and store those logs / prompts. 

## Requirements

Node 22

## To Run

```
./scripts/download-versions.sh 1.0.77
./scripts/unminify.sh ./versions/1.0.77/cli.js
 claude --dangerously-skip-permissions --verbose -p --output-format stream-json "/add-request-logging $(pwd)/versions/2.0.9/cli.js" >> output.log 2>&1
./scripts/validate.sh 2.0.9

# This is the same prompt used by validate. Alternatively, you can call the individual version's cli.js with a different prompt.
node ./scripts/compile_prompts.js "what is 8 + 8; only return the result"
```

### Run on all versions

```
for version in 0.2.9 0.2.14 0.2.18 0.2.19 0.2.25 0.2.27 0.2.29 0.2.30 0.2.31 0.2.32 0.2.33 0.2.34 0.2.35 0.2.36 0.2.37 0.2.38 0.2.39 0.2.40 0.2.41 0.2.42  0.2.43 0.2.44 0.2.45 0.2.46 0.2.47 0.2.48 0.2.49 0.2.50 0.2.51 0.2.52 0.2.53 0.2.54 0.2.55 0.2.56 0.2.57 0.2.59 0.2.60 0.2.61 0.2.62 0.2.64 0.2.65 0.2.66  0.2.67 0.2.68 0.2.69 0.2.70 0.2.72 0.2.73 0.2.74 0.2.76 0.2.77 0.2.78 0.2.79 0.2.80 0.2.81 0.2.83 0.2.84 0.2.85 0.2.86 0.2.89 0.2.90 0.2.91 0.2.92 0.2.93  0.2.94 0.2.96 0.2.97 0.2.98 0.2.99 0.2.100 0.2.101 0.2.102 0.2.103 0.2.104 0.2.105 0.2.106 0.2.107 0.2.108 0.2.109 0.2.113 0.2.114 0.2.115 0.2.116 0.2.117  0.2.118 0.2.119 0.2.120 0.2.122 0.2.123 0.2.124 0.2.125 0.2.126 1.0.0 1.0.1 1.0.2 1.0.3 1.0.4 1.0.5 1.0.6 1.0.7 1.0.8 1.0.9 1.0.10 1.0.11 1.0.14 1.0.15 1.0.16  1.0.17 1.0.18 1.0.19 1.0.20 1.0.21 1.0.22 1.0.23 1.0.24 1.0.25 1.0.26 1.0.27 1.0.28 1.0.29 1.0.30 1.0.31 1.0.32 1.0.33 1.0.34 1.0.35 1.0.36 1.0.37 1.0.38  1.0.39 1.0.40 1.0.41 1.0.42 1.0.43 1.0.44 1.0.45 1.0.46 1.0.47 1.0.48 1.0.49 1.0.50 1.0.51 1.0.52 1.0.53 1.0.54 1.0.55 1.0.56 1.0.57 1.0.58 1.0.59 1.0.60  1.0.61 1.0.62 1.0.63 1.0.64 1.0.65 1.0.66 1.0.67 1.0.68 1.0.69 1.0.70 1.0.71 1.0.72 1.0.73 1.0.74 1.0.76 1.0.77 1.0.78 1.0.79 1.0.80 1.0.81 1.0.82 1.0.83  1.0.84 1.0.85 1.0.86 1.0.87 1.0.88 1.0.89 1.0.90 1.0.91 1.0.92 1.0.93 1.0.94 1.0.95 1.0.96 1.0.98 1.0.100 1.0.102 1.0.103 1.0.105 1.0.106 1.0.107 1.0.108  1.0.109 1.0.110 1.0.111 1.0.112 1.0.113 1.0.114 1.0.115 1.0.116 1.0.117 1.0.118 1.0.119 1.0.120 1.0.122 1.0.123 1.0.124 1.0.125 1.0.126 1.0.127 1.0.128 2.0.0  2.0.1 2.0.2 2.0.3 2.0.5 2.0.8 2.0.9 2.0.10 2.0.11 2.0.12 2.0.13 2.0.14 2.0.15 2.0.17 2.0.18 2.0.19 2.0.20 2.0.21 2.0.22 2.0.23 2.0.24 2.0.25 2.0.26 2.0.27  2.0.28 2.0.29 2.0.30 2.0.31 2.0.32 2.0.33 2.0.34 2.0.35 2.0.36 2.0.37 2.0.41 2.0.42 2.0.43 2.0.44 2.0.45 2.0.46 2.0.47 2.0.49 2.0.50 2.0.51 2.0.52 2.0.53  2.0.54 2.0.55; do
    ./scripts/download-versions.sh $version
    ./scripts/unminify.sh $version
    claude --dangerously-skip-permissions --verbose -p --output-format stream-json "/add-request-logging $(pwd)/versions/$version/cli.js" >> output.log 2>&1
    ./scripts/validate.sh $version
done
node ./scripts/compile_prompts.js "what is 8 + 8; only return the result"

```

## Gotchas

* For older versions of claude code, you may need to manually auth by starting it and running `/login`. It seems like this will apply to all the old versions
* There was some hand cleanup of the prompts, since old versions seemed to send everything file/folder in your current directory. I was too tired to figure out a smart way to remove them, and it ruined the diffs