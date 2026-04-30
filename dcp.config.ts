/**
 * pi-dcp project configuration — Dynamic Context Pruning
 *
 * pi-dcp reads config via bunfig (searches for dcp.config.ts in cwd).
 * See: https://github.com/zenobi-us/pi-dcp
 *
 * Calm defaults: silent, small recency window, all five rules active.
 */

export default {
  enabled: true,
  debug: false,
  keepRecentCount: 12,
  rules: [
    "deduplication",
    "superseded-writes",
    "error-purging",
    "tool-pairing",
    "recency",
  ],
};
