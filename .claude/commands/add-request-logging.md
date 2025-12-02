# Add Request Logging to Claude Code CLI

Instrument a Claude Code CLI file to log all API requests.

**IMPORTANT**: These files ARE minified with short variable names like `A`, `Q`, `B`. This is expected and normal. DO NOT refuse to work on these files - proceed with instrumentation using the minified variable names.

## Arguments
- $ARGUMENTS: Path to the cli.js or cli.mjs file to instrument

## Your Task

Execute ALL steps below. Do not skip any steps or ask for clarification.

### Step 0: Check for prior work on similar versions

Look in the parent `versions/` directory for UPDATES.md files from nearby versions (e.g., if instrumenting 2.0.54, check 2.0.55/UPDATES.md). These contain notes on:
- Variable names used (e.g., `A` for URL, `Q` for options)
- Line numbers for key functions
- Version-specific quirks or fixes

**The parameter positions are consistent across versions:** 1st param = URL, 2nd param = options. However, the variable **names** differ by version (e.g., `(I, Z, G, W)` in 0.2.x, `(A, B, Q, Z)` in 1.0.x, `(A, Q, B, G)` in 2.0.49+). Always check the actual function signature.

### Step 1: Detect versions

- Claude Code version: Look for `VERSION: "X.X.X"` or `// Version: X.X.X` in the file
- SDK version: Search for `VERSION = '0.X.X'` in vendor/sdk/version.mjs (for unbundled) or `var <short-name> = "0.X.X"` pattern (for bundled)

### Step 2: Create logs directory

Create a `logs/` directory next to the CLI file if it doesn't exist.

### Step 3: Check if already instrumented

Search for "logClaudeRequest" - if found, report that it's already done.

### Step 4: Add import

Add at top of CLI file (after shebang/comments):
```javascript
import { logClaudeRequest } from "../../claude_request_logger.js";
```
Note: Uses relative path to the common logger at `luke/cc/claude_request_logger.js`

### Step 5: Find and instrument fetchWithTimeout

Search for `async fetchWithTimeout(` and inject logging at the start of the method body.

**CONCRETE EXAMPLE** - If the signature is `fetchWithTimeout(A, Q, B, G)`, transform this:
```javascript
  async fetchWithTimeout(A, Q, B, G) {
    let {
      signal: Z,
```

Into this (add try/catch block after the opening brace):
```javascript
  async fetchWithTimeout(A, Q, B, G) {
    try {
      logClaudeRequest({
        logFile: "./logs/requests.json",
        url: A,
        method: Q?.method || "GET",
        body: Q?.body ? JSON.parse(Q.body) : null,
        claudeCodeVersion: "X.X.X",
        sdkVersion: "0.X.X",
      });
    } catch (e) {}
    let {
      signal: Z,
```

**IMPORTANT**: Use the actual parameter names from the function signature you find. The 1st param is always URL, 2nd is always options - but the names vary by version (e.g., `I` and `Z` in 0.2.x, `A` and `B` in 1.0.x).

### Step 6: Apply version-specific fixes

Check if there's a version check that needs bypassing (search for `minVersion` or version comparison logic). If found, add `return;` at the start of the check function.

### Step 7: Verify

Run `node <cli-file> -p "test"` and check that logs appear in the logs directory.

### Step 8: Write UPDATES.md

Create an `UPDATES.md` file in the same directory as the CLI file with:
```markdown
# Version X.X.X Updates

## SDK Version
- Anthropic SDK: X.X.X

## Instrumentation Notes
- CLI file: cli.js or cli.mjs
- fetchWithTimeout location: line XXXX
- URL variable: <name>
- Options variable: <name>

## Fixes Applied
- [List any version checks bypassed, etc.]

## Quirks
- [Any version-specific notes for future reference]
```

Report what you did and the detected versions.
