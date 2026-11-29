import { flagsFor } from "./flags.js";
import { renderCheckout } from "./checkout.js";
import { themeFor } from "./theme.js";
import { searchHandler } from "./search.js";
import { loginMethods } from "./login.js";

const flags = await flagsFor(process.argv[2]);
console.log({
  checkout: renderCheckout(flags, { total: 100, shipping: 9 }),
  theme: themeFor(flags),
  search: searchHandler(flags),
  login: loginMethods(flags),
});
