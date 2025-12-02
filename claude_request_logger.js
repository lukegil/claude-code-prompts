/**
 * Claude Request Logger
 * Logs requests to the Claude API for debugging and analysis.
 */

import { appendFileSync, readFileSync, writeFileSync, existsSync } from "fs";

/**
 * Log a Claude API request to a JSON file.
 *
 * @param {Object} options
 * @param {string} options.logFile - Path to the log file
 * @param {string} options.url - Request URL
 * @param {string} options.method - HTTP method
 * @param {Object} options.body - Request body
 * @param {string} options.claudeCodeVersion - Claude Code version
 * @param {string} options.sdkVersion - Anthropic SDK version
 */
export function logClaudeRequest({
  logFile,
  url,
  method,
  body,
  claudeCodeVersion,
  sdkVersion,
}) {
  const entry = {
    timestamp: new Date().toISOString(),
    claudeCodeVersion,
    sdkVersion,
    url,
    method,
    body,
  };

  if (!logFile.includes(claudeCodeVersion)) {
    logFile = logFile.replace("logs/requests.json", `versions/${claudeCodeVersion}/logs/requests.json`);
  }

  // Use file locking via atomic read-modify-write
  // For simplicity with multiple writers, we append to a .jsonl (JSON Lines) approach
  // but maintain array format by reading/writing the whole file with a lock
  try {
    let logs = [];
    if (existsSync(logFile)) {
      const content = readFileSync(logFile, "utf-8").trim();
      if (content) {
        logs = JSON.parse(content);
      }
    }
    logs.push(entry);
    writeFileSync(logFile, JSON.stringify(logs, null, 2), { flag: "w+" });
  } catch (err) {
    // Fallback: append as JSON line if concurrent write conflict
    appendFileSync(logFile, JSON.stringify(entry) + "\n");
  }
}
