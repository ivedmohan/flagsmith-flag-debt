import { Flagsmith } from "flagsmith-nodejs";

export const FLAGS = {
  NEW_CHECKOUT: "new_checkout",
  HOLIDAY_THEME: "holiday_theme",
  BETA_SEARCH: "beta_search",
  FAST_LOGIN: "fast_login",
};

let client;
export async function flagsFor(userId) {
  client ??= new Flagsmith({ environmentKey: process.env.FLAGSMITH_ENVIRONMENT_KEY });
  return userId ? client.getIdentityFlags(userId) : client.getEnvironmentFlags();
}
