import { FLAGS } from "./flags.js";

export function searchHandler(flags) {
  return flags.isFeatureEnabled(FLAGS.BETA_SEARCH) ? "search-v2" : "search-v1";
}
