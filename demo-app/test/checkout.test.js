import test from "node:test";
import assert from "node:assert/strict";
import { renderCheckout } from "../src/checkout.js";
import { themeFor } from "../src/theme.js";

const on = { isFeatureEnabled: () => true };

test("new checkout has two steps", () => {
  assert.equal(renderCheckout(on, { total: 100, shipping: 9 }).steps.length, 2);
});
test("theme is plain", () => {
  assert.equal(themeFor(on).accent, "#111111");
});
