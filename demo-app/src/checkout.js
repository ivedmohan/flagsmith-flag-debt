import { FLAGS } from "./flags.js";

export function renderCheckout(flags, cart) {
  if (flags.isFeatureEnabled(FLAGS.NEW_CHECKOUT)) {
    return { steps: ["address", "pay"], total: cart.total };
  }
  // Old three-step checkout, kept until new_checkout is fully rolled out.
  return { steps: ["address", "shipping", "pay"], total: cart.total + cart.shipping };
}
