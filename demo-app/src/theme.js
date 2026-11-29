import { FLAGS } from "./flags.js";

export function themeFor(flags) {
  if (flags.isFeatureEnabled(FLAGS.HOLIDAY_THEME)) {
    return { accent: "#c41e3a", snow: true };
  }
  return { accent: "#111111", snow: false };
}
