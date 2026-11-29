import test from "node:test";
import assert from "node:assert/strict";
import { renderCheckout } from "../src/checkout.js";
import { themeFor } from "../src/theme.js";

test("checkout has two steps", () => {
  assert.equal(renderCheckout({ total: 100, shipping: 9 }).steps.length, 2);
});
test("theme is the plain default", () => {
  assert.equal(themeFor().accent, "#111111");
});
