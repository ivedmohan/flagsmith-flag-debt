import { FLAGS } from "./flags.js";

export function loginMethods(flags) {
  return flags.isFeatureEnabled(FLAGS.FAST_LOGIN) ? ["passkey", "password"] : ["password"];
}
