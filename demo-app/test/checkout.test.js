import test from "node:test";
import assert from "node:assert/strict";
import { renderCheckout } from "../src/checkout.js";
import { themeFor } from "../src/theme.js";

const on = { isFeatureEnabled: () => true };
const off = { isFeatureEnabled: () => false };

test("new checkout has two steps", () => {
  assert.equal(renderCheckout(on, { total: 100, shipping: 9 }).steps.length, 2);
});
test("old checkout charges shipping", () => {
  assert.equal(renderCheckout(off, { total: 100, shipping: 9 }).total, 109);
});
test("holiday theme is red", () => {
  assert.equal(themeFor(on).accent, "#c41e3a");
});
