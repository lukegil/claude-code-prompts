#!/usr/bin/env node

const fs = require("fs");
const path = require("path");

const versionsDir = path.join(__dirname, "..", "versions");
const promptsDir = path.join(__dirname, "..", "prompts");

function findMatchingRequest(logs, searchPrompt) {
  // Search from end to find the last matching request
  for (let i = logs.length - 1; i >= 0; i--) {
    const req = logs[i];
    const messages = req.body?.messages || [];

    for (const msg of messages) {
      if (msg.role !== "user") continue;

      // Check content array or string
      const content = msg.content;
      if (typeof content === "string" && content === searchPrompt) {
        return req;
      }
      if (Array.isArray(content)) {
        for (const part of content) {
          if (part.type === "text" && part.text === searchPrompt) {
            return req;
          }
        }
      }
    }
  }
  return null;
}

function extractSystemMessage(systemArray) {
  if (!systemArray) return "";
  if (typeof systemArray === "string") return systemArray;
  if (!Array.isArray(systemArray)) return "";

  return systemArray
    .filter(s => s.type === "text" && s.text)
    .map(s => s.text)
    .join("\n\n");
}

function extractUserMessage(messages) {
  for (const msg of messages || []) {
    if (msg.role !== "user") continue;

    const content = msg.content;
    if (typeof content === "string") return content;
    if (Array.isArray(content)) {
      const texts = content
        .filter(p => p.type === "text" && p.text)
        .map(p => p.text);
      return texts.join("\n");
    }
  }
  return "";
}

function main() {
  const searchPrompt = process.argv[2];

  if (!searchPrompt) {
    console.error("Usage: compile_prompts.js <prompt>");
    console.error('Example: compile_prompts.js "what is 8 + 8; only return the result"');
    process.exit(1);
  }

  // Create prompts directory
  fs.mkdirSync(promptsDir, { recursive: true });

  // Find all version directories
  const versions = fs.readdirSync(versionsDir).filter(v => {
    const logsPath = path.join(versionsDir, v, "logs", "requests.json");
    return fs.existsSync(logsPath);
  });

  console.log(`Searching for prompt: "${searchPrompt}"`);
  console.log(`Found ${versions.length} versions with logs\n`);

  let found = 0;

  for (const version of versions) {
    const logsPath = path.join(versionsDir, version, "logs", "requests.json");

    try {
      const logs = JSON.parse(fs.readFileSync(logsPath, "utf-8"));
      const req = findMatchingRequest(logs, searchPrompt);

      if (!req) {
        console.log(`${version}: No matching request found`);
        continue;
      }

      const output = {
        claude_code_version: req.claudeCodeVersion || version,
        model: req.body?.model || "unknown",
        user_message: extractUserMessage(req.body?.messages),
        system_message: extractSystemMessage(req.body?.system),
      };

      const outPath = path.join(promptsDir, `${version}.json`);
      fs.writeFileSync(outPath, JSON.stringify(output, null, 2));
      console.log(`${version}: Wrote ${outPath}`);
      found++;
    } catch (err) {
      console.error(`${version}: Error - ${err.message}`);
    }
  }

  console.log(`\nDone. Created ${found} prompt files in ${promptsDir}`);
}

main();
